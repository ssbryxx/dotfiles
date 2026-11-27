pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property string active: Flags.activeTheme
    onActiveChanged: Flags.activeTheme = active

    readonly property var themes: ({
        gruvbox: {
            label: "Gruvbox", bg: "#282828", fg: "#ebdbb2", accent: "#fe8019",
            dim: "#a89984", faint: "#7c6f64", border: "#3c3836",
            cardTop: "#282828", cardBot: "#1d2021", tileBg: "#1d2021",
            onGlow: "#fe8019", verm: "#cc241d", vermLit: "#fb4934", vermDeep: "#9d0006",
            flameGlow: "#fe8019", flameCore: "#ffd9c2", flameInk: "#fe8019", flameEmber: "#d65d0e",
            iconDim: "#bdae93", subtle: "#d5c4a1", bright: "#fbf1c7",
            hyprActive: "rgba(fe8019ee)", hyprInactive: "rgba(3c3836aa)",
            // Palette 16 couleurs
            color0: "#282828", color1: "#cc241d", color2: "#98971a", color3: "#d79921",
            color4: "#458588", color5: "#b16286", color6: "#689d6a", color7: "#a89984",
            color8: "#928374", color9: "#fb4934", color10: "#b8bb26", color11: "#fabd2f",
            color12: "#83a598", color13: "#d3869b", color14: "#8ec07c", color15: "#ebdbb2",
            // Gradient cava bas → haut
            gradientBot:  "#3c3836", gradientMid1: "#504945", gradientMid2: "#665c54",
            gradientMid3: "#d65d0e", gradientTop1: "#fe8019", gradientTop:  "#ffd9c2",
            nvimColorscheme: "gruvbox"
        },
        catppuccin: {
            label: "Catppuccin", bg: "#1e1e2e", fg: "#cdd6f4", accent: "#cba6f7",
            dim: "#a6adc8", faint: "#6c7086", border: "#313244",
            cardTop: "#1e1e2e", cardBot: "#181825", tileBg: "#181825",
            onGlow: "#cba6f7", verm: "#f38ba8", vermLit: "#f38ba8", vermDeep: "#e64553",
            flameGlow: "#cba6f7", flameCore: "#f5c2e7", flameInk: "#cba6f7", flameEmber: "#89b4fa",
            iconDim: "#cdd6f4", subtle: "#bac2de", bright: "#ffffff",
            hyprActive: "rgba(cba6f7ee)", hyprInactive: "rgba(313244aa)",
            color0: "#45475a", color1: "#f38ba8", color2: "#a6e3a1", color3: "#f9e2af",
            color4: "#89b4fa", color5: "#f5c2e7", color6: "#94e2d5", color7: "#bac2de",
            color8: "#585b70", color9: "#f38ba8", color10: "#a6e3a1", color11: "#f9e2af",
            color12: "#89b4fa", color13: "#f5c2e7", color14: "#94e2d5", color15: "#a6adc8",
            gradientBot:  "#181825", gradientMid1: "#313244", gradientMid2: "#6c7086",
            gradientMid3: "#89b4fa", gradientTop1: "#cba6f7", gradientTop:  "#f5c2e7",
            nvimColorscheme: "catppuccin-mocha"
        },
        nord: {
            label: "Nord", bg: "#2e3440", fg: "#eceff4", accent: "#88c0d0",
            dim: "#d8dee9", faint: "#4c566a", border: "#3b4252",
            cardTop: "#2e3440", cardBot: "#242933", tileBg: "#242933",
            onGlow: "#88c0d0", verm: "#bf616a", vermLit: "#bf616a", vermDeep: "#8b2f34",
            flameGlow: "#88c0d0", flameCore: "#b48ead", flameInk: "#88c0d0", flameEmber: "#5e81ac",
            iconDim: "#d8dee9", subtle: "#e5e9f0", bright: "#eceff4",
            hyprActive: "rgba(88c0d0ee)", hyprInactive: "rgba(3b4252aa)",
            color0: "#3b4252", color1: "#bf616a", color2: "#a3be8c", color3: "#ebcb8b",
            color4: "#81a1c1", color5: "#b48ead", color6: "#88c0d0", color7: "#e5e9f0",
            color8: "#4c566a", color9: "#bf616a", color10: "#a3be8c", color11: "#ebcb8b",
            color12: "#81a1c1", color13: "#b48ead", color14: "#8fbcbb", color15: "#eceff4",
            gradientBot:  "#2e3440", gradientMid1: "#3b4252", gradientMid2: "#434c5e",
            gradientMid3: "#5e81ac", gradientTop1: "#81a1c1", gradientTop:  "#88c0d0",
            nvimColorscheme: "nord"
        },
        tokyonight: {
            label: "Tokyo Night", bg: "#1a1b26", fg: "#c0caf5", accent: "#7aa2f7",
            dim: "#787c99", faint: "#565f89", border: "#292e42",
            cardTop: "#1a1b26", cardBot: "#16161e", tileBg: "#16161e",
            onGlow: "#7aa2f7", verm: "#f7768e", vermLit: "#f7768e", vermDeep: "#c53b53",
            flameGlow: "#7aa2f7", flameCore: "#bb9af7", flameInk: "#7aa2f7", flameEmber: "#2ac3de",
            iconDim: "#a9b1d6", subtle: "#a9b1d6", bright: "#ffffff",
            hyprActive: "rgba(7aa2f7ee)", hyprInactive: "rgba(292e42aa)",
            color0: "#15161e", color1: "#f7768e", color2: "#9ece6a", color3: "#e0af68",
            color4: "#7aa2f7", color5: "#bb9af7", color6: "#7dcfff", color7: "#a9b1d6",
            color8: "#414868", color9: "#f7768e", color10: "#9ece6a", color11: "#e0af68",
            color12: "#7aa2f7", color13: "#bb9af7", color14: "#7dcfff", color15: "#c0caf5",
            gradientBot:  "#16161e", gradientMid1: "#1a1b26", gradientMid2: "#292e42",
            gradientMid3: "#3d59a1", gradientTop1: "#7aa2f7", gradientTop:  "#c0caf5",
            nvimColorscheme: "tokyonight-night"
        },
        rosepine: {
            label: "Rosé Pine", bg: "#191724", fg: "#e0def4", accent: "#c4a7e7",
            dim: "#6e6a86", faint: "#524f67", border: "#26233a",
            cardTop: "#191724", cardBot: "#120f19", tileBg: "#120f19",
            onGlow: "#c4a7e7", verm: "#eb6f92", vermLit: "#eb6f92", vermDeep: "#b4637a",
            flameGlow: "#c4a7e7", flameCore: "#ebbcba", flameInk: "#c4a7e7", flameEmber: "#9ccfd8",
            iconDim: "#908caa", subtle: "#908caa", bright: "#ffffff",
            hyprActive: "rgba(c4a7e7ee)", hyprInactive: "rgba(26233aaa)",
            color0: "#191724", color1: "#eb6f92", color2: "#31748f", color3: "#f6c177",
            color4: "#9ccfd8", color5: "#c4a7e7", color6: "#ebbcba", color7: "#e0def4",
            color8: "#26233a", color9: "#eb6f92", color10: "#31748f", color11: "#f6c177",
            color12: "#9ccfd8", color13: "#c4a7e7", color14: "#ebbcba", color15: "#e0def4",
            gradientBot:  "#191724", gradientMid1: "#1f1d2e", gradientMid2: "#26233a",
            gradientMid3: "#6e6a86", gradientTop1: "#c4a7e7", gradientTop:  "#ebbcba",
            nvimColorscheme: "rose-pine"
        },
        onedark: {
            label: "One Dark", bg: "#282c34", fg: "#abb2bf", accent: "#61afef",
            dim: "#5c6370", faint: "#4b5263", border: "#3e4451",
            cardTop: "#282c34", cardBot: "#21252b", tileBg: "#21252b",
            onGlow: "#61afef", verm: "#e06c75", vermLit: "#e06c75", vermDeep: "#be5046",
            flameGlow: "#61afef", flameCore: "#c678dd", flameInk: "#61afef", flameEmber: "#56b6c2",
            iconDim: "#abb2bf", subtle: "#9199a3", bright: "#ffffff",
            hyprActive: "rgba(61afefee)", hyprInactive: "rgba(3e4451aa)",
            color0: "#282c34", color1: "#e06c75", color2: "#98c379", color3: "#e5c07b",
            color4: "#61afef", color5: "#c678dd", color6: "#56b6c2", color7: "#abb2bf",
            color8: "#5c6370", color9: "#e06c75", color10: "#98c379", color11: "#e5c07b",
            color12: "#61afef", color13: "#c678dd", color14: "#56b6c2", color15: "#ffffff",
            gradientBot:  "#21252b", gradientMid1: "#282c34", gradientMid2: "#3e4451",
            gradientMid3: "#56b6c2", gradientTop1: "#61afef", gradientTop:  "#c678dd",
            nvimColorscheme: "onedark"
        },
        solarized: {
            label: "Solarized", bg: "#002b36", fg: "#839496", accent: "#268bd2",
            dim: "#586e75", faint: "#073642", border: "#073642",
            cardTop: "#002b36", cardBot: "#00212b", tileBg: "#00212b",
            onGlow: "#268bd2", verm: "#dc322f", vermLit: "#dc322f", vermDeep: "#a31515",
            flameGlow: "#268bd2", flameCore: "#2aa198", flameInk: "#268bd2", flameEmber: "#859900",
            iconDim: "#839496", subtle: "#657b83", bright: "#fdf6e3",
            hyprActive: "rgba(268bd2ee)", hyprInactive: "rgba(073642aa)",
            color0: "#073642", color1: "#dc322f", color2: "#859900", color3: "#b58900",
            color4: "#268bd2", color5: "#d33682", color6: "#2aa198", color7: "#eee8d5",
            color8: "#002b36", color9: "#cb4b16", color10: "#586e75", color11: "#657b83",
            color12: "#839496", color13: "#6c71c4", color14: "#93a1a1", color15: "#fdf6e3",
            gradientBot:  "#002b36", gradientMid1: "#073642", gradientMid2: "#586e75",
            gradientMid3: "#2aa198", gradientTop1: "#268bd2", gradientTop:  "#6c71c4",
            nvimColorscheme: "solarized"
        },
        kanagawa: {
            label: "Kanagawa", bg: "#1f1f28", fg: "#dcd7ba", accent: "#7e9cd8",
            dim: "#957fb8", faint: "#54546d", border: "#2a2a37",
            cardTop: "#1f1f28", cardBot: "#16161d", tileBg: "#16161d",
            onGlow: "#7e9cd8", verm: "#c34043", vermLit: "#e46876", vermDeep: "#a31515",
            flameGlow: "#7e9cd8", flameCore: "#957fb8", flameInk: "#7e9cd8", flameEmber: "#6a9589",
            iconDim: "#c8c093", subtle: "#c8c093", bright: "#ffffff",
            hyprActive: "rgba(7e9cd8ee)", hyprInactive: "rgba(2a2a37aa)",
            color0: "#16161d", color1: "#c34043", color2: "#76946a", color3: "#c0a36e",
            color4: "#7e9cd8", color5: "#957fb8", color6: "#6a9589", color7: "#c8c093",
            color8: "#727169", color9: "#e82424", color10: "#98bb6c", color11: "#e6c384",
            color12: "#7fb4ca", color13: "#938aa9", color14: "#7aa89f", color15: "#dcd7ba",
            gradientBot:  "#16161d", gradientMid1: "#1f1f28", gradientMid2: "#2a2a37",
            gradientMid3: "#6a9589", gradientTop1: "#7e9cd8", gradientTop:  "#957fb8",
            nvimColorscheme: "kanagawa-wave"
        },
        everforest: {
            label: "Everforest", bg: "#2d353b", fg: "#d3c6aa", accent: "#a7c080",
            dim: "#9da996", faint: "#5c6a72", border: "#343f44",
            cardTop: "#2d353b", cardBot: "#232a2e", tileBg: "#232a2e",
            onGlow: "#a7c080", verm: "#e67e80", vermLit: "#e67e80", vermDeep: "#b85a5a",
            flameGlow: "#a7c080", flameCore: "#dbbc7f", flameInk: "#a7c080", flameEmber: "#83c092",
            iconDim: "#d3c6aa", subtle: "#b9b0a0", bright: "#ffffff",
            hyprActive: "rgba(a7c080ee)", hyprInactive: "rgba(343f44aa)",
            color0: "#2d353b", color1: "#e67e80", color2: "#a7c080", color3: "#dbbc7f",
            color4: "#7fbbb3", color5: "#d699b6", color6: "#83c092", color7: "#d3c6aa",
            color8: "#475258", color9: "#e67e80", color10: "#a7c080", color11: "#dbbc7f",
            color12: "#7fbbb3", color13: "#d699b6", color14: "#83c092", color15: "#d3c6aa",
            gradientBot:  "#232a2e", gradientMid1: "#2d353b", gradientMid2: "#475258",
            gradientMid3: "#83c092", gradientTop1: "#a7c080", gradientTop:  "#dbbc7f",
            nvimColorscheme: "everforest"
        }
    })

    readonly property var t: themes[active] || themes["gruvbox"]

    // Propriétés exportées
    readonly property color cream:       t.fg
    readonly property color subtle:      t.subtle
    readonly property color dim:         t.dim
    readonly property color faint:       t.faint
    readonly property color iconDim:     t.iconDim
    readonly property color bright:      t.bright
    readonly property color cardTop:     t.cardTop
    readonly property color cardBot:     t.cardBot
    readonly property color border:      t.border
    readonly property color tileBg:      t.tileBg
    readonly property color onGlow:      t.onGlow
    readonly property color verm:        t.verm
    readonly property color vermLit:     t.vermLit
    readonly property color vermDeep:    t.vermDeep
    readonly property color flameGlow:   t.flameGlow
    readonly property color flameCore:   t.flameCore
    readonly property string flameInk:   t.flameInk
    readonly property string flameEmber: t.flameEmber
    readonly property color hair:        Qt.alpha(Qt.color(t.fg), 0.13)
    readonly property color hairSoft:    Qt.alpha(Qt.color(t.fg), 0.08)
    readonly property color sheen:       Qt.alpha(Qt.color(t.fg), 0.07)
    readonly property color frameBg:     Qt.alpha(Qt.color(t.fg), 0.055)
    readonly property color frameBorder: Qt.alpha(Qt.color(t.fg), 0.10)
    readonly property color threadBg:    Qt.alpha(Qt.color(t.fg), 0.13)
    readonly property color todayWarm:   t.onGlow
    readonly property real shadowOpacity: 0.5
    readonly property real fontScale: 1.15
    readonly property string font: (Flags.uiFont && Flags.uiFont.length > 0) ? Flags.uiFont : "Rubik"

    function joinArtists(artists, single) {
        if (artists && typeof artists.join === "function" && artists.length > 0)
            return artists.join(", ")
        if (artists && String(artists).length > 0)
            return String(artists)
        return single ? String(single) : ""
    }
}