# NixOS 配置

一个 flake 管理两台机器的系统和 Home Manager 配置。

| Flake 入口 | 主机 | 用途 |
| --- | --- | --- |
| `.#nixos` | `hosts/nixos/` | AMD 桌面机，使用 Plasma、Hyprland、桌面应用、Nix 下载代理和 MediaTek USB Wi-Fi |
| `.#server` | `hosts/server/` | Intel 笔记本服务器，通过 SSH 管理，保留 GTX 1650 Ti 的 CUDA 支持，合盖不休眠 |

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

服务器首次启用 NVIDIA 驱动后，重启并用 `nvidia-smi` 检查显卡。仓库的默认开发环境提供 CUDA 12.9 及其配套编译器和调试工具。

```sh
nix develop
nvcc -arch=sm_75 examples/cuda/vector-add.cu -o /tmp/cuda-vector-add
/tmp/cuda-vector-add
compute-sanitizer /tmp/cuda-vector-add
```
