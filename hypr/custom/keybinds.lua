-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

-- Note : SUPER+E est géré via custom/variables.lua (surcharge de fileManager)

-- ##! Custom
hl.bind("SUPER + F1", hl.dsp.global("quickshell:cheatsheetToggle"), { description = "Toggle cheatsheet" })
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.close(), { description = "Window: Close" })
hl.bind("ALT + SHIFT + E", hl.dsp.global("quickshell:overviewEmojiToggle"), { description = "Emoji >> clipboard" })
-- Remplace le bind par défaut (hyprland/keybinds.lua) qui fait un simple float toggle
hl.unbind("SUPER + ALT + Space")
hl.bind("SUPER + ALT + Space", function()
	local win = hl.get_active_window()
	if not win then
		return
	end
	local was_floating = win.floating

	hl.dispatch(hl.dsp.window.float({ action = "toggle" }))

	if not was_floating then
		hl.dispatch(hl.dsp.window.resize({ x = 1300, y = 800, relative = false }))
		hl.dispatch(hl.dsp.window.center())
	end
end, { description = "Window: Float (1300x800 centré)/Tile" })

for i = 1, 10 do
	local numberkey = { 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 }
	hl.bind("SUPER + SHIFT + code:" .. numberkey[i], function()
		hl.dispatch(hl.dsp.window.move({ workspace = workspace_in_group(i), follow = true }))
	end)
end

-- ##! Group
hl.bind("SUPER + SHIFT + G", hl.dsp.group.toggle(), { description = "Toggle group" })
hl.bind("SUPER + SHIFT + I", hl.dsp.group.lock({ action = "toggle" }), { description = "Lock active group" })

hl.unbind("SUPER + Left")
hl.unbind("SUPER + Right")
hl.bind("SUPER + Left", hl.dsp.focus({ direction = "l" }), { description = "Focus left (group tabs first)" })
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "r" }), { description = "Focus right (group tabs first)" })

-- La config de base lie déjà SUPER+SHIFT+←/→ à window.move : sans unbind, les deux
-- binds se déclenchent et le move directionnel sort l'onglet du groupe.
-- Dans un groupe (≥ 2 onglets) : réordonne l'onglet, sauf s'il est déjà au bord du
-- groupe dans cette direction ; sinon : déplace la fenêtre (sort du groupe / change d'écran).
local function at_group_edge(win, forward)
	local members = win.group.members
	if type(members) ~= "table" or #members == 0 then
		return false
	end
	local edge = forward and members[#members] or members[1]
	return edge ~= nil and edge.address == win.address
end

local function move_tab_or_window(forward, direction)
	return function()
		local win = hl.get_active_window()
		if win and win.group and win.group.size > 1 and not at_group_edge(win, forward) then
			hl.dispatch(hl.dsp.group.move_window({ forward = forward }))
		else
			hl.dispatch(hl.dsp.window.move({ direction = direction }))
		end
	end
end
hl.unbind("SUPER + SHIFT + Left")
hl.unbind("SUPER + SHIFT + Right")
hl.bind("SUPER + SHIFT + Left", move_tab_or_window(false, "l"), { description = "Move tab left in group / window left" })
hl.bind("SUPER + SHIFT + Right", move_tab_or_window(true, "r"), { description = "Move tab right in group / window right" })

hl.bind("SUPER + ALT + Left", hl.dsp.window.move({ into_group = "l" }))
hl.bind("SUPER + ALT + Right", hl.dsp.window.move({ into_group = "r" }))
hl.bind("SUPER + ALT + Up", hl.dsp.window.move({ into_group = "u" }))
hl.bind("SUPER + ALT + Down", hl.dsp.window.move({ into_group = "d" }))
