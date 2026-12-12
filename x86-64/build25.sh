#!/bin/bash
# Log file for debugging
if [[ "${ROUTER_MIGRATION_VERSION:-}" == "25.12.2" ]]; then
    # 只为 25.12.2 ISO 使用按当前软路由整理的清单。
    CUSTOM_PACKAGES=$(awk 'NF && $1 !~ /^#/ { printf "%s ", $1 }' shell/router-x86-25.12.2.packages) || exit 1
    [[ -n "$CUSTOM_PACKAGES" ]] || exit 1
else
    source shell/apk-custom-packages.sh
fi
if [[ "${ENABLE_STORE:-}" == "true" ]]; then
    CUSTOM_PACKAGES="$CUSTOM_PACKAGES luci-app-store"
    if [[ "${ROUTER_MIGRATION_VERSION:-}" == "25.12.2" ]]; then
        CUSTOM_PACKAGES="$CUSTOM_PACKAGES luci-app-quickstart luci-i18n-quickstart-zh-cn quickstart"
    fi
fi
echo "第三方apk软件包: $CUSTOM_PACKAGES"
LOGFILE="/tmp/uci-defaults-log.txt"
echo "Starting 99-custom.sh at $(date)" >> $LOGFILE
echo "编译固件大小为: $PROFILE MB"
echo "Include Docker: $INCLUDE_DOCKER"

echo "Create pppoe-settings"
mkdir -p  /home/build/immortalwrt/files/etc/config

# 创建pppoe配置文件 yml传入环境变量ENABLE_PPPOE等 写入配置文件 供99-custom.sh读取
cat << EOF > /home/build/immortalwrt/files/etc/config/pppoe-settings
enable_pppoe=${ENABLE_PPPOE}
pppoe_account=${PPPOE_ACCOUNT}
pppoe_password=${PPPOE_PASSWORD}
EOF

echo "cat pppoe-settings"
cat /home/build/immortalwrt/files/etc/config/pppoe-settings

if [ -z "$CUSTOM_PACKAGES" ]; then
  echo "⚪️ 未选择 任何第三方软件包"
else
  # ============= 同步第三方插件库==============
  # 同步第三方软件仓库run/apk
  echo "🔄 正在同步第三方软件仓库 Cloning run file repo..."
  git clone --depth=1 https://github.com/wukongdaily/apk.git /tmp/store-apk-repo

  # 拷贝 run/x86 下所有 run 文件和apk文件 到 extra-packages 目录
  mkdir -p /home/build/immortalwrt/extra-packages
  cp -r /tmp/store-apk-repo/run/x86/* /home/build/immortalwrt/extra-packages/

  echo "✅ Run files copied to extra-packages:"
  # 解压并拷贝apk到packages目录
  sh shell/apk-prepare-packages.sh
  ls -lah /home/build/immortalwrt/packages/
fi

disabled_services=""
if [[ "${ROUTER_MIGRATION_VERSION:-}" == "25.12.2" ]]; then
    # 合入已固定版本的 sirpdboy APK，再下载并校验 iStore APK。
    cp -- shell/apk/x86_64/25.12.2/sirpdboy/*.apk packages/ || exit 1
    turboacc_apks=(shell/apk/x86_64/25.12.2/turboacc/luci-app-turboacc-[0-9]*.apk)
    if [[ ${#turboacc_apks[@]} -ne 1 || ! -s "${turboacc_apks[0]}" ]]; then
        echo "Error: expected one non-empty Turbo ACC APK from the SDK build" >&2
        exit 1
    fi
    cp -- "${turboacc_apks[0]}" packages/ || exit 1
    for package in luci-app-kucat-config luci-i18n-kucat-config-zh-cn luci-app-advanced-uninstall; do
        case "$package" in
            luci-app-advanced-uninstall) directory=advanced-uninstall ;;
            *) directory=kucat-config ;;
        esac
        sdk_apks=(shell/apk/x86_64/25.12.2/"$directory/$package"-[0-9]*.apk)
        if [[ ${#sdk_apks[@]} -ne 1 || ! -s "${sdk_apks[0]}" ]]; then
            echo "Error: expected exactly one non-empty $package APK from the SDK build" >&2
            exit 1
        fi
        cp -- "${sdk_apks[0]}" packages/ || exit 1
    done
    disabled_services="turboacc"
    while read -r sha256 path; do
        apk_file="packages/${path##*/}"
        curl --fail --silent --show-error --location --retry 3 \
            "https://repo.istoreos.com/repo-apk/$path" --output "$apk_file" || exit 1
        printf '%s  %s\n' "$sha256" "$apk_file" | sha256sum --check || exit 1
    done < shell/router-x86-25.12.2-istore.sha256 || exit 1
fi

# 导入与 ISO 版本匹配的 Unishare APK，供 ImageBuilder 建立本地索引。
unishare_apk_dir="shell/apk/x86_64/${UNISHARE_APK_VERSION:-}/unishare"
if [[ -n "${UNISHARE_APK_VERSION:-}" && -d "$unishare_apk_dir" ]]; then
    mkdir -p packages || exit 1
    for package in luci-app-unishare unishare webdav2; do
        apk_files=("$unishare_apk_dir/$package"-[0-9]*.apk)
        if [[ ${#apk_files[@]} -ne 1 || ! -s "${apk_files[0]}" ]]; then
            echo "Error: expected exactly one non-empty $package APK in $unishare_apk_dir" >&2
            exit 1
        fi
        cp -- "${apk_files[0]}" packages/ || exit 1
    done
    CUSTOM_PACKAGES="$CUSTOM_PACKAGES webdav2 unishare luci-app-unishare"
elif [[ "${ROUTER_MIGRATION_VERSION:-}" == "25.12.2" ]]; then
    echo "Error: the 25.12.2 ISO requires the Unishare APK directory at $unishare_apk_dir" >&2
    exit 1
elif [[ -n "${UNISHARE_APK_VERSION:-}" ]]; then
    echo "Skipping Unishare: no APK directory at $unishare_apk_dir"
fi


# 输出调试信息
echo "$(date '+%Y-%m-%d %H:%M:%S') - 开始构建固件..."

# ============= imm仓库内的插件==============
# 定义所需安装的包列表 下列插件你都可以自行删减
PACKAGES=""
PACKAGES="$PACKAGES curl"
PACKAGES="$PACKAGES luci-i18n-diskman-zh-cn"
PACKAGES="$PACKAGES luci-i18n-firewall-zh-cn"
PACKAGES="$PACKAGES luci-theme-argon"
if [[ "${ROUTER_MIGRATION_VERSION:-}" != "25.12.2" ]]; then
    PACKAGES="$PACKAGES luci-app-argon-config luci-i18n-argon-config-zh-cn"
fi
#25.12
PACKAGES="$PACKAGES luci-i18n-package-manager-zh-cn"
PACKAGES="$PACKAGES luci-i18n-ttyd-zh-cn"
PACKAGES="$PACKAGES openssh-sftp-server"

# 文件管理器
PACKAGES="$PACKAGES luci-i18n-filemanager-zh-cn"
# ======== shell/apk-custom-packages.sh =======
# 合并imm仓库以外的第三方插件 暂时注释
PACKAGES="$PACKAGES $CUSTOM_PACKAGES"


# 判断是否需要编译 Docker 插件
if [[ "${ROUTER_MIGRATION_VERSION:-}" != "25.12.2" && "$INCLUDE_DOCKER" == "yes" ]]; then
    PACKAGES="$PACKAGES luci-i18n-dockerman-zh-cn"
    echo "Adding package: luci-i18n-dockerman-zh-cn"
fi

# 若构建openclash 则添加内核
if echo "$PACKAGES" | grep -q "luci-app-openclash"; then
    echo "✅ 已选择 luci-app-openclash，添加 openclash core"
    mkdir -p files/etc/openclash/core
    # Download clash_meta
    META_URL="https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-amd64-v1.tar.gz"
    wget -qO- $META_URL | tar xOvz > files/etc/openclash/core/clash_meta
    chmod +x files/etc/openclash/core/clash_meta
    # Download GeoIP and GeoSite
    wget -q https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat -O files/etc/openclash/GeoIP.dat
    wget -q https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat -O files/etc/openclash/GeoSite.dat
    # 25.12.2 的官方 LuCI 源已有 OpenClash APK。
    if [[ "${ROUTER_MIGRATION_VERSION:-}" != "25.12.2" ]]; then
        URL=$(curl -s https://api.github.com/repos/vernesong/OpenClash/releases/latest \
          | grep "browser_download_url.*apk" \
          | head -n1 \
          | cut -d '"' -f 4)
        echo "OpenClash latest apk: $URL"
        wget "$URL" -P /home/build/immortalwrt/packages/
    fi
else
    echo "⚪️ 未选择 luci-app-openclash"
fi

if echo "$PACKAGES" | grep -q "luci-app-ssr-plus"; then
    echo "✅ 已选择 luci-app-ssr-plus，添加 mihomo core"
    mkdir -p files/usr/bin
    # Download mihomo
    MIHOMO_URL="https://github.com/MetaCubeX/mihomo/releases/download/v1.19.24/mihomo-linux-amd64-compatible-v1.19.24.gz"
    mkdir -p files/usr/bin
    wget -qO- "$MIHOMO_URL" | gzip -dc > files/usr/bin/mihomo
    chmod +x files/usr/bin/mihomo
    echo "✅ 已下载 mihomo core"
    ls -lah files/usr/bin
else
    echo "⚪️ 未选择 luci-app-ssr-plus"
fi

# 构建镜像
echo "$(date '+%Y-%m-%d %H:%M:%S') - Building image with the following packages:"
echo "$PACKAGES"

make image PROFILE="generic" PACKAGES="$PACKAGES" FILES="/home/build/immortalwrt/files" ROOTFS_PARTSIZE="$PROFILE" DISABLED_SERVICES="$disabled_services"

if [ $? -ne 0 ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Error: Build failed!"
    exit 1
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') - Build completed successfully."
