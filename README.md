# NixOS configuration

使用 nixos-unstable 和独立的 Home Manager，提供 KDE Plasma、i3 X11 和 Hyprland Wayland 会话。
Flake 入口仍是 `nixosConfigurations.nixos` 和 `homeConfigurations."cao@nixos"`。

## 目录

```text
flake.nix / flake.lock
hosts/nixos/
  default.nix                 # 当前主机、引导器、系统版本
  hardware-configuration.nix  # 原硬件配置，内容保持不变
modules/
  system.nix                  # Nix、网络、语言、字体、用户、SSH
  desktop.nix                 # SDDM + Breeze、KDE Plasma
  input-method.nix            # Fcitx5、GTK/Qt 插件、Rime 引擎
  i3.nix                      # i3 登录会话、锁屏、桌面门户
  hyprland.nix                # Hyprland/UWSM 会话、门户与锁屏认证
  power.nix                   # 合盖时按外接电源/电池决定是否休眠
home/
  default.nix                 # 导入全部用户模块
  fcitx5/                     # 输入法列表、KDE 集成
    rime-data-flypy/           # 自定义小鹤音形源文件
  i3/                         # config、keybindings、i3blocks.conf、scripts/
  hyprland/                   # Hyprland Lua 配置、Waybar、截图与锁屏
  programs/                   # 浏览器、常用软件、Git、媒体、VS Code、XDG
  polybar/                    # Catppuccin Mocha 状态栏、模块与来源说明
  rofi/                       # 应用启动器和菜单主题
  shell/                      # Fish、Starship、Kitty
wallpaper.jpg                 # 可选：自行放置的 i3 壁纸
```

`home/default.nix`、`home/programs/default.nix` 和 `home/shell/default.nix`
均通过显式 `imports` 组合子模块。添加模块时同步更新相应的导入列表。
当前只配置这台真实主机；新主机应创建自己的 `hosts/<name>`、硬件配置与 flake 入口。

## 应用

新增文件需要先被 Git 识别；无需提交。保存工作后执行：

```sh
cd ~/nixos-config
git add -N home hosts modules
sudo nixos-rebuild boot --flake .#nixos
nix build '.#homeConfigurations."cao@nixos".activationPackage' -o result-home
HOME_MANAGER_BACKUP_EXT=nixos-migration ./result-home/activate
```

如果同名的 `.nixos-migration` 备份已存在，先将该备份另行保存，再重新激活。
上述命令分别准备下次启动的系统和当前用户配置。重启后，在 SDDM 的会话菜单
选择 **i3**、**Hyprland (uwsm-managed)** 或 **Plasma**；默认仍为 Plasma Wayland。SDDM 登录界面使用 X11。
首次进入 i3 前务必完成 Home Manager 激活，否则不会加载本仓库的快捷键和外观。
后续也可用 `home-manager switch --flake ~/nixos-config#cao@nixos -b nixos-migration`。

如果 i3 提示缺少配置并启动首次配置向导，说明系统会话已安装，但用户配置尚未激活。
确认 `~/.config/i3/config` 是 Home Manager 创建的符号链接。完成激活后执行
`i3-msg restart` 加载配置；如果仍处于旧会话，注销并重新选择 i3，以启动完整的自启动程序。

原来的 `/etc/nixos` 保留；重建时指定本仓库路径。
`system.stateVersion` 和 `home.stateVersion` 保持为 `26.05`。

## 启动菜单与磁盘

systemd-boot 菜单保留最近 3 个已部署的 NixOS 系统代次，默认启动本次部署，
等待 8 秒。Windows 使用共用 EFI 分区中的原始 Windows Boot Manager；
启用 `rebootForBitlocker`，选择 Windows 时可经固件重新启动，以减少 TPM
启动测量变化引起的 BitLocker 恢复提示。系统代次的菜单限制不删除旧 Nix store 内容。

2026-11-17 已清除 `/dev/nvme0n1p4` 上的 Ubuntu，将其约 300 GiB 空间
加入原 `/dev/nvme0n1p5` 所在的 Btrfs，合计约 412 GiB。
两个分区共同组成 UUID 为 `278a398a-a116-49eb-b16a-ae8544fd49d3` 的文件系统，
供 `/`、`/home`、`/nix` 使用；两者都是系统所需的成员，不可单独格式化。
数据保持 `single`、元数据保持 `DUP`，两个成员位于同一块 SSD，不提供磁盘故障冗余。
initrd 包含 Btrfs 多设备发现规则，现有按文件系统 UUID 挂载的配置继续使用。

本次操作前的分区表、EFI 文件和配置备份，以及操作后的校验日志，
保存在 `/var/backups/nixos-ubuntu-merge-20261117/`（仅 root 可访问）。
该备份不包含 Ubuntu 用户数据，也不是整个磁盘的备份。

## Hyprland 会话

首次安装后重启一次，让 SDDM 加载新增会话，之后注销即可在会话菜单中切换。
选择 **Hyprland (uwsm-managed)**。使用 flake 锁定的 Hyprland
0.56 系列和 Lua 配置，源文件为 `home/hyprland/hyprland.lua`，由 Home Manager
生成 `~/.config/hypr/hyprland.lua`。UWSM 管理会话环境和退出时的进程清理，
Waybar、Dunst、Hypridle 和授权代理只从 Hyprland 启动。
保留现有 Fcitx5/Rime，配置 GTK 文件选择器和 Hyprland 屏幕共享门户。

### 自定义配置

源文件已附中文注释，按需要修改以下文件：

| 源文件 | 用途 |
| --- | --- |
| `home/hyprland/hyprland.lua` | 显示器、缩放、外观、输入、手势、自启动和快捷键 |
| `home/hyprland/default.nix` | 应用命令、截图、Hypridle、Hyprlock、Waybar 模块和 CSS |
| `modules/hyprland.nix` | 系统会话、XWayland、屏幕共享门户和锁屏认证 |

`~/.config/hypr/hyprland.lua`、`~/.config/hypr/hyprlock.conf`、
`~/.config/hypr/hypridle.conf` 和 `~/.config/waybar/` 是 Home Manager 生成的只读链接。
请修改仓库内源文件，随后应用：

```sh
home-manager switch --flake ~/nixos-config#cao@nixos
Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
```

在 Hyprland 会话内执行 `hyprctl reload` 或按 `Alt + Shift + C` 重载。
新自启动程序下次登录时启动。若只修改上述用户配置，无需 `sudo nixos-rebuild`；
修改系统模块才需执行 `sudo nixos-rebuild switch --flake ~/nixos-config#nixos`。

官方文档：[Lua 配置入门](https://wiki.hypr.land/configuring/core/)、
[全部配置选项](https://wiki.hypr.land/configuring/core/config-options/)、
[快捷键](https://wiki.hypr.land/configuring/core/binds/)、
[显示器与缩放](https://wiki.hypr.land/configuring/core/monitors/)。
在线文档随版本更新；本机 0.56.2 的原始配置示例和 Lua API 提示分别在
`/run/current-system/sw/share/hypr/hyprland.lua` 和
`/run/current-system/sw/share/hypr/stubs/hl.meta.lua`。
参考教程时使用 Lua 的 `hl.config` / `hl.bind` 写法。

### 快捷键

Hyprland 和 i3 的主修饰键均为 **Alt**。

| 快捷键 | 操作 |
| --- | --- |
| Alt + Enter | Kitty 终端 |
| Alt + D | Rofi 应用菜单 |
| Alt + E | Dolphin 文件管理器 |
| Alt + H/J/K/L 或方向键 | 切换窗口焦点 |
| Alt + Shift + H/J/K/L 或方向键 | 移动窗口 |
| Alt + 1…0 | 工作区 1…10 |
| Alt + Shift + 1…0 | 将窗口移至工作区 1…10 |
| Alt + F | 切换全屏 |
| Alt + Shift + Space | 切换浮动 |
| Alt + Shift + Q | 关闭窗口 |
| Alt + Ctrl + L | Hyprlock 锁屏 |
| Alt + Shift + C | 重载配置 |
| Alt + Shift + E | 注销 Hyprland 会话 |
| Print Screen | 选择区域并将截图复制到剪贴板 |
| Alt + 鼠标左/右键拖动 | 移动/调整窗口大小 |

支持三指横向滑动切换工作区、触控板轻触点击和自然滚动，以及音量、亮度和媒体键。
Hypridle 在休眠前锁屏，不额外设置自动闲置休眠；合盖策略沿用系统的电源规则。
状态栏可点击音量和网络模块打开对应设置。

Hyprland 全天启用 Hyprsunset 暖色滤镜（4500K），登录后自动开启，退出会话时停止。
在 `home/hyprland/default.nix` 的 `services.hyprsunset.settings.profile` 中修改
`temperature` 可调整暖色程度（数值越低越暖），`gamma = 1.0` 保持亮度。
配置文件为生成的 `~/.config/hypr/hyprsunset.conf`。
临时调节可执行 `hyprctl hyprsunset temperature 5000`，恢复配置执行
`hyprctl hyprsunset reset`；临时关闭暖色执行 `hyprctl hyprsunset identity`。
修改源文件并应用 Home Manager 后，执行 `systemctl --user restart hyprsunset` 即可生效。
官方说明：https://wiki.hypr.land/hypr-ecosystem/user/hyprsunset/

## i3 快捷键

i3 主修饰键为 `Alt`（Mod1）。

| 快捷键                | 操作                             |
| --------------------- | -------------------------------- |
| Alt + Enter           | Kitty 终端                       |
| Alt + D               | Rofi 应用启动器                  |
| Alt + /               | 快捷键提示                       |
| Alt + H/J/K/L         | 向左/下/上/右聚焦                |
| Alt + Shift + H/J/K/L | 移动窗口                         |
| Alt + 1…0            | 工作区 1…103                    |
| Alt + Shift + 1…0    | 移动窗口到工作区                 |
| Alt + F               | 全屏                             |
| Alt + Shift + Space   | 浮动窗口                         |
| Alt + R               | 调整大小，Enter/Esc 退出         |
| Alt + Shift + Q       | 关闭窗口                         |
| Alt + Shift + C / R   | 重载配置 / 重启 i3               |
| Alt + Ctrl + L        | 锁屏                             |
| Alt + Shift + E       | 锁屏、注销、挂起、重启、关机菜单 |

注销、重启、关机会二次确认。注销后回到 SDDM 选择桌面。
i3 启动 Fcitx5、通知、网络托盘、权限认证代理和自动锁屏。
状态栏使用 Polybar + Catppuccin Mocha 深色配色，提供工作区、日期时间、网络、
CPU 使用率、已用内存、电池、音量、系统托盘和电源菜单。
电池区分充电、充满、放电与低电量（20%），CPU 显示实际使用率。
左键点击音量切换静音，滚轮调整音量，右键打开音量控制；点击日期切换详细时间。
左侧 NixOS 图标打开 Rofi，右键显示快捷键提示；最右侧电源图标打开会话菜单。
样式与模块集中在 `home/polybar/config.ini`，参考来源和许可证在 `home/polybar/SOURCES.md`。
图标字体由 Home Manager 安装。Polybar 由用户服务管理，只从 i3 启动；
修改配置并应用 Home Manager 后，可执行 `systemctl --user restart polybar`。
旧的 `home/i3/i3blocks.conf` 和脚本保留，但当前不再使用 i3bar/i3blocks。
在仓库根目录放入 `wallpaper.jpg` 并执行 `git add -N wallpaper.jpg`，
重新应用 Home Manager 后生效；未放置时使用深色背景。

## i3 合盖和屏幕电源

接通外部电源时合盖关闭笔记本内屏，系统继续运行；电池供电时合盖进入
挂起到内存（suspend）。打开盖子时恢复内屏。外接显示器保持原有状态。
合盖时拔掉电源也会触发休眠；判断的是是否接通外部电源，电池充满时同样适用。

i3 禁用 X11 屏保、闲置熄屏和 DPMS 自动节能，系统不因闲置自动休眠。
手动锁屏、手动休眠及休眠前锁屏仍然可用。
`acpid` 统一执行合盖供电策略，避免外接显示器时 logind 的 docked 策略覆盖电池行为。
用户服务 `i3-lid-display` 每秒检查合盖状态，仅在状态变化时关闭/恢复内屏；
从休眠唤醒后也会重新检查，无需依赖可能在休眠期间丢失的开盖事件。
更改此策略需同时应用系统和 Home Manager 配置；仅应用 Home Manager 不会改变休眠行为。

## 添加用户软件

普通桌面软件放在 `home/programs/common.nix` 的 `home.packages` 列表中。例如添加
Firefox、Zotero 或其他 nixpkgs 软件：

```nix
home.packages = with pkgs; [ firefox zotero ];
```

先确认软件在当前 nixpkgs 中存在：

```sh
nix search nixpkgs zotero
```

编辑后重新激活 Home Manager：

```sh
nix build '.#homeConfigurations."cao@nixos".activationPackage' -o result-home
HOME_MANAGER_BACKUP_EXT=software-migration ./result-home/activate
```

激活完成后，软件会出现在 `~/.nix-profile/bin` 和应用菜单中；通常不需要重启。
需要系统服务、内核模块或所有用户共享的软件时，才放到 NixOS 模块的
`environment.systemPackages`，然后执行 `sudo nixos-rebuild switch --flake .#nixos`。

```sh
nix flake check --no-build
nix build .#nixosConfigurations.nixos.config.system.build.toplevel --no-link
nix build '.#homeConfigurations."cao@nixos".activationPackage' --no-link
nix flake update
```

## 软件构建下载超时的排查方法

### 使用 Clash 代理下载

当前 Clash Verge 的 HTTP/mixed 代理端口是 `127.0.0.1:7897`。仓库中的
`modules/nix-proxy.nix` 会把这个代理配置给 `nix-daemon`，因此普通用户执行的
`nix build`、Home Manager 构建以及固定输出源文件下载都会尝试经过 Clash。
这要求 Clash 在构建期间保持运行；Clash 停止时，下载会因为代理不可用而失败，
不会自动绕过代理直连。

首次启用或修改代理配置后，应用系统配置：

```sh
sudo nixos-rebuild switch --flake .#nixos
systemctl show nix-daemon -p Environment
```

确认代理本身可用：

```sh
curl -x http://127.0.0.1:7897 -I \
  --connect-timeout 8 --max-time 20 https://cache.nixos.org/nix-cache-info
```

如果 `curl` 成功而 Nix 仍然超时，先检查 `nix-daemon` 是否已经重启并显示上述
代理环境；如果两者都失败，则是 Clash 节点、规则或上游地址的问题。临时不使用
代理时，应关闭 `modules/nix-proxy.nix` 中的 daemon 代理设置并重新应用系统，
不要给单次命令随意添加受限的 Nix daemon 设置。

### Zotero 官方二进制的运行环境

Zotero 官方 Linux 压缩包包含自己的 Firefox 运行库，不能直接在 NixOS 的普通
环境中执行，否则会出现 `NixOS cannot run dynamically linked executables` 或启动
后段错误。`overlays/downloads.nix` 使用 `buildFHSEnv` 提供标准 Linux 运行时，
并保留 Zotero 自带库；更新版本时应同步检查桌面入口和 FHS 依赖。

2026-10-31：微信旧包使用 Internet Archive 的历史快照，当前网络连接超时。
腾讯官方 AppImage 可访问，但其内容已更新到 4.1.13，不能沿用旧包 4.1.1.8 的哈希。
`overlays/downloads.nix` 已改用官方地址，并固定核实后的版本与 SHA-256。
官方链接为滚动链接：未来出现 hash mismatch 时，应重新核实来源和包内版本，
再更新版本和哈希，不要仅复制报错中的新哈希而跳过核实。

1. 在仓库目录运行带日志的构建，观察具体卡在哪个地址：

   ```sh
   nix build '.#homeConfigurations."cao@nixos".activationPackage' -o result-home -L
   ```

2. 区分缓存下载与软件上游下载。`copying path ... from ...` 是缓存下载；
   `trying https://...` 通常是包的源文件下载。更换 Nix 缓存源不会自动替换软件官网。
   `nix-cache-info` 返回 200 只说明缓存入口可访问，不代表所有包文件可下载。

3. 对日志中的实际地址测试连接：

   ```sh
   curl -IL --connect-timeout 8 --max-time 20 '实际下载地址'
   ```

   HEAD 结果仅作初步判断，最终要用实际下载验证。必要时加 `-4` 比较 IPv4，
   但不要在没有验证前全局关闭 IPv6。

4. 优先使用软件厂商的可访问地址，通过 overlay 替换来源并保留固定哈希。
   同一版本的备用地址只有在提供完全相同文件时才能共用哈希。
   若必须使用代理，注意 Nix 的下载可能由系统 `nix-daemon` 执行；
   终端里的代理变量不保证传到 daemon。应配置 daemon 的代理环境，
   或先在可联网环境下载并用 Nix 校验、导入源文件，不要关闭哈希或 TLS 验证。

5. 下载完成的官方文件可先核对包内版本，再计算与导入哈希：

   ```sh
   nix hash file /绝对路径/安装包
   nix store prefetch-file --name '与fetchurl一致的文件名' \
     --expected-hash '核对后的sha256-...' file:///绝对路径/安装包
   ```

   文件名、内容和固定哈希应与 `fetchurl` 配置一致；这只导入下载文件，
   之后仍需构建并激活 Home Manager。

6. 构建成功后再激活，使用 `&&` 避免构建失败时误激活旧的 result-home：

   ```sh
   nix build '.#homeConfigurations."cao@nixos".activationPackage' -o result-home -L &&
   HOME_MANAGER_BACKUP_EXT=software-migration ./result-home/activate
   ```

普通用户传递某些 Nix 网络选项可能提示 restricted setting，说明 daemon 未接受该设置；
不要通过扩大 trusted-users 权限来解决普通下载问题。需要持久化的 daemon 设置放到
系统 Nix 配置中，再重建系统；缩短超时只能更快报告失败，不能修复不可达的上游。
