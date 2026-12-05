# NixOS 配置

统一构建系统和 Home Manager：`sudo nixos-rebuild switch`（需将 `/etc/nixos` 链接到本仓库）。

```text
nixos-config/
├── flake.nix                  # 入口：引用 configuration.nix、home.nix、overlays/
├── flake.lock                 # 锁定依赖版本
├── configuration.nix          # 系统入口：引用硬件配置和下方系统模块
├── hardware-configuration.nix # 硬件、磁盘及文件系统
├── home.nix                   # 用户入口：引用下方用户模块
├── modules/
│   ├── system/                # configuration.nix 引用
│   │   ├── system.nix         # 用户、网络、语言、系统软件
│   │   ├── nix-proxy.nix       # Nix 下载代理
│   │   ├── power.nix           # 电源与合盖策略
│   │   └── mediatek-usb-wifi.nix # USB 无线网卡驱动
│   ├── desktop/
│   │   ├── desktop.nix        # 系统：Plasma、SDDM、桌面门户
│   │   ├── hyprland.nix       # 系统：Hyprland 会话
│   │   ├── input-method.nix   # 系统：Fcitx5
│   │   ├── hyprland/          # home.nix 引用
│   │   │   ├── default.nix    # Waybar、锁屏、桌面工具，读取 hyprland.lua
│   │   │   └── hyprland.lua   # 窗口、显示器、快捷键
│   │   ├── fcitx5/            # home.nix 引用
│   │   │   ├── default.nix    # 输入法配置，读取 Rime 数据
│   │   │   └── rime-data-flypy/ # 小鹤音形数据
│   │   └── rofi/              # home.nix 引用
│   │       ├── default.nix    # 启动器配置，读取 configs/
│   │       └── configs/       # Rofi 主题文件
│   └── programs/             # home.nix 直接引用各 .nix 文件
│       ├── common.nix         # 通用软件与字体
│       ├── browsers.nix       # 浏览器
│       ├── git.nix            # Git
│       ├── media.nix          # 媒体播放器
│       ├── vscode.nix         # VS Code
│       ├── xdg.nix            # 用户目录
│       └── shell/
│           ├── common.nix     # Fish
│           ├── starship.nix   # 命令提示符
│           └── terminals.nix  # Kitty
└── overlays/
    └── downloads.nix          # flake.nix 引用：软件源覆盖
```
