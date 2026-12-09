local function cwd_of(block_id)
  local r = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id })
  if not r then
    return nil
  end

  if r.foreground and r.foreground.cwd then
    return r.foreground.cwd
  end

  for _, p in ipairs(r.ancestors or {}) do
    if p.cwd then
      return p.cwd
    end
  end
end

rex.action{
  name  = "popup",
  title = "Open Command in Popup",
  args  = { command = "string" },
  run   = function(ctx, args)
    local _, err = rex.session.new_layer{
      bounds = { 0.02, 0.02, 0.96, 0.96 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = { command = { args.command }, cwd = cwd_of(ctx.block_id) },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

local function prefix(key, action, args)
  rex.bind("ctrl+b>" .. key, action, args)
end

prefix("ctrl+b", "pane.send_key", { key = "ctrl+b" })

prefix("shift+/", "client.key_hints.show")
prefix("s", "client.settings")
prefix("shift+r", "client.config.reload")
prefix("g", "pane.go_to")
prefix("b", "client.sidebar.toggle")

prefix("shift+n", "session.new")
prefix("w", "session.switch")
prefix("shift+w", "session.rename")
prefix("shift+d", "session.close")

prefix("c", "client.tab.new")
prefix("shift+t", "client.tab.rename")
prefix("p", "client.tab.previous")
prefix("n", "client.tab.next")
prefix("shift+x", "client.tab.close")
for i = 1, 9 do
  prefix(tostring(i), "client.tab.goto", { index = i })
end

prefix("v", "pane.split", { direction = "right" })
prefix("-", "pane.split", { direction = "down" })
prefix("x", "pane.close")
prefix("z", "pane.zoom")
prefix("shift+p", "pane.rename")
prefix("[", "pane.copy_mode.enter")
prefix("m", "pane.move_to_new_tab")
prefix("tab", "pane.focus_next")
prefix("shift+tab", "pane.focus_previous")

local directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(directions) do
  prefix(key, "pane.focus", { direction = direction })
  prefix("shift+" .. key, "pane.move", { direction = direction })
end

rex.mode("resize", { exclusive = true })
prefix("r", "client.mode.enter", { name = "resize" })
rex.bind("resize/enter", "client.mode.exit")
for key, direction in pairs(directions) do
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  rex.bind("resize/" .. direction, "pane.resize", { direction = direction })
end

prefix("ctrl+g", "popup", { command = "lazygit" })
prefix("ctrl+d", "popup", { command = "lazydocker" })
prefix("ctrl+y", "popup", { command = "yazi" })
