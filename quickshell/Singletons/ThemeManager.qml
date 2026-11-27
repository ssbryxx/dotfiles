pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string themeBase:   Quickshell.env("HOME") + "/.config/themes"
    readonly property string currentLink: themeBase + "/current"
    readonly property string home:        Quickshell.env("HOME")

    property var pendingTheme: null
    property bool applying: false

    // Wallpaper du thème actif — chargé/écrit via meta.json
    property string currentWallpaperPath: ""
    property bool currentWallpaperLocked: false

    function shellQ(s) {
        return "'" + s.replace(/'/g, "'\\''") + "'"
    }

    function metaPath(themeId) {
        return root.themeBase + "/" + themeId + "/meta.json"
    }

    // Applique wallpaper au boot une fois awww-daemon prêt
    Timer {
        interval: 1500
        repeat: false
        running: true
        onTriggered: root.refreshMeta(true)
    }

    // ── Lecture meta.json du thème actif ──
    function refreshMeta(applyWallpaper) {
        metaReadProc.applyAfter = applyWallpaper === true
        metaReadProc.command = ["sh", "-c", "cat " + shellQ(root.metaPath(Theme.active)) + " 2>/dev/null || echo '{}'"]
        metaReadProc.running = false
        metaReadProc.running = true
    }

    Process {
        id: metaReadProc
        property bool applyAfter: false
        command: ["sh", "-c", "true"]
        stdout: StdioCollector {
            onStreamFinished: {
                var wp = ""
                var locked = false
                try {
                    var data = JSON.parse(text.trim() || "{}")
                    if (typeof data.wallpaperPath === "string") wp = data.wallpaperPath
                    if (typeof data.wallpaperLocked === "boolean") locked = data.wallpaperLocked
                } catch (e) {
                    wp = ""; locked = false
                }
                root.currentWallpaperPath = wp
                root.currentWallpaperLocked = locked
                if (metaReadProc.applyAfter && wp.length > 0)
                    Walls.apply(wp)
            }
        }
    }

    // ── Assigner un wallpaper au thème actif ──
    function setWallpaperForCurrentTheme(path) {
        if (root.currentWallpaperLocked) return
        if (!path || path.length === 0) return
        root.currentWallpaperPath = path
        Walls.apply(path)
        writeMetaProc.command = ["sh", "-c",
            "printf '%s' " + shellQ(JSON.stringify({ wallpaperPath: path, wallpaperLocked: root.currentWallpaperLocked })) +
            " > " + shellQ(root.metaPath(Theme.active))]
        writeMetaProc.running = false
        writeMetaProc.running = true
    }

    function toggleWallpaperLock() {
        var newLocked = !root.currentWallpaperLocked
        root.currentWallpaperLocked = newLocked
        writeMetaProc.command = ["sh", "-c",
            "printf '%s' " + shellQ(JSON.stringify({ wallpaperPath: root.currentWallpaperPath, wallpaperLocked: newLocked })) +
            " > " + shellQ(root.metaPath(Theme.active))]
        writeMetaProc.running = false
        writeMetaProc.running = true
    }

    Process { id: writeMetaProc; command: ["sh", "-c", "true"] }

    // ── Changement de thème ──
    function apply(t) {
        if (applying) return
        applying = true
        pendingTheme = t
        Theme.active = t.id
        step1_mkdir()
    }

    function step1_mkdir() {
        var t = pendingTheme
        var dir = root.themeBase + "/" + t.id
        var dirs = ["kitty", "hypr", "gtk-3.0", "gtk-4.0", "cava", "btop", "fish", "nvim"]
            .map(function(d) { return "mkdir -p " + shellQ(dir + "/" + d) })
            .join(" && ")
        var metaDefault = "[ -f " + shellQ(dir + "/meta.json") + " ] || printf '%s' " +
            shellQ('{"wallpaperPath":"","wallpaperLocked":false}') + " > " + shellQ(dir + "/meta.json")

        mkdirProc.command = ["sh", "-c", dirs + " && " + metaDefault]
        mkdirProc.running = false
        mkdirProc.running = true
    }

    Process {
        id: mkdirProc
        command: ["sh", "-c", "true"]
        onExited: root.step2_write()
    }

    function step2_write() {
        var t = pendingTheme
        if (!t) { applying = false; return }
        kittyWriter.setText(kittyConfig(t))
        hyprWriter.setText(hyprConfig(t))
        gtk3Writer.setText(gtk3Config(t))
        gtk4Writer.setText(gtk4Config(t))
        cavaWriter.setText(cavaConfig(t))
        btopWriter.setText(btopConfig(t))
        fishWriter.setText(fishConfig(t))
        nvimWriter.setText(nvimConfig(t))
        writeTimer.start()
    }

    Timer {
        id: writeTimer; interval: 200; repeat: false
        onTriggered: root.step3_symlink()
    }

    function step3_symlink() {
        linkProc.command = ["sh", "-c",
            "ln -sfn " + shellQ(root.themeBase + "/" + root.pendingTheme.id) +
            " " + shellQ(root.currentLink)]
        linkProc.running = false
        linkProc.running = true
    }

    Process {
        id: linkProc
        command: ["sh", "-c", "true"]
        onExited: {
            root.refreshMeta(true)   // applique le wallpaper du nouveau thème
            root.step4_copy()
        }
    }

    function step4_copy() {
        var h = root.home
        var c = root.currentLink
        var cmds = [
            "mkdir -p " + shellQ(h + "/.config/gtk-3.0") +
                " && cp " + shellQ(c + "/gtk-3.0/settings.ini") +
                " " + shellQ(h + "/.config/gtk-3.0/settings.ini") + " 2>/dev/null || true",
            "mkdir -p " + shellQ(h + "/.config/gtk-4.0") +
                " && cp " + shellQ(c + "/gtk-4.0/gtk.css") +
                " " + shellQ(h + "/.config/gtk-4.0/gtk.css") + " 2>/dev/null || true",
            "cp " + shellQ(c + "/cava/config") +
                " " + shellQ(h + "/.config/cava/config") + " 2>/dev/null || true",
            "mkdir -p " + shellQ(h + "/.config/btop/themes") +
                " && cp " + shellQ(c + "/btop/theme.theme") +
                " " + shellQ(h + "/.config/btop/themes/qs-current.theme") + " 2>/dev/null || true",
            "mkdir -p " + shellQ(h + "/.config/fish/conf.d") +
                " && cp " + shellQ(c + "/fish/theme.fish") +
                " " + shellQ(h + "/.config/fish/conf.d/qs-theme.fish") + " 2>/dev/null || true",
            "mkdir -p " + shellQ(h + "/.config/nvim/lua/theme") +
                " && cp " + shellQ(c + "/nvim/theme.lua") +
                " " + shellQ(h + "/.config/nvim/lua/theme/current.lua") + " 2>/dev/null || true",
        ]
        copyProc.command = ["sh", "-c", cmds.join(" && ")]
        copyProc.running = false
        copyProc.running = true
    }

    Process {
        id: copyProc
        command: ["sh", "-c", "true"]
        onExited: root.step5_reload()
    }

    function step5_reload() {
        var cmds = [
            "pkill -SIGUSR1 kitty 2>/dev/null || true",
            "hyprctl reload 2>/dev/null || true",
            "pkill -USR2 cava 2>/dev/null || true",
            "gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true",
            "gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita' 2>/dev/null || true",
            "sleep 0.05",
            "gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' 2>/dev/null || true",
            "for sock in $(ls /run/user/$(id -u)/nvim.*.0 2>/dev/null); do " +
                "nvim --server \"$sock\" --remote-send " +
                "':lua require(\"theme.current\") and vim.cmd(\"colorscheme \" .. require(\"theme.current\").colorscheme)<CR>' " +
                "2>/dev/null || true; done",
            "pkill -HUP xsettingsd 2>/dev/null || true",
        ]
        reloadProc.command = ["sh", "-c", cmds.join(" && ")]
        reloadProc.running = false
        reloadProc.running = true
    }

    Process {
        id: reloadProc
        command: ["sh", "-c", "true"]
        onExited: { root.applying = false; root.pendingTheme = null }
    }

    // ── FileViews ──
    FileView { id: kittyWriter; path: root.themeBase + "/current/kitty/theme.conf";      atomicWrites: true; printErrors: false }
    FileView { id: hyprWriter;  path: root.themeBase + "/current/hypr/colors.lua";       atomicWrites: true; printErrors: false }
    FileView { id: gtk3Writer;  path: root.themeBase + "/current/gtk-3.0/settings.ini";  atomicWrites: true; printErrors: false }
    FileView { id: gtk4Writer;  path: root.themeBase + "/current/gtk-4.0/gtk.css";       atomicWrites: true; printErrors: false }
    FileView { id: cavaWriter;  path: root.themeBase + "/current/cava/config";           atomicWrites: true; printErrors: false }
    FileView { id: btopWriter;  path: root.themeBase + "/current/btop/theme.theme";      atomicWrites: true; printErrors: false }
    FileView { id: fishWriter;  path: root.themeBase + "/current/fish/theme.fish";       atomicWrites: true; printErrors: false }
    FileView { id: nvimWriter;  path: root.themeBase + "/current/nvim/theme.lua";        atomicWrites: true; printErrors: false }

    // ── Générateurs ──
    function kittyConfig(t) {
        return "# Theme: " + t.label + "\n" +
            "background            " + t.bg      + "\n" +
            "foreground            " + t.fg      + "\n" +
            "cursor                " + t.accent  + "\n" +
            "cursor_text_color     " + t.bg      + "\n" +
            "selection_background  " + t.accent  + "\n" +
            "selection_foreground  " + t.bg      + "\n" +
            "color0   " + t.color0  + "\n" + "color1   " + t.color1  + "\n" +
            "color2   " + t.color2  + "\n" + "color3   " + t.color3  + "\n" +
            "color4   " + t.color4  + "\n" + "color5   " + t.color5  + "\n" +
            "color6   " + t.color6  + "\n" + "color7   " + t.color7  + "\n" +
            "color8   " + t.color8  + "\n" + "color9   " + t.color9  + "\n" +
            "color10  " + t.color10 + "\n" + "color11  " + t.color11 + "\n" +
            "color12  " + t.color12 + "\n" + "color13  " + t.color13 + "\n" +
            "color14  " + t.color14 + "\n" + "color15  " + t.color15 + "\n"
    }

    function hyprConfig(t) {
        return "-- Theme: " + t.label + "\n" +
            "hl.config({\n" +
            "    general = {\n" +
            "        col = {\n" +
            "            active_border   = \"" + t.hyprActive   + "\",\n" +
            "            inactive_border = \"" + t.hyprInactive + "\",\n" +
            "        },\n" +
            "    },\n" +
            "})\n"
    }

    function gtk3Config(t) {
        return "[Settings]\n" +
            "gtk-application-prefer-dark-theme=1\n" +
            "gtk-theme-name=Adwaita-dark\n" +
            "gtk-font-name=Inter 10\n" +
            "gtk-icon-theme-name=Papirus-Dark\n" +
            "gtk-cursor-theme-name=Breeze\n"
    }

    function gtk4Config(t) {
        return "/* Theme: " + t.label + " */\n" +
            "@define-color accent_color "       + t.accent + ";\n" +
            "@define-color accent_bg_color "    + t.accent + ";\n" +
            "@define-color accent_fg_color "    + t.bg     + ";\n" +
            "@define-color window_bg_color "    + t.bg     + ";\n" +
            "@define-color window_fg_color "    + t.fg     + ";\n" +
            "@define-color headerbar_bg_color " + t.bg     + ";\n" +
            "@define-color headerbar_fg_color " + t.fg     + ";\n"
    }

    function cavaConfig(t) {
        return "[general]\nbars = 10\nframerate = 60\nautosens = 1\n" +
            "channels = mono\nmono_option = average\n" +
            "\n[output]\nmethod = ncurses\nchannels = mono\n" +
            "\n[color]\ngradient = 1\ngradient_count = 6\n" +
            "gradient_color_1 = '" + t.gradientBot  + "'\n" +
            "gradient_color_2 = '" + t.gradientMid1 + "'\n" +
            "gradient_color_3 = '" + t.gradientMid2 + "'\n" +
            "gradient_color_4 = '" + t.gradientMid3 + "'\n" +
            "gradient_color_5 = '" + t.gradientTop1 + "'\n" +
            "gradient_color_6 = '" + t.gradientTop  + "'\n" +
            "\n[smoothing]\nnoise_reduction = 77\n" +
            "\n[input]\nmethod = pipewire\nsource = auto\n"
    }

    function btopConfig(t) {
        return "# Theme: " + t.label + "\n" +
            "theme[main_bg]=\""       + t.bg      + "\"\n" +
            "theme[main_fg]=\""       + t.fg      + "\"\n" +
            "theme[title]=\""         + t.fg      + "\"\n" +
            "theme[hi_fg]=\""         + t.accent  + "\"\n" +
            "theme[selected_bg]=\""   + t.accent  + "\"\n" +
            "theme[selected_fg]=\""   + t.bg      + "\"\n" +
            "theme[inactive_fg]=\""   + t.faint   + "\"\n" +
            "theme[graph_text]=\""    + t.fg      + "\"\n" +
            "theme[meter_bg]=\""      + t.border  + "\"\n" +
            "theme[proc_misc]=\""     + t.dim     + "\"\n" +
            "theme[cpu_box]=\""       + t.border  + "\"\n" +
            "theme[mem_box]=\""       + t.border  + "\"\n" +
            "theme[net_box]=\""       + t.border  + "\"\n" +
            "theme[proc_box]=\""      + t.border  + "\"\n" +
            "theme[div_line]=\""      + t.border  + "\"\n" +
            "theme[temp_start]=\""    + t.color2  + "\"\n" +
            "theme[temp_mid]=\""      + t.color3  + "\"\n" +
            "theme[temp_end]=\""      + t.color1  + "\"\n" +
            "theme[cpu_start]=\""     + t.accent  + "\"\n" +
            "theme[cpu_mid]=\""       + t.color4  + "\"\n" +
            "theme[cpu_end]=\""       + t.color1  + "\"\n" +
            "theme[free_start]=\""    + t.color6  + "\"\n" +
            "theme[free_mid]=\""      + t.color2  + "\"\n" +
            "theme[free_end]=\""      + t.color3  + "\"\n" +
            "theme[used_start]=\""    + t.accent  + "\"\n" +
            "theme[used_mid]=\""      + t.color5  + "\"\n" +
            "theme[used_end]=\""      + t.color1  + "\"\n" +
            "theme[download_start]=\"" + t.color6  + "\"\n" +
            "theme[download_mid]=\""   + t.color14 + "\"\n" +
            "theme[download_end]=\""   + t.color2  + "\"\n" +
            "theme[upload_start]=\""   + t.color5  + "\"\n" +
            "theme[upload_mid]=\""     + t.color13 + "\"\n" +
            "theme[upload_end]=\""     + t.color1  + "\"\n" +
            "theme[process_start]=\""  + t.color2  + "\"\n" +
            "theme[process_mid]=\""    + t.color3  + "\"\n" +
            "theme[process_end]=\""    + t.color1  + "\"\n"
    }

    function fishConfig(t) {
        return "# Theme: " + t.label + " — généré par Quickshell\n\n" +
            "set -gx QS_THEME_NAME \""    + t.label  + "\"\n" +
            "set -gx QS_THEME_BG \""      + t.bg     + "\"\n" +
            "set -gx QS_THEME_FG \""      + t.fg     + "\"\n" +
            "set -gx QS_THEME_ACCENT \""  + t.accent + "\"\n" +
            "set -gx QS_THEME_DIM \""     + t.dim    + "\"\n" +
            "set -gx QS_THEME_FAINT \""   + t.faint  + "\"\n\n" +
            "set -gx fish_color_command "        + t.accent + "\n" +
            "set -gx fish_color_param "          + t.fg     + "\n" +
            "set -gx fish_color_error "          + t.verm   + "\n" +
            "set -gx fish_color_comment "        + t.faint  + "\n" +
            "set -gx fish_color_string "         + t.color2 + "\n" +
            "set -gx fish_color_operator "       + t.color6 + "\n" +
            "set -gx fish_color_keyword "        + t.color5 + "\n" +
            "set -gx fish_color_autosuggestion " + t.faint  + "\n"
    }

    function nvimConfig(t) {
        return "-- Theme: " + t.label + " — généré par Quickshell\n\n" +
            "local M = {}\n" +
            "M.colorscheme = \"" + t.nvimColorscheme + "\"\n" +
            "M.bg = \"" + t.bg + "\"\nM.fg = \"" + t.fg + "\"\nM.accent = \"" + t.accent + "\"\n\n" +
            "function M.apply()\n" +
            "  vim.o.background = 'dark'\n" +
            "  local ok, _ = pcall(vim.cmd, 'colorscheme ' .. M.colorscheme)\n" +
            "  if not ok then vim.cmd('colorscheme habamax') end\n" +
            "end\n\nM.apply()\nreturn M\n"
    }
}