require('vis')

-- Global
vis.events.subscribe(vis.events.INIT, function()
  vis:command("set theme nord")
  vis:command("unmap! normal <C-l>")
  vis:command("unmap! normal <S-j>")
  vis:command("map! normal <S-k> <PageUp>")
  vis:command("map! normal <S-j> <PageDown>")
end)

-- Per-window
vis.events.subscribe(vis.events.WIN_OPEN, function(win)
  vis:command("set tabwidth 4") -- configure per filetype in filetype/<filetype>.lua
  vis:command("set numbers true")
  vis:command("set autoindent true")
  vis:command("set relativenumbers true")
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
