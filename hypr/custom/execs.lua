-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

local function remap_workspaces()
	hl.exec_cmd("~/.config/hypr/custom/scripts/remap_workspaces.sh")
end

hl.on("hyprland.start", function()
	hl.exec_cmd("firefox")
	hl.exec_cmd("teams-for-linux")
	hl.exec_cmd("sleep 3 && slack")
	hl.exec_cmd("sleep 3 && ELECTRON_OZONE_PLATFORM_HINT=x11 1password --silent")
	hl.exec_cmd("sleep 3 && QT_QPA_PLATFORM=xcb ~/Applications/kDrive.AppImage")
end)

hl.on("config.reloaded", function()
	remap_workspaces()
end)

-- Correctif couleurs du Dell 24" U2414H (image pâle et terne)
--
-- Problème : le mode 1920x1080@60 standard est le même que celui des télévisions.
-- Le pilote Intel le reconnaît et envoie alors les couleurs "façon télé" (plage limitée) :
-- le noir devient gris foncé et le blanc gris clair → image délavée.
-- Hyprland ne permet pas de forcer la plage complète (réglage "Broadcast RGB").
--
-- Contournement : même image, mais envoyée avec des timings différents (modeline CVT-RB,
-- ~59,7 Hz au lieu de 60). Le pilote ne reconnaît plus le mode télé → vrai noir, vrai blanc.
--
-- Pourquoi ici : monitors.lua est réécrit par nwg-displays à chaque "Apply" (retour au 60 Hz
-- standard). Ce hook s'exécute après le chargement de toute la config, donc il a le dernier mot.
-- L'écran est retrouvé par son modèle/numéro de série (son nom DP-x peut changer en daisy chain),
-- et on garde la position choisie dans nwg-displays.
--
-- Vérifier : `hyprctl monitors` → le 24" doit afficher 59.717 Hz (et non 60.000).
local function fix_u2414h()
	for _, m in ipairs(hl.get_monitors()) do
		if m.description:find("DELL U2414H 292K46AP0M0L", 1, true) then
			hl.monitor({
				output = m.name,
				mode = "modeline 138.50 1920 1968 2000 2080 1080 1083 1088 1111 +hsync -vsync",
				position = m.x .. "x" .. m.y,
				scale = 1.0,
			})
		end
	end
end
hl.on("hyprland.start", fix_u2414h)
hl.on("config.reloaded", fix_u2414h)
