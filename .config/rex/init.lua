-- Port of ~/.tmux.conf. Validate with `rex config check`, inspect with
-- `rex keymap`, and apply with `rex config reload` (or prefix + r).

local function prefix(key, action, args)
	rex.bind("ctrl+a>" .. key, action, args)
end

-- pass through C-a
prefix("a", "pane.send_key", { key = "ctrl+a" })

-- reload config
prefix("r", "client.config.reload")

-- tabs (tmux windows)
prefix("c", "client.tab.new")
prefix("n", "client.tab.next")
prefix("p", "client.tab.previous")
prefix(",", "client.tab.rename")
prefix("shift+7", "client.tab.close") -- &
for i = 1, 9 do
	prefix(tostring(i), "client.tab.goto", { index = i })
end
-- Rex has no last-window; with two tabs this is the same toggle
prefix("ctrl+a", "client.tab.previous")

-- split panes
prefix("shift+\\", "pane.split", { direction = "right" }) -- |
prefix("-", "pane.split", { direction = "down" })
prefix("shift+e", "pane.balance")
prefix("z", "pane.zoom")
prefix("x", "pane.close")

-- focus and resize panes
local directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(directions) do
	prefix(key, "pane.focus", { direction = direction })
	prefix("shift+" .. key, "pane.resize", { direction = direction, amount = 5 })
	rex.bind("resize/" .. key, "pane.resize", { direction = direction, amount = 5 })
end

-- Stands in for `bind -r`: prefix + R, then h/j/k/l repeatedly, then escape
rex.mode("resize", { exclusive = true })
prefix("shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")

-- copy mode (v and y already work as in vi)
prefix("[", "pane.copy_mode.enter")
prefix("]", "pane.paste")

-- sessions
prefix("s", "session.switch")

-- App settings (font, theme, ...) can't be declared in this file, so this action
-- sets them. Run "Apply My Settings" from the command palette (shift+cmd+p) on
-- a new machine, or after changing a value here and reloading.
local settings = {
	{ "terminal.typography.font", "Fantasque Sans Mono" }, -- must be installed
	{ "terminal.typography.size", 14 },
	{ "themes.dark.palette", "merino-dark" },
	{ "themes.light.palette", "merino-light" },
	{ "terminal.selection.copy_on_select", true },
	{ "terminal.scrolling.smooth", true },
	-- name tabs after the running program
	{ "terminal.titles.prefer_generated", true },
	{ "interface.tabs.color", "never" },
	-- replaces select-layout -E on split and the pane-exited hooks
	{ "interface.splits_focus.autobalance", true },
	{ "interface.active_panes.active_border", true },
	{ "interface.active_panes.active_border_color", "yellow" },
}

rex.action({
	name = "apply_settings",
	title = "Apply My Settings",
	description = "Set the font, theme and other app settings listed in init.lua",
	run = function()
		for _, setting in ipairs(settings) do
			rex.client.queue("client.setting." .. setting[1], { value = setting[2] })
		end
	end,
})
