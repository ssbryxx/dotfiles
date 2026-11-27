-- =============================================================================
-- CONFIGURATION DES LAYOUTS HYPRLAND
-- Wiki : https://wiki.hypr.land/Configuring/Layouts/
-- =============================================================================

hl.config({
    -- -------------------------------------------------------------------------
    -- DWINDLE LAYOUT (BSP / Tree-based)
    -- https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/
    -- -------------------------------------------------------------------------
    dwindle = {
        -- Conserve la direction du split même si les fenêtres bougent
        preserve_split = true,

        -- Découpe intelligente selon le triangle sous le curseur de la souris
        smart_split = false,

        -- Redimensionnement fluide basé sur le coin le plus proche visé par la souris
        smart_resizing = true,

        -- Ratio de séparation initial (1.0 = 50/50 parfait)
        default_split_ratio = 1.0,

        -- Multiplicateur pour favoriser les splits horizontaux/verticaux sur grands écrans
        split_width_multiplier = 1.2,

        -- Préfère la fenêtre active au pointeur de la souris pour découper
        use_active_for_splits = true,

        -- Scale des fenêtres sur le workspace spécial (scratchpad)
        special_scale_factor = 0.9,
    },

    -- -------------------------------------------------------------------------
    -- MASTER LAYOUT (Fenêtre principale + Colonne de stack)
    -- https://wiki.hypr.land/Configuring/Layouts/Master-Layout/
    -- -------------------------------------------------------------------------
    master = {
        -- Placement de la nouvelle fenêtre ("master", "slave", "inherit")
        new_status = "master",

        -- Autorise l'agrandissement de la fenêtre principale
        allow_small_split = false,

        -- Ratio par défaut de la fenêtre principale (0.5 = 50% de l'écran)
        mfact = 0.50,
    },

    -- -------------------------------------------------------------------------
    -- SCROLLING LAYOUT
    -- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
    -- -------------------------------------------------------------------------
    scrolling = {
        -- Passe automatiquement en plein écran si une seule colonne est présente
        fullscreen_on_one_column = true,
    },
})