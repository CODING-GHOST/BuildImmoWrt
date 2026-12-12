# 软路由迁移 TODO

## 功能包缺口

Turbo ACC、Unishare、KuCat 设置工具和高级卸载适配版已接入 25.12.2 ISO 的 Actions 编译步骤，等首次构建验收。

- 旧路由器使用 `luci-app-uninstall` 1.2.0。[wukongdaily/store 的固定版本](https://github.com/wukongdaily/store/blob/7d68c85c1236d9482b867737eaff425d224b2e79/run/x86/luci-app-uninstall-v1.2.0.run) 中可找到同版 IPK。包元数据依赖 `opkg`，Lua 后端也只调用 `opkg`。GitHub 上尚未找到这一版的公开源码工程及适配 25.12.2 的 APK。

- [x] Turbo ACC 用 25.12.2 SDK 从 [上游提交 530092c 的 LuCI 包](https://github.com/chenmozhijin/turboacc/blob/530092c532839efb96e9f328d34dbf3adff4b557/luci-app-turboacc/Makefile) 编译。保留 Flow Offload、FullCone 和 BBR，禁用 Shortcut-FE，使用目标固件已有的防火墙及内核模块。镜像默认禁用该服务，加速开关也设为关闭。
- [ ] 首次构建核对 manifest 里的 Turbo ACC，试装后确认 LuCI 页面和关闭状态；手动启用时分别验证透明代理和流量统计。若需要 Shortcut-FE，按目标内核另做源码适配。
- [ ] [Linsen-Gao 高级卸载](https://github.com/Linsen-Gao/luci-app-advanced-uninstall/tree/bb04df40b1fefbeb6ef467de83c1d05c2c1e7e59) 的 25.12.2 适配版已接入。用产物 manifest 和 VM 验证「系统 → 高级卸载」的筛选与批量卸载。适配版使用 LuCI 软件包管理器的权限和后端。
- [ ] 核对缺失工具的旧配置或脚本，再决定补编或换用目标系统提供的功能。

### Unishare 编译与集成

| APK | 已核对的源码版本 | 依赖 |
| --- | --- | --- |
| `luci-app-unishare` | [1.0.2-r1](https://github.com/linkease/nas-packages-luci/blob/4b5cec731597b60b9644635ca72983655d2aa58f/luci/luci-app-unishare/Makefile) | `unishare` |
| `unishare` | [1.1.2-r1](https://github.com/linkease/nas-packages/blob/a3f9f1053732101739fcd832f98f8c999f9e7476/network/services/unishare/Makefile) | `webdav2`、`samba4-server` |
| `webdav2` | [4.3.2-r1](https://github.com/linkease/nas-packages/blob/a3f9f1053732101739fcd832f98f8c999f9e7476/network/services/webdav2/Makefile) | 编译需要目标 SDK 的 `golang/host` |

- [x] 25.12.2 ISO 工作流使用固定版本的 [ImmortalWrt SDK](https://downloads.immortalwrt.org/releases/25.12.2/targets/x86/64/) 运行 [编译脚本](../shell/build-router-apks.sh)，把三份 APK 交给 [打包脚本](../x86-64/build25.sh)。`samba4-server` 由目标官方源提供。
- [ ] 首次跑 Actions 时确认 SDK 编译成功，三个 APK 都输出到 `shell/apk/x86_64/25.12.2/unishare/`。
- [ ] 核对产物 manifest 含这 3 个 APK 和 `samba4-server`，试装后验证 LuCI 页面、SMB 和 WebDAV。

## 兼容变更

- [ ] 高级设置、网络设置向导、Watchdog 和酷猫主题的 APK 已入清单，首次启动核对新版向导、Watchdog 探测条件和「系统 → KuCat 设置」页面。
- [ ] `acme` → acme-acmesh + acme-common，保留 acme-acmesh-dnsapi 和 LuCI。
- [ ] 旧版 `luci-app-tailscale` 及其中文包暂缺同名 APK。镜像保留旧机已有的 `tailscale` 命令行，未选社区版 LuCI 替代包。
- [ ] `speedtest-cli` 暂缺同名 APK，未选 `speedtest-go` 替代。
- [ ] `opkg` → 25.12.2 自带 apk。

- [ ] 确认旧脚本是否使用 25.12.2 索引里已无同名包的 Python 模块：`python3-cgi`, `python3-cgitb`, `python3-distutils`。目标版 `python3` 仍会预装。
- [ ] 旧 ABI 库不作为 25.12.2 的安装硬依赖，请对照新镜像的 ABI 和 manifest：`libblobmsg-json20240329`, `libbz2-1.0`, `libiptext6-0`, `libjson-script20240329`, `liblua5.3-5.3`, `libnghttp2-14`, `libpython3-3.11`, `libruby3.3`, `libsqlite3-0`, `libubox20240329`, `libubus20250102`。
- [ ] 用产物 manifest 核对同名库的依赖安装结果。首次启动后核对网络接口、Tailscale、ACME、BaiduDrive、rtbwmon、OpenClash 和 iStore；服务配置及账号由用户单独迁移。
- [ ] 完整运行一次 ISO 工作流并检查产物。当前已完成源索引对照和脚本静态验证，尚未用 ImageBuilder 运行包依赖求解或生成 ISO。

[路由器全量包清单](Router-Packages.md)
