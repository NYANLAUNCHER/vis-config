require('vis')

-- Global
vis.events.subscribe(vis.events.INIT, function()
  vis:command("set theme nord")
  -- Keybinds
  vis:command("map! normal <C-l> vis-nop")
  vis:command("map! normal J     vis-nop")
  vis:command("map! normal <C-h> <C-w>h")
  vis:command("map! normal <C-l> <C-w>l")
  vis:command("map! normal J <C-e>")
  vis:command("map! normal K <C-y>")
end)

-- Per-window
vis.events.subscribe(vis.events.WIN_OPEN, function(win)
  vis:command("set tabwidth 4") -- configure per filetype in filetype/<filetype>.lua
  vis:command("set autoindent on")
  vis:command("set colorcolumn 120")
  vis:command("set numbers on")
  vis:command("set relativenumbers on")
  vis:command("set numberwidth 3")
  vis:command("set shell /usr/bin/env bash")
end)

-- Plugins
--- Safely load plugins, hopefully.
--- Fails either when module can't be found or if it doesnt return a table.
---@param path string Module path passed to require.
---@param fn_success fun(value: table) Passes the first return value if it is a table.
---@param fn_fail? function Optionally run function on failure.
local load_plugin = function(path, fn_success, fn_fail)
  local success, value = pcall(require, path)
  if success then
    if type(value) == "table" then
      fn_success(value)
    else
      vis:info("WARN: Plugin module '"..path.."' does not return a table.")
      if type(fn_fail)=="function" then fn_fail() end
    end
  else
    vis:info("WARN: Could not find plugin module '"..path.."'.")
    if type(fn_fail)=="function" then fn_fail() end
  end
end

-- File Tree
load_plugin('plugins/treeview', function(treeview)
  treeview.setup()
end)

-- Plain Text Navigation/Manipulation
load_plugin('plugins/pairs', function(pairs)
  vis:info("pairs", paris)
end)

-- LSP
load_plugin('plugins/lsp/lspc', function(lspc)
  lspc.setup()
end)
