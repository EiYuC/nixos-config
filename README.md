# NixOS 配置

一个 flake 管理两台机器的系统和 Home Manager 配置。

| Flake 入口 | 主机 | 用途 |
| --- | --- | --- |
| `.#nixos` | `hosts/nixos/` | AMD 桌面机，使用 Plasma、Hyprland、桌面应用、Nix 下载代理和 MediaTek USB Wi-Fi |
| `.#server` | `hosts/server/` | Intel 笔记本服务器，平时通过 SSH 管理，本地使用 KDE Plasma 和 Clash Verge，合盖不休眠 |

每个主机目录都有 `default.nix`、`hardware-configuration.nix` 和 `home.nix`。磁盘、CPU 和引导配置随主机管理。系统基础配置在 `modules/system/system.nix`，两台机器共用的 Git、Fish、Starship 和开发工具在 `modules/programs/common.nix`。桌面机额外导入 `modules/desktop/` 和桌面应用模块。

先在对应机器上构建，再用同一个入口应用配置。首次部署服务器时显式选择 `#server`，因为本机原来的主机名也是 `nixos`。

```sh
# 本机服务器
nixos-rebuild build --flake .#server
sudo nixos-rebuild switch --flake .#server

# AMD 桌面机
nixos-rebuild build --flake .#nixos
sudo nixos-rebuild switch --flake .#nixos
```

## CUDA

服务器系统提供 GTX 1650 Ti 的 NVIDIA 驱动，可用 `nvidia-smi` 检查显卡。CUDA Toolkit 由 `~/cuda-learning` 自己的 flake 管理。首次进入时授权 `.envrc`，之后 direnv 会在进入目录时加载工具链，离开目录时恢复原来的环境。

```sh
cd ~/cuda-learning
direnv allow
nvcc --version
```

## Clash Verge

在服务器本地登录 KDE，从 Konsole 启动 Clash Verge。首次使用时在应用中导入并启用自己的配置。

```sh
nohup clash-verge > ~/.cache/clash-verge.log 2>&1 &
```

Clash 正在运行时，服务器上的本地终端和 SSH 会话都可以使用 `127.0.0.1:7897`。可以只为一条命令启用代理。

```sh
curl --proxy http://127.0.0.1:7897 -I https://github.com
```

也可以给当前 Bash 或 Fish 会话中支持代理环境变量的命令启用代理。

```sh
export http_proxy=http://127.0.0.1:7897
export https_proxy=$http_proxy
export no_proxy=localhost,127.0.0.1,::1
```
