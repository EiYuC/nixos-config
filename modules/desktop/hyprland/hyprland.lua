-- Hyprland 0.56：中文自定义说明（主修饰键 Alt）。
-- 编辑本源文件：~/nixos-config/modules/desktop/hyprland/hyprland.lua
-- ~/.config/hypr/hyprland.lua 是 Home Manager 生成的只读链接，请不要直接修改。
-- terminal / launcher / polkit / screenshot 由同目录 default.nix 在文件前面定义。
-- 修改应用命令、Waybar、锁屏、休眠前锁屏逻辑：编辑 default.nix。
-- 保存后执行：
--   sudo nixos-rebuild switch
-- 在 Hyprland 内可再按 Alt+Shift+C 重载；新增自启动程序需要下次登录才启动。
-- 官方 Lua 配置入口：https://wiki.hypr.land/configuring/core/
-- 当前安装版本的示例：/run/current-system/sw/share/hypr/hyprland.lua

-- 1. 显示器：空 output 匹配没有专门配置的显示器；使用首选模式、自动排列和缩放。
-- 在 Hyprland 会话执行 hyprctl monitors 查看接口名称、分辨率和缩放。
-- 为某个屏幕固定设置时，添加一条指定 output 的规则，例如（接口名仅为示例）：
-- hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- 2. 会话环境：Qt / XWayland 输入法、Electron 的 Wayland 支持和鼠标指针大小。
-- 中文输入方案本身在 ../fcitx5/default.nix；不要随意移除输入法环境变量。
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("NIXOS_OZONE_WL", "1")
hl.env("XCURSOR_SIZE", "24")

-- 3. 外观与输入：Lua 的 true/false 表示启用/禁用，-- 后面是注释。
-- 表内每个字段以逗号分隔；颜色可写 rgb(RRGGBB) 或 rgba(RRGGBBAA)。
hl.config({
    general = {
        gaps_in = 0,     -- 平铺窗口之间的内间距；0 为无间距。
        gaps_out = 5,   -- 窗口区域与屏幕边缘之间的外间距。
        border_size = 2, -- 窗口边框宽度。
        layout = "dwindle", -- 自动递归分割；切换布局前查阅对应版本的布局文档。
        -- 焦点窗口使用蓝色边框，非焦点窗口使用灰色。
        col = { active_border = "rgb(5294e2)", inactive_border = "rgb(383c4a)" },
    },
    -- rounding 控制圆角；blur 控制背景模糊，size / passes 越大通常越消耗 GPU。
    decoration = { rounding = 15, blur = { enabled = false, size = 1, passes = 1 } },
    animations = { enabled = false }, -- 改为 false 可关闭窗口和工作区动画。
    input = {
        kb_layout = "us", -- 键盘物理布局；中文由 Fcitx5 提供，无需改成 cn。
        follow_mouse = 0, -- 鼠标经过窗口时不自动切换键盘焦点。
        -- natural_scroll：自然滚动；tap_to_click：触控板轻触点击。
        touchpad = { natural_scroll = true, tap_to_click = true },
    },
    dwindle = { preserve_split = true }, -- 保留已有分割方向，减少布局意外翻转。
    -- 关闭 Hyprland 标志，选用内置第 0 张壁纸；图片壁纸可另配 hyprpaper。
    misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
})
-- 三指横向滑动切换工作区；fingers 改为 4 可使用四指。
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- 4. 自启动：仅在会话首次启动时运行，配置重载不会重复启动这些程序。
-- uwsm app 让程序跟随本次桌面会话退出，避免跨会话残留。
-- waybar：状态栏；dunst：通知；hypridle：休眠前锁屏；polkit：管理员授权弹窗。
hl.on("hyprland.start", function()
    for _, command in ipairs({ "waybar", "dunst", "hypridle", polkit }) do
        hl.exec_cmd("uwsm app -- " .. command)
    end
    -- Fcitx5 也有 XDG 自启动入口；重复调用会自行退出。
    hl.exec_cmd("fcitx5 -d")
end)

-- 5. 快捷键：只修改这一行即可统一更换主键（ALT / SUPER / CTRL）。
-- " .. " 用于拼接字符串；Return=回车，space=空格，SHIFT/CTRL 可叠加。
local mod = "ALT"
-- run 用于启动外部命令；hl.dsp.* 用于执行窗口管理器内部操作。
-- 添加程序示例：run(mod .. " + B", "firefox")；新软件还需加入 Nix 包列表。
local function run(key, command)
    hl.bind(key, hl.dsp.exec_cmd("uwsm app -- " .. command))
end
run(mod .. " + Return", terminal) -- Alt+Enter：终端（具体命令见 default.nix）。
run(mod .. " + D", launcher)      -- Alt+D：应用启动器。
run(mod .. " + Tab", windowMenu)
run(mod .. " + P", powerMenu)
run(mod .. " + M", keyboardPointer)
run(mod .. " + E", "dolphin")    -- Alt+E：文件管理器。
run(mod .. " + CTRL + L", "hyprlock") -- Alt+Ctrl+L：锁屏。
run("Print", screenshot)          -- Print Screen：区域截图复制到剪贴板，Esc 取消。
-- 关闭窗口、切换全屏、切换平铺/浮动；action="toggle" 表示切换状态。
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
run(mod .. " + SHIFT + C", "hyprctl reload") -- 重载已生成的配置，不会构建 Nix 源文件。
-- Alt+Shift+E 立即注销当前 Hyprland 会话，使用前保存工作。
run(mod .. " + SHIFT + E", "uwsm stop")

-- Alt+H/J/K/L 或方向键：切换焦点；加 Shift：向该方向移动窗口。
for key, direction in pairs({ H = "left", J = "down", K = "up", L = "right",
                             left = "left", down = "down", up = "up", right = "right" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end
-- Alt+1…0：工作区 1…10；加 Shift：把当前窗口移至该工作区。
for workspace = 1, 10 do
    local key = tostring(workspace % 10) -- 第 10 个工作区对应数字键 0。
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end
-- 按 Alt+鼠标左键拖动窗口；Alt+右键拖动调整大小。272/273 是鼠标按键代码。
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- 6. 笔记本功能键：无需 Alt；5% 是每次音量/亮度的调整幅度，可自行更改。
-- @DEFAULT_*@ 跟随系统默认音频设备；XF86* 是键盘功能键的键名。
for key, command in pairs({
    XF86AudioRaiseVolume = "pactl set-sink-volume @DEFAULT_SINK@ +5%",
    XF86AudioLowerVolume = "pactl set-sink-volume @DEFAULT_SINK@ -5%",
    XF86AudioMute = "pactl set-sink-mute @DEFAULT_SINK@ toggle",
    XF86AudioMicMute = "pactl set-source-mute @DEFAULT_SOURCE@ toggle",
    XF86MonBrightnessUp = "brightnessctl set +5%",
    XF86MonBrightnessDown = "brightnessctl set 5%-",
    XF86AudioPlay = "playerctl play-pause",
    XF86AudioNext = "playerctl next",
    XF86AudioPrev = "playerctl previous",
}) do
    -- locked：锁屏时仍可用；repeating：长按时连续触发。
    hl.bind(key, hl.dsp.exec_cmd(command), { locked = true, repeating = true })
end
