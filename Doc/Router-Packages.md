# 软路由软件包与 25.12.2 ISO 迁移清单

25.12.2 工作流优先核对仓库 `shell/apk/x86_64/25.12.2/` 中的 SDK 编译 APK 与 `router-apks.sha256`。校验通过时直接用于打包，否则依次尝试恢复 Actions 缓存和使用 SDK 编译。拿到有效 APK 后，`dev` 上的工作流会自动提交这 7 个 APK 和校验清单。清单包含 SDK 镜像摘要、编译输入指纹及各包的 SHA-256。

- 目标为 ImmortalWrt 25.12.2 x86/64（x86_64）。源设备为 ImmortalWrt 24.10.5 r33805-7c4e882aaf6f，内核 6.6.122，使用 `opkg`。
- 路由器只读采集日期为 2026-12-12（Asia/Tokyo）。共 665 个已安装包，24 个带 `user` 标记。与路由器原固件的 `/rom` 比较，当前新增了 62 个包。用户标记和安装后新增是两个独立维度。
- 当前 overlay 为 1.8 GiB，已使用约 698 MiB。25.12.2 ISO 默认 2G、开启 iStore 和 QuickStart，使用 [迁移包清单](../shell/router-x86-25.12.2.packages)。Docker 选项仅用于 25.12.0 和 25.12.1。
- 目标官方基础固件已列出 212 个源设备同名包。迁移清单的 358 项都出现在旧机盘点中。Actions 编译清单里的 Turbo ACC，以及打包脚本另行纳入的三个 Unishare APK。目标固件基础包和依赖可能有新包名。iStore 的百度网盘、实时带宽、商店元数据和运行库共 9 个 APK 使用 [固定 URL 和 SHA-256](../shell/router-x86-25.12.2-istore.sha256)，其中旧机没有单独列出的 `baidusdk` 由新版百度网盘按依赖安装。
- 高级设置、网络设置向导、Watchdog 和酷猫主题共 8 个上游 APK 收录于 [25.12.2 APK 目录](../shell/apk/x86_64/25.12.2/sirpdboy/)。高级设置使用 [v1.8.7](https://github.com/sirpdboy/luci-app-advancedplus/releases/tag/v1.8.7) 的独立 APK，另外三组使用作者发布的 x86_64 APK 归档，分别是 [网络设置向导 v2.1.5](https://github.com/sirpdboy/luci-app-netwizard/releases/tag/v2.1.5)、[Watchdog v1.0.8](https://github.com/sirpdboy/luci-app-watchdog/releases/tag/v1.0.8) 和 [酷猫主题 v3.3.2](https://github.com/sirpdboy/luci-theme-kucat/releases/tag/v3.3.2)。
- 此表的包版本是路由器当前版本。目标构建以 25.12.2 的 APK、内核 ABI 和依赖关系为准。“目标依赖解析”需要与实际镜像 manifest 核对。仅采集包名和版本，路由器的口令、订阅、配置和账号数据未写入仓库。

- KuCat 设置工具和简体中文包由 25.12.2 SDK 从 [sirpdboy v2.2.1 源码](https://github.com/sirpdboy/luci-app-kucat-config/tree/e51de5e4f9c98c234777c26948ff454a2ae3dc99) 编译。安装后在「系统 → KuCat 设置」调整配色、壁纸和菜单。

- 高级卸载适配版通过同一 SDK 编译，在「系统 → 高级卸载」查看、筛选并批量卸载 APK。[源码与验收事项](TODO.md)

## 构建前核对

1. 在 `dev` 的 **Build 25.12.x ISO x86-64** 发起新运行，选择 25.12.2。
2. 检查 ImageBuilder 生成的 manifest，优先核对网卡和存储驱动、代理、文件共享、监控，以及下方用户标记和安装后新增的包。
3. 仍需处理的差异见 [TODO.md](TODO.md)。`/rom` 中已不再安装的软件包没有作为迁移项重新加入。

安装后的默认主机名为 `CCC-IMWrt`。默认 LuCI 用户名为 `root`，密码留空。25.12.2 默认启用 KuCat，沿用旧路由器的深色配色、字号和壁纸。多网口设备的 LAN 地址为 `10.10.10.10/24`，单网口设备从上游 DHCP 获取地址。

核对来源为 [ImmortalWrt 25.12.2 官方固件与 manifest](https://downloads.immortalwrt.org/releases/25.12.2/targets/x86/64/)、[x86_64 官方包索引](https://downloads.immortalwrt.org/releases/25.12.2/packages/x86_64/)、[第三方 APK e287f88](https://github.com/wukongdaily/apk/tree/e287f885d30c76dac82d18ef7565147e6140a541/run/x86) 和 [iStore APK 源](https://repo.istoreos.com/repo-apk/)。

## 已安装包全量清单

| 包名 | 当前版本 | 用户标记 | 来源 | 25.12.2 迁移处理 |
| --- | --- | --- | --- | --- |
| `acme` | `4.0.0` | — | 原固件 | 替换为 acme-acmesh + acme-common，保留 acme-acmesh-dnsapi 和 LuCI |
| `acme-acmesh` | `3.1.1-r1` | — | 原固件 | 官方 APK |
| `acme-acmesh-dnsapi` | `3.1.1-r1` | 是 | 安装后新增 | 官方 APK |
| `acme-common` | `1.4.3` | — | 原固件 | 官方 APK |
| `adguardhome` | `0.107.57-r1` | — | 原固件 | 官方 APK |
| `alsa-lib` | `1.2.11-r1` | — | 原固件 | 官方 APK |
| `app-meta-baidudrive` | `1.0.0-3` | 是 | 安装后新增 | iStore APK |
| `app-meta-nlbwmon` | `1.0.0-2` | 是 | 安装后新增 | iStore APK |
| `app-meta-rtbwmon` | `1.1.0-1` | 是 | 安装后新增 | iStore APK |
| `appfilter` | `2025.04.17~f845584c-r1` | — | 原固件 | 官方 APK |
| `atftp` | `0.8.0-r3` | 是 | 安装后新增 | 官方 APK |
| `attendedsysupgrade-common` | `9` | — | 原固件 | 目标基础固件 |
| `attr` | `2.5.2-r3` | — | 原固件 | 官方 APK |
| `autocore` | `42` | — | 原固件 | 目标基础固件 |
| `automount` | `10` | — | 原固件 | 目标基础固件 |
| `avahi-dbus-daemon` | `0.8-r9` | — | 原固件 | 官方 APK |
| `baidudrive` | `0.5.0` | — | 安装后新增 | iStore APK |
| `bandix` | `0.12.12-r1` | 是 | 原固件 | 第三方 APK |
| `banip` | `1.5.6-r7` | — | 原固件 | 官方 APK |
| `base-files` | `1877~7c4e882aaf6f` | — | 原固件 | 目标基础固件 |
| `bash` | `5.2.37-r1` | — | 原固件 | 官方 APK |
| `bc` | `1.07.1-r1` | — | 原固件 | 官方 APK |
| `blkid` | `2.40.2-r1` | — | 原固件 | 官方 APK |
| `block-mount` | `2024.07.14~408c2cc4-r1` | — | 原固件 | 目标基础固件 |
| `bnx2-firmware` | `20241110-r2` | — | 原固件 | 官方 APK |
| `btop` | `1.4.5-r1` | 是 | 安装后新增 | 官方 APK |
| `btrfs-progs` | `6.11-r1` | — | 原固件 | 官方 APK |
| `busybox` | `1.36.1-r2` | — | 原固件 | 目标基础固件 |
| `bzip2` | `1.0.8-r1` | — | 原固件 | 官方 APK |
| `ca-bundle` | `20250419-r1` | — | 原固件 | 目标基础固件 |
| `cgi-io` | `2022.08.10~901b0f04-r21` | — | 原固件 | 目标基础固件 |
| `chinadns-ng` | `2025.08.09-r13` | — | 原固件 | 官方/第三方 APK |
| `collectd` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-cpu` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-interface` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-iwinfo` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-load` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-memory` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-network` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `collectd-mod-rrdtool` | `5.12.0-r54` | — | 原固件 | 官方 APK |
| `conntrack` | `1.4.8-r1` | — | 安装后新增 | 官方 APK |
| `coreutils` | `9.7-r1` | — | 原固件 | 官方 APK |
| `coreutils-base64` | `9.7-r1` | — | 原固件 | 官方 APK |
| `coreutils-nohup` | `9.7-r1` | — | 原固件 | 官方 APK |
| `coreutils-stty` | `9.7-r1` | — | 原固件 | 官方 APK |
| `curl` | `8.12.1-r1` | 是 | 原固件 | 官方 APK |
| `dbus` | `1.14.10-r1` | — | 原固件 | 官方 APK |
| `ddns-go` | `6.11.2-r1` | — | 原固件 | 官方 APK |
| `ddns-scripts` | `2.8.2-r65` | — | 原固件 | 官方 APK |
| `ddns-scripts-services` | `2.8.2-r65` | — | 原固件 | 官方 APK |
| `default-settings` | `29` | — | 原固件 | 目标基础固件 |
| `default-settings-chn` | `29` | — | 原固件 | 目标基础固件 |
| `dns2socks` | `2.1-r4` | — | 原固件 | 官方/第三方 APK |
| `dnsmasq-full` | `2.90-r5` | — | 原固件 | 目标基础固件 |
| `dosfstools` | `4.2-r4` | — | 原固件 | 官方 APK |
| `dropbear` | `2024.86-r2` | — | 原固件 | 目标基础固件 |
| `e2fsprogs` | `1.47.0-r2` | — | 原固件 | 目标基础固件 |
| `etherwake` | `1.09-r5` | — | 原固件 | 官方 APK |
| `ethtool` | `6.11-r1` | — | 原固件 | 目标基础固件 |
| `exfat-fsck` | `1.2.5-r1` | — | 原固件 | 官方 APK |
| `exfat-mkfs` | `1.2.5-r1` | — | 原固件 | 官方 APK |
| `f2fs-tools` | `1.16.0-r3` | — | 原固件 | 官方 APK |
| `f2fsck` | `1.16.0-r3` | — | 原固件 | 官方 APK |
| `fdisk` | `2.40.2-r1` | — | 原固件 | 目标基础固件 |
| `fdk-aac` | `2.0.1-r5` | — | 原固件 | 官方 APK |
| `ffmpeg` | `6.1.4-r1` | 是 | 安装后新增 | 官方 APK |
| `firewall4` | `2024.12.18~18fc0ead-r1` | — | 原固件 | 目标基础固件 |
| `frpc` | `0.51.3-r1` | — | 原固件 | 官方 APK |
| `fstools` | `2024.07.14~408c2cc4-r1` | — | 原固件 | 目标基础固件 |
| `fwtool` | `2019.11.12~8f7fe925-r1` | — | 原固件 | 目标基础固件 |
| `geoview` | `0.2.3-r1` | — | 原固件 | 官方/第三方 APK |
| `getrandom` | `2024.04.26~85f10530-r1` | — | 原固件 | 目标基础固件 |
| `grub2-bios-setup` | `2.12-r1` | — | 原固件 | 目标基础固件 |
| `haproxy` | `3.0.12-r1` | — | 原固件 | 官方 APK |
| `hd-idle` | `1.05-r2` | — | 原固件 | 官方 APK |
| `htop` | `3.4.1-r1` | 是 | 安装后新增 | 官方 APK |
| `hysteria` | `2.7.0-r1` | — | 原固件 | 官方/第三方 APK |
| `i2c-tools` | `4.3-r3` | — | 原固件 | 官方 APK |
| `i915-firmware-dmc` | `20241110-r2` | — | 原固件 | 目标基础固件 |
| `iftop` | `2018.10.03~77901c8c-r2` | 是 | 安装后新增 | 官方 APK |
| `ip-full` | `6.11.0-r1` | — | 原固件 | 官方 APK |
| `ip6tables-zz-legacy` | `1.8.10-r1` | — | 原固件 | 官方 APK |
| `ipt2socks` | `1.1.4-r2` | — | 原固件 | 官方/第三方 APK |
| `iptables-mod-ipsec` | `1.8.10-r1` | — | 原固件 | 官方 APK |
| `iptables-zz-legacy` | `1.8.10-r1` | — | 原固件 | 官方 APK |
| `iw` | `6.9-r1` | — | 安装后新增 | 官方 APK |
| `jansson4` | `2.14-r3` | — | 原固件 | 目标基础固件 |
| `jshn` | `2025.07.23~49056d17-r1` | — | 原固件 | 目标基础固件 |
| `jsonfilter` | `2025.04.18~8a86fb78-r1` | — | 原固件 | 目标基础固件 |
| `kernel` | `6.6.122~e7e50fbc0aafa7443418a79928da2602-r1` | — | 原固件 | 目标基础固件 |
| `kmod-8139cp` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-8139too` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-acpi-video` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-amazon-ena` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-amd-xgbe` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-asn1-decoder` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-backlight` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-bnx2` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-button-hotplug` | `6.6.122-r3` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-acompress` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-aead` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-arc4` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-authenc` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-blake2b` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-cbc` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-ccm` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-cmac` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-crc32` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-crc32c` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-ctr` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-deflate` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-des` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-ecb` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-echainiv` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-geniv` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-hash` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-hmac` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-manager` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-md5` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-null` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-rng` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-seqiv` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-sha1` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-sha256` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-crypto-sha3` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-sha512` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-user` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-crypto-xxhash` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-dma-buf` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-dnsresolver` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-buddy` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-display-helper` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-exec` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-i915` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-kms-helper` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-suballoc-helper` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-ttm` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-drm-ttm-helper` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-dwmac-intel` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-e1000` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-e1000e` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-fb` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fb-cfb-copyarea` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fb-cfb-fillrect` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fb-cfb-imgblt` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fb-sys-fops` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fb-sys-ram` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-forcedeth` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fs-btrfs` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fs-cifs` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fs-exfat` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-fs-ext4` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-fs-f2fs` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-fs-msdos` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fs-netfs` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fs-ntfs3` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-fs-smbfs-common` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-fs-vfat` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-hid` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-hid-generic` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-hwmon-core` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-i2c-algo-bit` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-i2c-core` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-i40e` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-igb` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-igbvf` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-igc` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-inet-diag` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-input-core` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-input-evdev` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-ip6tables` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipsec` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipsec4` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipsec6` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipt-conntrack` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipt-core` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipt-ipsec` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ipt-offload` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-iptunnel4` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-iptunnel6` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-ixgbe` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-ixgbevf` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-lib-crc-ccitt` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-lib-crc16` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-lib-crc32c` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-lib-lzo` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-raid6` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-textsearch` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-xor` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-xxhash` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-zlib-deflate` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-zlib-inflate` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-lib-zstd` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-libphy` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-loop` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-macvlan` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-md-mod` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-md-raid0` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-md-raid1` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-md-raid10` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-mdio` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-mdio-devres` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-mii` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-mppe` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-net-selftests` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-netlink-diag` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nf-conntrack` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-conntrack-netlink` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-conntrack6` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-flow` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-ipt` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nf-ipt6` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nf-log` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-log6` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-nat` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-nathelper` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-nathelper-extra` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nf-reject` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-reject6` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nf-socket` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nf-tproxy` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nfnetlink` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nft-core` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nft-fib` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nft-fullcone` | `6.6.122.2023.05.17~07d93b62-r2` | — | 原固件 | 目标基础固件 |
| `kmod-nft-nat` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nft-offload` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nft-socket` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nft-tproxy` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nls-base` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nls-cp437` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nls-cp932` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nls-cp936` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nls-cp950` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nls-iso8859-1` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-nls-ucs2-utils` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-nls-utf8` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-oaf` | `6.6.122.2025.04.17~f845584c-r1` | — | 原固件 | 官方 APK |
| `kmod-oid-registry` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-pcnet32` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-pcs-xpcs` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-phy-ax88796b` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-phylink` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-ppp` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-pppoe` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-pppox` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-pps` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-ptp` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-r8101` | `6.6.122.1.039.00-r3` | — | 原固件 | 目标基础固件 |
| `kmod-r8125` | `6.6.122.9.016.01-r1` | — | 原固件 | 目标基础固件 |
| `kmod-r8126` | `6.6.122.10.016.00-r1` | — | 原固件 | 目标基础固件 |
| `kmod-r8168` | `6.6.122.8.055.00-r5` | — | 原固件 | 目标基础固件 |
| `kmod-scsi-core` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-slhc` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-sound-core` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-stmmac-core` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-tcp-bbr` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-tg3` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-tulip` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-tun` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-usb-core` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-hid` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-net` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-net-asix` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-net-asix-ax88179` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-net-rtl8150` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-net-rtl8152-vendor` | `6.6.122.2.20.1-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-printer` | `6.6.122-r1` | — | 原固件 | 官方 APK |
| `kmod-usb-storage` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-storage-extras` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-usb-storage-uas` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `kmod-vmxnet3` | `6.6.122-r1` | — | 原固件 | 目标基础固件 |
| `lame-lib` | `3.100-r1` | — | 原固件 | 官方 APK |
| `lftp` | `4.9.2-r2` | 是 | 安装后新增 | 官方 APK |
| `libacl` | `2.3.2-r2` | — | 原固件 | 目标依赖解析 |
| `libatomic1` | `13.3.0-r4` | — | 原固件 | 目标依赖解析 |
| `libattr` | `2.5.2-r3` | — | 原固件 | 目标依赖解析 |
| `libavahi-client` | `0.8-r9` | — | 原固件 | 目标依赖解析 |
| `libavahi-dbus-support` | `0.8-r9` | — | 原固件 | 目标依赖解析 |
| `libbfd` | `2.42-r1` | — | 原固件 | 目标依赖解析 |
| `libblkid1` | `2.40.2-r1` | — | 原固件 | 目标基础固件 |
| `libblobmsg-json20240329` | `2025.07.23~49056d17-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libbpf1` | `1.5.0-r1` | — | 原固件 | 目标依赖解析 |
| `libbz2-1.0` | `1.0.8-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libc` | `1.2.5-r4` | — | 原固件 | 目标基础固件 |
| `libcap` | `2.69-r1` | — | 原固件 | 目标依赖解析 |
| `libcomerr0` | `1.47.0-r2` | — | 原固件 | 目标基础固件 |
| `libconfig11` | `1.7.3-r1` | — | 原固件 | 目标依赖解析 |
| `libcryptopp` | `8.9.0-r1` | — | 原固件 | 目标依赖解析 |
| `libcurl4` | `8.12.1-r1` | — | 原固件 | 目标依赖解析 |
| `libdaemon` | `0.14-r5` | — | 原固件 | 目标依赖解析 |
| `libdbus` | `1.14.10-r1` | — | 原固件 | 目标依赖解析 |
| `libe2p2` | `1.47.0-r2` | — | 原固件 | 目标基础固件 |
| `libelf1` | `0.192-r1` | — | 原固件 | 目标依赖解析 |
| `libev` | `4.33-r2` | — | 原固件 | 目标依赖解析 |
| `libexif` | `0.6.24-r1` | — | 原固件 | 目标依赖解析 |
| `libexpat` | `2.7.1-r1` | — | 原固件 | 目标依赖解析 |
| `libext2fs2` | `1.47.0-r2` | — | 原固件 | 目标基础固件 |
| `libf2fs6` | `1.16.0-r3` | — | 原固件 | 目标基础固件 |
| `libfdisk1` | `2.40.2-r1` | — | 原固件 | 目标基础固件 |
| `libffi` | `3.4.7-r1` | — | 安装后新增 | 目标依赖解析 |
| `libffmpeg-full` | `6.1.3-r1` | — | 原固件 | 目标依赖解析 |
| `libflac` | `1.4.3-r1` | — | 原固件 | 目标依赖解析 |
| `libgcc1` | `13.3.0-r4` | — | 原固件 | 目标基础固件 |
| `libgdbm` | `1.23-r1` | — | 安装后新增 | 目标依赖解析 |
| `libgmp10` | `6.3.0-r1` | — | 原固件 | 目标基础固件 |
| `libgnutls` | `3.8.5-r1` | — | 原固件 | 目标依赖解析 |
| `libi2c` | `4.3-r3` | — | 原固件 | 目标依赖解析 |
| `libid3tag` | `0.16.3-r1` | — | 原固件 | 目标依赖解析 |
| `libip4tc2` | `1.8.10-r1` | — | 原固件 | 目标依赖解析 |
| `libip6tc2` | `1.8.10-r1` | — | 原固件 | 目标依赖解析 |
| `libiptext0` | `1.8.10-r1` | — | 原固件 | 目标依赖解析 |
| `libiptext6-0` | `1.8.10-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libiwinfo-data` | `2024.10.20~b94f066e-r1` | — | 原固件 | 目标基础固件 |
| `libiwinfo20230701` | `2024.10.20~b94f066e-r1` | — | 原固件 | 目标基础固件 |
| `libjpeg-turbo` | `3.0.3-r1` | — | 原固件 | 目标依赖解析 |
| `libjson-c5` | `0.18-r1` | — | 原固件 | 目标基础固件 |
| `libjson-script20240329` | `2025.07.23~49056d17-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libltdl7` | `2.4.7-r1` | — | 原固件 | 目标依赖解析 |
| `liblua5.1.5` | `5.1.5-r11` | — | 原固件 | 目标依赖解析 |
| `liblua5.3-5.3` | `5.3.5-r6` | — | 原固件 | 旧 ABI，查 TODO |
| `liblucihttp-lua` | `2023.03.15~9b5b683f-r1` | — | 原固件 | 目标依赖解析 |
| `liblucihttp-ucode` | `2023.03.15~9b5b683f-r1` | — | 原固件 | 目标基础固件 |
| `liblucihttp0` | `2023.03.15~9b5b683f-r1` | — | 原固件 | 目标基础固件 |
| `liblzma` | `5.6.2-r2` | — | 原固件 | 目标依赖解析 |
| `liblzo2` | `2.10-r4` | — | 原固件 | 目标依赖解析 |
| `libminiupnpc` | `2.2.8-r1` | — | 原固件 | 目标依赖解析 |
| `libmnl0` | `1.0.5-r1` | — | 原固件 | 目标基础固件 |
| `libmount1` | `2.40.2-r1` | — | 原固件 | 目标依赖解析 |
| `libnatpmp1` | `20230423-r2` | — | 原固件 | 目标依赖解析 |
| `libncurses6` | `6.4-r2` | — | 原固件 | 目标基础固件 |
| `libnetfilter-conntrack3` | `1.0.9-r2` | — | 原固件 | 目标基础固件 |
| `libnetfilter-cthelper0` | `1.0.0-r2` | — | 安装后新增 | 目标依赖解析 |
| `libnetfilter-cttimeout1` | `1.0.0-r2` | — | 安装后新增 | 目标依赖解析 |
| `libnetfilter-queue1` | `1.0.5-r4` | — | 安装后新增 | 目标依赖解析 |
| `libnettle8` | `3.9.1-r1` | — | 原固件 | 目标基础固件 |
| `libnfnetlink0` | `1.0.2-r1` | — | 原固件 | 目标基础固件 |
| `libnftnl11` | `1.2.8-r1` | — | 原固件 | 目标基础固件 |
| `libnghttp2-14` | `1.63.0-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libnl-tiny1` | `2025.03.19~c0df580a-r1` | — | 原固件 | 目标基础固件 |
| `libogg0` | `1.3.5-r1` | — | 原固件 | 目标依赖解析 |
| `libopenssl-conf` | `3.0.19-r1` | — | 原固件 | 目标依赖解析 |
| `libopenssl3` | `3.0.19-r1` | — | 原固件 | 目标基础固件 |
| `libopus` | `1.5.2-r1` | — | 原固件 | 目标依赖解析 |
| `libpam` | `1.5.2-r1` | — | 原固件 | 目标依赖解析 |
| `libparted` | `3.6-r1` | — | 原固件 | 目标依赖解析 |
| `libpcap1` | `1.10.5-r2` | — | 原固件 | 目标依赖解析 |
| `libpcre2` | `10.42-r1` | — | 原固件 | 目标依赖解析 |
| `libpopt0` | `1.19-r1` | — | 原固件 | 目标依赖解析 |
| `libpthread` | `1.2.5-r4` | — | 原固件 | 目标基础固件 |
| `libpython3-3.11` | `3.11.14-r1` | — | 安装后新增 | 旧 ABI，查 TODO |
| `libreadline8` | `8.2-r2` | — | 原固件 | 目标依赖解析 |
| `librrd1` | `1.0.50-r6` | — | 原固件 | 目标依赖解析 |
| `librt` | `1.2.5-r4` | — | 原固件 | 目标基础固件 |
| `libruby3.3` | `3.3.10-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libsensors5` | `3.6.0-r1` | — | 原固件 | 目标基础固件 |
| `libsmartcols1` | `2.40.2-r1` | — | 原固件 | 目标基础固件 |
| `libsqlite3-0` | `3510200-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libss2` | `1.47.0-r2` | — | 原固件 | 目标基础固件 |
| `libstdcpp6` | `13.3.0-r4` | — | 原固件 | 目标依赖解析 |
| `libsysfs2` | `2.1.0-r4` | — | 原固件 | 目标基础固件 |
| `libtasn1` | `4.19.0-r2` | — | 原固件 | 目标依赖解析 |
| `libtirpc` | `1.3.6-r1` | — | 原固件 | 目标依赖解析 |
| `libubox20240329` | `2025.07.23~49056d17-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libubus-lua` | `2025.10.17~60e04048-r1` | — | 原固件 | 目标依赖解析 |
| `libubus20250102` | `2025.10.17~60e04048-r1` | — | 原固件 | 旧 ABI，查 TODO |
| `libuci-lua` | `2025.01.20~16ff0bad-r1` | — | 原固件 | 目标依赖解析 |
| `libuci20250120` | `2025.01.20~16ff0bad-r1` | — | 原固件 | 目标基础固件 |
| `libuclient20201210` | `2024.10.22~88ae8f20-r1` | — | 原固件 | 目标基础固件 |
| `libucode20230711` | `2025.07.18~3f64c808-r1` | — | 原固件 | 目标基础固件 |
| `libudebug` | `2025.08.24~edeb4d6d` | — | 原固件 | 目标基础固件 |
| `libupnp` | `1.14.18-r2` | — | 原固件 | 目标依赖解析 |
| `liburing` | `2.7-r1` | — | 原固件 | 目标依赖解析 |
| `libustream-openssl20201210` | `2024.07.28~99bd3d2b-r1` | — | 原固件 | 目标基础固件 |
| `libuuid1` | `2.40.2-r1` | — | 原固件 | 目标基础固件 |
| `libuv1` | `1.48.0-r1` | — | 原固件 | 目标依赖解析 |
| `libv4l` | `1.28.0-r1` | — | 原固件 | 目标依赖解析 |
| `libvorbis` | `1.3.7-r2` | — | 原固件 | 目标依赖解析 |
| `libwebsockets-full` | `4.3.3-r1` | — | 原固件 | 目标依赖解析 |
| `libxtables12` | `1.8.10-r1` | — | 原固件 | 目标依赖解析 |
| `libyaml` | `0.2.5-r1` | — | 原固件 | 目标依赖解析 |
| `lm-sensors` | `3.6.0-r1` | — | 原固件 | 目标基础固件 |
| `logd` | `2024.04.26~85f10530-r1` | — | 原固件 | 目标基础固件 |
| `losetup` | `2.40.2-r1` | — | 原固件 | 官方 APK |
| `lsblk` | `2.40.2-r1` | — | 原固件 | 官方 APK |
| `lua` | `5.1.5-r11` | — | 原固件 | 官方 APK |
| `luci` | `25.306.51720~a833d72` | — | 原固件 | 目标基础固件 |
| `luci-app-acme` | `26.126.28706~6ac4a03` | 是 | 原固件 | 官方 APK |
| `luci-app-adguardhome` | `25.335.56274~b1cf551` | — | 原固件 | 官方 APK |
| `luci-app-advanced-reboot` | `1.1.0-r1` | — | 原固件 | 官方 APK |
| `luci-app-advancedplus` | `1.8.3` | — | 原固件 | sirpdboy APK |
| `luci-app-appfilter` | `6.1.1-r1` | — | 原固件 | 官方 APK |
| `luci-app-arpbind` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-attendedsysupgrade` | `25.325.38951~e55a026` | — | 原固件 | 目标基础固件 |
| `luci-app-autoreboot` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-baidudrive` | `1.0.0` | — | 安装后新增 | iStore APK |
| `luci-app-bandix` | `0.12.12-r5` | 是 | 原固件 | 第三方 APK |
| `luci-app-banip` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-cifs-mount` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-commands` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-ddns` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-ddns-go` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-diskman` | `0.2.13-r1` | — | 原固件 | 官方 APK |
| `luci-app-filemanager` | `25.336.82137~f4c9919` | — | 原固件 | 官方 APK |
| `luci-app-firewall` | `26.036.36217~e5298af` | — | 原固件 | 目标基础固件 |
| `luci-app-frpc` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-hd-idle` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-homeproxy` | `25.318.35044~0706fa8` | — | 原固件 | 官方 APK |
| `luci-app-ipsec-vpnd` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-minidlna` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-netwizard` | `1.9.2-r20250330` | — | 原固件 | sirpdboy APK |
| `luci-app-nlbwmon` | `26.126.28706~6ac4a03` | 是 | 原固件 | 官方 APK |
| `luci-app-oled` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-openclash` | `0.47.055` | — | 原固件 | 官方 APK |
| `luci-app-package-manager` | `25.306.51720~a833d72` | — | 原固件 | 目标基础固件 |
| `luci-app-partexp` | `2.0.2-r20251221` | — | 原固件 | 第三方 APK |
| `luci-app-passwall` | `25.12.16-r1` | — | 原固件 | 官方/第三方 APK |
| `luci-app-passwall2` | `26.1.16-r1` | — | 原固件 | 第三方 APK |
| `luci-app-quickstart` | `0.12.4-r1` | — | 原固件 | iStore 开关（默认开启） |
| `luci-app-ramfree` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-rtbwmon` | `1.1.0-1` | — | 安装后新增 | iStore APK |
| `luci-app-rtp2httpd` | `3.6.2-r1` | — | 原固件 | 官方/第三方 APK |
| `luci-app-samba4` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-statistics` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-store` | `0.1.32-1` | — | 原固件 | iStore 开关（默认开启） |
| `luci-app-tailscale` | `1.2.6` | — | 原固件 | 待迁移，查 TODO |
| `luci-app-taskplan` | `2.2.4` | — | 原固件 | 第三方 APK |
| `luci-app-timewol` | `20190309-r3` | — | 原固件 | 官方 APK |
| `luci-app-ttyd` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-turboacc` | `26.177.43426~f6bddfc` | — | 原固件 | Actions 编译，默认关闭服务，待验收 |
| `luci-app-uninstall` | `1.2.0` | — | 原固件 | 待迁移，查 TODO |
| `luci-app-unishare` | `1.0.0-r4-r3` | — | 原固件 | Actions 编译，待验收 |
| `luci-app-usb-printer` | `1.0-r2` | — | 原固件 | 官方 APK |
| `luci-app-vlmcsd` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-watchdog` | `1.0.6-r20250717` | — | 原固件 | sirpdboy APK |
| `luci-app-wol` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-app-zerotier` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-base` | `26.036.36217~e5298af` | — | 原固件 | 目标基础固件 |
| `luci-compat` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-acme-zh-cn` | `26.126.28706~6ac4a03` | 是 | 原固件 | 官方 APK |
| `luci-i18n-advanced-reboot-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-advancedplus-zh-cn` | `git-25.063.43858-4243994` | — | 原固件 | sirpdboy APK |
| `luci-i18n-appfilter-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-arpbind-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-attendedsysupgrade-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 目标基础固件 |
| `luci-i18n-autoreboot-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-baidudrive-zh-cn` | `git-26.153.21858-76924b9` | — | 安装后新增 | iStore APK |
| `luci-i18n-bandix-zh-cn` | `25.341.50859~dfcede3` | — | 原固件 | 第三方 APK |
| `luci-i18n-banip-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-base-zh-cn` | `26.036.36217~e5298af` | — | 原固件 | 目标基础固件 |
| `luci-i18n-cifs-mount-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-commands-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-dashboard-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-ddns-go-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-ddns-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-diskman-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-filemanager-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-firewall-zh-cn` | `26.036.36217~e5298af` | — | 原固件 | 目标基础固件 |
| `luci-i18n-frpc-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-hd-idle-zh-cn` | `26.018.23477~95628f1` | — | 原固件 | 官方 APK |
| `luci-i18n-homeproxy-zh-cn` | `25.318.34996~d3f7643` | — | 原固件 | 官方 APK |
| `luci-i18n-ipsec-vpnd-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-minidlna-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-netwizard-zh-cn` | `25.095.57929~603bfe4` | — | 原固件 | sirpdboy APK |
| `luci-i18n-nlbwmon-zh-cn` | `26.126.28706~6ac4a03` | 是 | 原固件 | 官方 APK |
| `luci-i18n-oled-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-package-manager-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 目标基础固件 |
| `luci-i18n-partexp-zh-cn` | `25.355.34625~38e15b6` | — | 原固件 | 第三方 APK |
| `luci-i18n-passwall-zh-cn` | `25.350.06350~ba7f272` | — | 原固件 | 官方/第三方 APK |
| `luci-i18n-quickstart-zh-cn` | `25.107.86262~725b97d` | — | 原固件 | iStore 开关（默认开启） |
| `luci-i18n-ramfree-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-rtbwmon-zh-cn` | `git-23.072.37344-dadcf42` | — | 安装后新增 | iStore APK |
| `luci-i18n-rtp2httpd-zh-cn` | `3.6.2` | — | 原固件 | 官方/第三方 APK |
| `luci-i18n-samba4-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-statistics-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-tailscale-zh-cn` | `250509.33792` | — | 原固件 | 待迁移，查 TODO |
| `luci-i18n-taskplan-zh-cn` | `git-25.161.47186-4c1fdaf` | — | 原固件 | 第三方 APK |
| `luci-i18n-timewol-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-ttyd-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-usb-printer-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-vlmcsd-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-i18n-watchdog-zh-cn` | `25.191.07803~ff47685` | — | 原固件 | sirpdboy APK |
| `luci-i18n-wol-zh-cn` | `26.030.72349~cfd9f87` | — | 原固件 | 官方 APK |
| `luci-i18n-zerotier-zh-cn` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-base` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-chartjs` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-ip` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-ipkg` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-jsonc` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-nixio` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-lib-taskd` | `1.0.25` | — | 原固件 | 第三方 APK |
| `luci-lib-xterm` | `4.18.0` | — | 原固件 | 第三方 APK |
| `luci-light` | `25.306.51720~a833d72` | — | 原固件 | 目标基础固件 |
| `luci-lua-runtime` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-mod-admin-full` | `25.306.51720~a833d72` | — | 原固件 | 目标基础固件 |
| `luci-mod-dashboard` | `25.306.51720~a833d72` | — | 原固件 | 官方 APK |
| `luci-mod-network` | `26.036.36217~e5298af` | — | 原固件 | 目标基础固件 |
| `luci-mod-status` | `25.325.38951~e55a026` | — | 原固件 | 目标基础固件 |
| `luci-mod-system` | `26.036.36217~e5298af` | — | 原固件 | 目标基础固件 |
| `luci-proto-ipv6` | `25.306.51720~a833d72` | — | 原固件 | 目标基础固件 |
| `luci-proto-ppp` | `25.337.67860~daf821a` | — | 原固件 | 目标基础固件 |
| `luci-theme-argon` | `2.4.3-r20250722` | — | 原固件 | 官方/第三方 APK |
| `luci-theme-bootstrap` | `26.018.63408~223ab33` | — | 原固件 | 目标基础固件 |
| `luci-theme-kucat` | `2.6.10-r20250720` | — | 原固件 | sirpdboy APK |
| `mdadm` | `4.3-r2` | — | 原固件 | 官方 APK |
| `microsocks` | `1.0.5-r3` | — | 原固件 | 官方 APK |
| `minidlna` | `1.3.3-r1` | — | 原固件 | 官方 APK |
| `mkf2fs` | `1.16.0-r3` | — | 原固件 | 目标基础固件 |
| `mount-utils` | `2.40.2-r1` | — | 原固件 | 官方 APK |
| `mtd` | `26` | — | 原固件 | 目标基础固件 |
| `mtr-json` | `0.95-r3` | 是 | 安装后新增 | 官方 APK |
| `net-tools-route` | `2.10-r1` | 是 | 安装后新增 | 官方 APK |
| `netifd` | `2025.05.23~7901e66c-r1` | — | 原固件 | 目标基础固件 |
| `nftables-json` | `1.1.1-r1` | — | 原固件 | 目标基础固件 |
| `nlbwmon` | `2024.02.21~c7616bcf-r1` | 是 | 原固件 | 官方 APK |
| `ntfs3-mount` | `10` | — | 原固件 | 目标基础固件 |
| `odhcp6c` | `2024.09.25~b6ae9ffa-r1` | — | 原固件 | 目标基础固件 |
| `odhcpd-ipv6only` | `2025.10.02~b14cf98c-r2` | — | 原固件 | 目标基础固件 |
| `openssh-sftp-server` | `9.9_p2-r1` | — | 原固件 | 官方 APK |
| `openssl-util` | `3.0.19-r1` | — | 原固件 | 官方 APK |
| `openwrt-keyring` | `2024.11.01~c5d6bdf2-r1` | — | 原固件 | 目标基础固件 |
| `opkg` | `2024.10.16~38eccbb1-r1` | — | 原固件 | 替换为 25.12.2 自带 apk |
| `p910nd` | `0.97-r14` | — | 原固件 | 官方 APK |
| `parted` | `3.6-r1` | — | 原固件 | 官方 APK |
| `partx-utils` | `2.40.2-r1` | — | 原固件 | 目标基础固件 |
| `ppp` | `2.5.1-r1` | — | 原固件 | 目标基础固件 |
| `ppp-mod-pppoe` | `2.5.1-r1` | — | 原固件 | 目标基础固件 |
| `procd` | `2024.12.22~42d39376-r1` | — | 原固件 | 目标基础固件 |
| `procd-seccomp` | `2024.12.22~42d39376-r1` | — | 原固件 | 目标基础固件 |
| `procd-ujail` | `2024.12.22~42d39376-r1` | — | 原固件 | 目标基础固件 |
| `python3` | `3.11.14-r1` | 是 | 安装后新增 | 官方 APK |
| `python3-asyncio` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-base` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-cgi` | `3.11.14-r1` | — | 安装后新增 | Python 模块变更，查 TODO |
| `python3-cgitb` | `3.11.14-r1` | — | 安装后新增 | Python 模块变更，查 TODO |
| `python3-codecs` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-ctypes` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-dbm` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-decimal` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-distutils` | `3.11.14-r1` | — | 安装后新增 | Python 模块变更，查 TODO |
| `python3-email` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-light` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-logging` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-lzma` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-multiprocessing` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-ncurses` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-openssl` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-pkg-resources` | `80.9.0-r1` | — | 安装后新增 | 官方 APK |
| `python3-pydoc` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-readline` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-sqlite3` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-unittest` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-urllib` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-uuid` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `python3-xml` | `3.11.14-r1` | — | 安装后新增 | 官方 APK |
| `quickstart` | `0.11.13-r1` | — | 原固件 | iStore 开关（默认开启） |
| `resize2fs` | `1.47.0-r2` | — | 原固件 | 官方 APK |
| `resolveip` | `2` | — | 原固件 | 官方 APK |
| `rpcd` | `2025.09.01~bba95191-r1` | — | 原固件 | 目标基础固件 |
| `rpcd-mod-file` | `2025.09.01~bba95191-r1` | — | 原固件 | 目标基础固件 |
| `rpcd-mod-iwinfo` | `2025.09.01~bba95191-r1` | — | 原固件 | 目标基础固件 |
| `rpcd-mod-luci` | `20240305-r1` | — | 原固件 | 目标基础固件 |
| `rpcd-mod-rpcsys` | `2025.09.01~bba95191-r1` | — | 原固件 | 目标基础固件 |
| `rpcd-mod-rrdns` | `20170710` | — | 原固件 | 目标基础固件 |
| `rpcd-mod-ucode` | `2025.09.01~bba95191-r1` | — | 原固件 | 目标基础固件 |
| `rrdtool1` | `1.0.50-r6` | — | 原固件 | 官方 APK |
| `rtp2httpd` | `3.6.2-r1` | — | 原固件 | 官方/第三方 APK |
| `ruby` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-bigdecimal` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-date` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-digest` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-enc` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-pstore` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-psych` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-stringio` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `ruby-yaml` | `3.3.10-r1` | — | 原固件 | 官方 APK |
| `samba4-libs` | `4.18.11-r1` | — | 原固件 | 官方 APK |
| `samba4-server` | `4.18.11-r1` | — | 原固件 | 官方 APK |
| `script-utils` | `2.40.2-r1` | — | 原固件 | 官方 APK |
| `shadow-common` | `4.8.1-r3` | — | 原固件 | 官方 APK |
| `shadow-useradd` | `4.8.1-r3` | — | 原固件 | 官方 APK |
| `shadow-utils` | `4.8.1-r3` | — | 原固件 | 官方 APK |
| `shadowsocks-rust-sslocal` | `1.24.0-r14` | — | 原固件 | 官方 APK |
| `shadowsocks-rust-ssserver` | `1.24.0-r14` | — | 原固件 | 官方 APK |
| `shellsync` | `0.2-r2` | — | 原固件 | 目标基础固件 |
| `simple-obfs-client` | `0.0.5-r4` | — | 原固件 | 官方 APK |
| `sing-box` | `1.12.17-r1` | — | 原固件 | 官方/第三方 APK |
| `smartd` | `7.4-r1` | — | 原固件 | 官方 APK |
| `smartmontools` | `7.4-r1` | — | 原固件 | 官方 APK |
| `socat` | `1.8.0.3-r2` | — | 原固件 | 官方 APK |
| `speedtest-cli` | `2.1.3-r1` | 是 | 安装后新增 | 待迁移，查 TODO |
| `ss` | `6.11.0-r1` | 是 | 安装后新增 | 官方 APK |
| `strongswan` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-charon` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-ipsec` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-minimal` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-aes` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-gmp` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-hmac` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-kernel-libipsec` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-kernel-netlink` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-mgf1` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-openssl` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-pubkey` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-random` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-sha1` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-socket-default` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-stroke` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-updown` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-x509` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-xauth-generic` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `strongswan-mod-xcbc` | `5.9.14-r8` | — | 原固件 | 官方 APK |
| `sysfsutils` | `2.1.0-r4` | — | 原固件 | 目标基础固件 |
| `tailscale` | `1.80.3-r1` | — | 原固件 | 官方 APK |
| `tar` | `1.35-r1` | — | 原固件 | 官方 APK |
| `taskd` | `1.0.3-2` | — | 原固件 | 第三方 APK |
| `tcping` | `2020.07.04~db910183-r1` | — | 原固件 | 官方/第三方 APK |
| `telnet-bsd` | `1.2-r1` | 是 | 安装后新增 | 官方 APK |
| `terminfo` | `6.4-r2` | — | 原固件 | 目标基础固件 |
| `ttyd` | `1.7.3-r1` | — | 原固件 | 官方 APK |
| `ubox` | `2024.04.26~85f10530-r1` | — | 原固件 | 目标基础固件 |
| `ubus` | `2025.10.17~60e04048-r1` | — | 原固件 | 目标基础固件 |
| `ubusd` | `2025.10.17~60e04048-r1` | — | 原固件 | 目标基础固件 |
| `uci` | `2025.01.20~16ff0bad-r1` | — | 原固件 | 目标基础固件 |
| `uclient-fetch` | `2024.10.22~88ae8f20-r1` | — | 原固件 | 目标基础固件 |
| `ucode` | `2025.07.18~3f64c808-r1` | — | 原固件 | 目标基础固件 |
| `ucode-mod-digest` | `2025.07.18~3f64c808-r1` | — | 原固件 | 官方 APK |
| `ucode-mod-fs` | `2025.07.18~3f64c808-r1` | — | 原固件 | 目标基础固件 |
| `ucode-mod-html` | `1` | — | 原固件 | 目标基础固件 |
| `ucode-mod-lua` | `1` | — | 原固件 | 官方 APK |
| `ucode-mod-math` | `2025.07.18~3f64c808-r1` | — | 原固件 | 目标基础固件 |
| `ucode-mod-ubus` | `2025.07.18~3f64c808-r1` | — | 原固件 | 目标基础固件 |
| `ucode-mod-uci` | `2025.07.18~3f64c808-r1` | — | 原固件 | 目标基础固件 |
| `uhttpd` | `2025.07.06~7e64e8ba-r4` | — | 原固件 | 目标基础固件 |
| `uhttpd-mod-ubus` | `2025.07.06~7e64e8ba-r4` | — | 原固件 | 目标基础固件 |
| `unishare` | `1.1.0-r6` | — | 原固件 | Actions 编译，待验收 |
| `unzip` | `6.0-r8` | — | 原固件 | 官方 APK |
| `urandom-seed` | `3` | — | 原固件 | 目标基础固件 |
| `urngd` | `2023.11.01~44365eb1-r1` | — | 原固件 | 目标基础固件 |
| `usign` | `2020.05.23~f1f65026-r1` | — | 原固件 | 目标基础固件 |
| `v2ray-geoip` | `202602050222-r1` | — | 原固件 | 官方/第三方 APK |
| `v2ray-geosite` | `20260208055239-r1` | — | 原固件 | 官方/第三方 APK |
| `v2ray-plugin` | `5.43.0-r1` | — | 原固件 | 官方 APK |
| `vlmcsd` | `2020.03.30~e5990804-r8` | — | 原固件 | 官方 APK |
| `watchdog` | `1-r5` | — | 原固件 | sirpdboy APK |
| `webdav2` | `4.3.1-r4` | — | 原固件 | Actions 编译，待验收 |
| `wget-ssl` | `1.24.5-r1` | — | 原固件 | 官方 APK |
| `xray-core` | `26.1.13-r1` | — | 原固件 | 官方/第三方 APK |
| `xtables-legacy` | `1.8.10-r1` | — | 原固件 | 官方 APK |
| `xz` | `5.6.2-r2` | — | 原固件 | 官方 APK |
| `xz-utils` | `5.6.2-r2` | — | 原固件 | 官方 APK |
| `zerotier` | `1.14.1-r14` | — | 原固件 | 官方 APK |
| `zlib` | `1.3.1-r1` | — | 原固件 | 目标基础固件 |
| `zoneinfo-africa` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-all` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-america` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-asia` | `2025c-r1` | — | 原固件 | 官方 APK |
| `zoneinfo-atlantic` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-australia-nz` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-core` | `2025c-r1` | — | 原固件 | 官方 APK |
| `zoneinfo-europe` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-indian` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-pacific` | `2025c-r1` | — | 安装后新增 | 官方 APK |
| `zoneinfo-poles` | `2025c-r1` | — | 安装后新增 | 官方 APK |
