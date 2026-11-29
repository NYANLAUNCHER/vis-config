---@diagnostic disable:unused-local
require('vis')
--@param alias string The alias to write after :
--@param command string The existing command
local alias_command=function(alias, command)
  vis:info("alias "..alias.."="..command)
  vis:command_register(alias, function(argv, force, win, selection, range)
  	vis:command(alias)
  end, "Alias for :"..command)
end

-- Global
vis.events.subscribe(vis.events.INIT, function()
  vis:command("set theme nord")
  -- Custom commands
  alias_command("W", "w")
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

-- Extended Pairs Functionality
load_plugin('plugins/pairs', function(_pairs) end)
load_plugin('plugins/autoclose', function(_autoclose) end)

-- Colorize Hex colors like #D08770
load_plugin('plugins/colorizer', function(_colorizer) end)

-- File Tree
load_plugin('plugins/treeview', function(treeview)
  treeview.setup()
end)

-- LSP
load_plugin('plugins/lsp/lspc', function(lspc)
  lspc.setup()
end)
