-- Moniteur principal auto
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

--hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
--hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = "auto" })
-- Détection automatique des moniteurs branchés
-- Hyprland gère déjà le hotplug nativement en Lua
-- Mais on peut configurer des règles par nom si besoin :

-- Exemple : si tu branches un moniteur externe HDMI
-- hl.monitor({
--     output   = "HDMI-A-1",
--     mode     = "1920x1080@60",
--     position = "1920x0",  -- à droite du principal
--     scale    = "1",
-- })

-- Règles pour les workspaces par moniteur
-- hl.workspace_rule({
--     name  = "ws-main",
--     match = { workspace = "1-5", monitor = "eDP-1" },
-- })