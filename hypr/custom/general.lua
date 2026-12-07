hl.config({
	general = {
		gaps_in = 0,
		gaps_out = 0,
		gaps_workspaces = 50,
		border_size = 1,
		col = {
			active_border = "rgba(C7BFFFFF)",
			inactive_border = "rgba(313136FF)",
		},
		resize_on_border = true,
		extend_border_grab_area = 15,
		no_focus_fallback = true,
		allow_tearing = true,
		snap = {
			enabled = true,
			window_gap = 4,
			monitor_gap = 5,
			respect_gaps = true,
		},
	},

	-- =============================================================================
	-- DECORATION
	-- =============================================================================

	decoration = {
		rounding = 0,
		dim_inactive = false,
	},

	-- =============================================================================
	-- INPUT
	-- =============================================================================

	input = {
		kb_layout = "fr",
		-- kb_options = "caps:escape_shifted_capslock",
		follow_mouse = 2,
		float_switch_override_focus = 0,
	},

	-- =============================================================================
	-- DWINDLE
	-- =============================================================================

	dwindle = {
		force_split = 2,
	},
})

-- =============================================================================
-- ANIMATIONS
-- =============================================================================

hl.config({
	animations = {
		enabled = true,
	},
})

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "fade", enabled = false, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "default", style = "slidefade 10%" })

-- =============================================================================
-- GROUPS
-- =============================================================================

hl.config({
	group = {
		col = {
			border_active = "rgba(C7BFFFFF)",
			border_locked_active = "rgba(0DB7D4F2)",
			border_locked_inactive = "rgba(16151AF2)",
		},
		groupbar = {
			height = 19,
			font_size = 13,
			gradients = true,
			gaps_in = 0,
			gaps_out = 0,
			col = {
				active = "rgba(C7BFFFFF)",
				inactive = "rgba(16151AFF)",
				locked_active = "rgba(C7BFFFF2)",
				locked_inactive = "rgba(16151AF2)",
			},
			text_color = "rgba(000000FF)",
			text_color_inactive = "rgba(E5E1E9FF)",
		},
	},
	binds = {
		movefocus_cycles_groupfirst = true,
	},
})

-- =============================================================================
-- CORRECTIF COULEURS DU DELL 24" U2414H (image pâle et terne)
-- =============================================================================
--
-- Problème : le mode 1920x1080@60 standard est le même que celui des télévisions.
-- Le pilote Intel le reconnaît et envoie alors les couleurs "façon télé" (plage limitée) :
-- le noir devient gris foncé et le blanc gris clair → image délavée.
-- Hyprland ne permet pas de forcer la plage complète (réglage "Broadcast RGB").
--
-- Contournement : même image, mais envoyée avec des timings différents (modeline CVT-RB,
-- ~59,7 Hz au lieu de 60). Le pilote ne reconnaît plus le mode télé → vrai noir, vrai blanc.
--
-- Pourquoi intercepter hl.monitor : monitors.lua est réécrit par nwg-displays à chaque "Apply"
-- (retour au 60 Hz standard). Ce fichier est chargé AVANT monitors.lua : on enveloppe hl.monitor
-- pour remplacer le mode de la règle visant le U2414H par la modeline. Le 60 Hz n'est donc jamais
-- demandé → pas de double modeset (clignotement) à chaque `hyprctl reload`.
-- L'écran est retrouvé par son modèle/numéro de série (son nom DP-x peut changer en daisy chain),
-- et on garde la position choisie dans nwg-displays.
--
-- Au démarrage, les écrans ne sont pas encore connus pendant la lecture de la config, et lors
-- d'une reconnexion Hyprland réapplique la règle d'origine : les hooks "hyprland.start" et
-- "monitor.added" réappliquent alors la modeline (un clignotement, sans gravité).
--
-- Vérifier : `hyprctl monitors` → le 24" doit afficher 59.717 Hz (et non 60.000).
local U2414H_DESC = "DELL U2414H 292K46AP0M0L"
local U2414H_MODELINE = "modeline 138.50 1920 1968 2000 2080 1080 1083 1088 1111 +hsync -vsync"

local function is_u2414h(output)
	for _, m in ipairs(hl.get_monitors()) do
		if m.name == output and m.description:find(U2414H_DESC, 1, true) then
			return true
		end
	end
	return false
end

local original_monitor = hl.monitor
hl.monitor = function(rule, ...)
	if type(rule) == "table" and rule.output and rule.mode and is_u2414h(rule.output) then
		local patched = {}
		for k, v in pairs(rule) do
			patched[k] = v
		end
		patched.mode = U2414H_MODELINE
		rule = patched
	end
	return original_monitor(rule, ...)
end

-- Applique la modeline si le U2414H n'y est pas déjà (59.717 Hz). Sans effet sinon → pas de
-- clignotement inutile.
local function enforce_u2414h_modeline()
	for _, m in ipairs(hl.get_monitors()) do
		if m.description:find(U2414H_DESC, 1, true) and math.abs(m.refresh_rate - 59.717) > 0.01 then
			original_monitor({
				output = m.name,
				mode = U2414H_MODELINE,
				position = m.x .. "x" .. m.y,
				scale = 1.0,
			})
		end
	end
end

-- Différé : appliqué immédiatement, Hyprland réapplique ensuite la règle de monitors.lua (60 Hz)
-- et écrase la modeline. "monitor.added" couvre la reconnexion du 24" en daisy chain (veille du
-- 27", rebranchement...), où la règle d'origine non patchée était réappliquée.
local function enforce_u2414h_modeline_later()
	hl.timer(enforce_u2414h_modeline, { timeout = 1000, type = "oneshot" })
end

hl.on("hyprland.start", enforce_u2414h_modeline_later)
hl.on("monitor.added", enforce_u2414h_modeline_later)
