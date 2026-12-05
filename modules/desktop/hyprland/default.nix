{ lib, pkgs, ... }:

# Hyprland 用户配套配置。窗口/显示器/快捷键请编辑同目录 hyprland.lua。
# 本文件负责安装工具、设置程序路径，以及生成锁屏、Hypridle 和 Waybar 配置。
# 应用修改：sudo nixos-rebuild switch
# ~/.config/hypr 和 ~/.config/waybar 下的文件是生成结果，请编辑这里的源文件。
let
  # 截图流程：slurp 框选区域 → grim 截图 → wl-copy 写入剪贴板。
  # 取消框选正常退出；当前不会自动保存 PNG 到磁盘。
  screenshot = pkgs.writeShellScript "hyprland-screenshot" ''
    set -eu
    region=$(${pkgs.slurp}/bin/slurp) || exit 0
    ${pkgs.grim}/bin/grim -g "$region" - | ${pkgs.wl-clipboard}/bin/wl-copy --type image/png
    ${pkgs.libnotify}/bin/notify-send "截图已复制" "可直接粘贴到聊天或图片编辑器"
  '';
  powerMenu = pkgs.writeShellScript "hyprland-power-profile" ''
    set -eu
    powerprofilesctl=${pkgs.power-profiles-daemon}/bin/powerprofilesctl
    notify=${pkgs.libnotify}/bin/notify-send
    current=$("$powerprofilesctl" get) || {
      "$notify" "Power profile" "Could not read the current profile."
      exit 1
    }
    profiles=$(LC_ALL=C "$powerprofilesctl" list)
    choice=$(printf '%s\n' "$profiles" |
      ${pkgs.gnused}/bin/sed -nE 's/^[* ]*(performance|balanced|power-saver):$/\1/p' |
      ${pkgs.rofi}/bin/rofi -dmenu -no-custom -p 'Power profile' -mesg "Current: $current") || exit 0
    if message=$("$powerprofilesctl" set "$choice" 2>&1); then
      "$notify" "Power profile" "$choice"
    else
      "$notify" "Could not change power profile" "$message"
      exit 1
    fi
  '';
in
{
  home.packages = with pkgs; [
    hypridle grim slurp wl-clipboard
    dunst networkmanagerapplet polkit_gnome
    brightnessctl playerctl pulseaudio pavucontrol
  ];

  # 全天暖色护眼：只有一个 00:00 配置，登录时立即应用，不会在白天自动关闭。
  # temperature 越低越偏黄：5000 较淡，4500 适中，4000 更暖；gamma=1.0 保持亮度。
  services.hyprsunset = {
    enable = true;
    systemdTarget = "wayland-session@hyprland.desktop.target";
    settings.profile = [ {
      time = "00:00";
      temperature = 4500;
      gamma = 1.0;
      identity = false;
    } ];
  };
  # 与本机 UWSM 的 Hyprland 会话绑定；退出时停止，异常退出自动重启。
  systemd.user.services.hyprsunset.Unit = {
    After = lib.mkForce [ "wayland-session@hyprland.desktop.target" ];
    PartOf = lib.mkForce [ "wayland-session@hyprland.desktop.target" ];
  };

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;       # Hyprland 由系统 modules/hyprland.nix 安装，避免两套版本。
    portalPackage = null; # 屏幕共享门户也由系统模块安装。
    configType = "lua";
    # 会话生命周期由 UWSM 管理，不要重复启用 Home Manager 的会话管理。
    systemd.enable = false;
    extraConfig = ''
      -- 这些命令路径由 Nix 注入；修改这里可更换终端、启动器等程序。
      -- Let Hyprland tile new terminals instead of restoring Kitty's cached maximized state.
      local terminal = "${pkgs.kitty}/bin/kitty -o remember_window_size=no"
      local launcher = "${pkgs.rofi}/bin/rofi -show drun"
      local windowMenu = "${pkgs.rofi}/bin/rofi -show window"
      local powerMenu = "${powerMenu}"
      local keyboardPointer = "${pkgs.wl-kbptr}/bin/wl-kbptr -o modes=tile,bisect"
      local polkit = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
      local screenshot = "${screenshot}"
    '' + builtins.readFile ./hyprland.lua;
  };

  # Hypridle 只从 Hyprland 自启动；不设置自动闲置超时，沿用系统合盖电源策略。
  # lock_cmd 防止重复启动锁屏；before_sleep_cmd 在系统休眠前请求锁屏。
  # 下面引号内是 Hypridle 配置语法，注释使用 #（不是 Lua 的 --）。
  xdg.configFile."hypr/hypridle.conf".text = ''
    general {
      lock_cmd = pidof hyprlock || hyprlock
      before_sleep_cmd = loginctl lock-session
    }
  '';

  programs.hyprlock = {
    enable = true;
    settings = {
      general = { hide_cursor = true; ignore_empty_input = true; }; # 隐藏鼠标，忽略空密码提交。
      # monitor="" 应用于所有显示器；纯色背景可直接修改 color。
      background = [ { monitor = ""; color = "rgb(1e222a)"; } ];
      input-field = [ {
        monitor = "";
        size = "300, 55";    # 密码框宽度、高度。
        position = "0, -60"; # 相对屏幕中心的偏移。
        dots_center = true;
        fade_on_empty = false;
        inner_color = "rgb(282c34)";
        outer_color = "rgb(5294e2)";
        font_color = "rgb(ffffff)";
        placeholder_text = "Password"; # 未输入密码时的提示文字。
      } ];
    };
  };

  programs.waybar = {
    enable = true;
    systemd.enable = false; # 由 hyprland.lua 自启动，避免登录 Plasma 时也出现。
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 30;  # 状态栏高度。
      spacing = 12; # 模块之间的间隔。
      # 修改下面三个列表可重排、移除模块；模块名对应下方同名设置。
      modules-left = [ "hyprland/workspaces" "hyprland/window" ];
      modules-center = [ "clock" ];
      modules-right = [ "cpu" "memory" "pulseaudio" "network" "power-profiles-daemon" "battery" "tray" ];
      "hyprland/workspaces" = { "on-click" = "activate"; "sort-by-number" = true; };
      "hyprland/window"."max-length" = 45;
      clock = { format = "{:%m-%d %a %H:%M}"; "tooltip-format" = "{:%Y-%m-%d %A}"; }; # 日期格式；加 :%S 可显示秒。
      cpu.format = "CPU {usage}%";
      memory.format = "RAM {}%";
      pulseaudio = {
        format = "VOL {volume}%";
        "format-muted" = "MUTE";
        "on-click" = "${pkgs.pavucontrol}/bin/pavucontrol";
      };
      network = {
        "format-wifi" = "{essid} {signalStrength}%";
        "format-ethernet" = "LAN {ipaddr}";
        "format-disconnected" = "Offline";
        "max-length" = 24;
        "on-click" = "${pkgs.networkmanagerapplet}/bin/nm-connection-editor";
      };
      battery = {
        bat = "BAT0"; # 电池名称可在 /sys/class/power_supply/ 查看。
        format = "BAT {capacity}%";
        "format-charging" = "AC {capacity}%";
        states = { warning = 25; critical = 10; };
      };
      "power-profiles-daemon" = {
        format = "{icon}";
        "format-icons" = {
          power-saver = "Saver";
          balanced = "Balanced";
          performance = "Performance";
        };
        "tooltip-format" = "Power profile: {profile}\nClick to cycle profiles";
      };
      tray.spacing = 8;
    };
    # CSS 外观：字体/字号、背景色、工作区选中颜色、电池警告颜色。
    # 引号内使用 CSS 的 /* 注释 */，不要写 Nix 的 # 注释。
    style = ''
      * { font-family: monospace; font-size: 13px; }
      window#waybar { background: #1e222a; color: #d8dee9; }
      #workspaces button { color: #a0a0a0; padding: 0 9px; border-radius: 0; }
      #workspaces button.active { color: #ffffff; background: #5294e2; }
      #window { padding-left: 8px; }
      #tray { padding-right: 12px; }
      #power-profiles-daemon.power-saver { color: #98c379; }
      #power-profiles-daemon.performance { color: #e5c07b; }
      #battery.warning { color: #e5c07b; }
      #battery.critical { color: #e06c75; }
    '';
  };
}
