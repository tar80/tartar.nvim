local tartar = {}
local loader = require('tartar.loader')
local lazy_load = loader.lazy_load

function tartar.print_stats()
  vim.print(loader._load_stats())
end

function tartar.setup()
  local beacon = lazy_load('tartar.beacon')
  local file = lazy_load('tartar.file')
  local highlight = lazy_load('tartar.highlight')
  local lsp = lazy_load('tartar.lsp')
  local render = lazy_load('tartar.render')
  local position = lazy_load('tartar.position')
  local timer = lazy_load('tartar.timer')
  local treesitter = lazy_load('tartar.treesitter')
  local compat = require('tartar.compat')
  local helper = require('tartar.helper')
  local util = require('tartar.util')
  local icon_symbol = require('tartar.icon.symbol')
  local icon_ui = require('tartar.icon.ui')
  package.loaded['fret.beacon'] = beacon
  package.loaded['fret.compat'] = compat
  package.loaded['fret.helper'] = helper
  package.loaded['fret.timer'] = timer
  package.loaded['fret.util'] = util
  package.loaded['ori.file'] = file
  package.loaded['ori.highlight'] = highlight
  package.loaded['ori.util'] = util
  package.loaded['rereope.beacon'] = beacon
  package.loaded['rereope.compat'] = compat
  package.loaded['rereope.helper'] = helper
  package.loaded['rereope.highlight'] = highlight
  package.loaded['rereope.render'] = render
  package.loaded['rereope.util'] = util
  package.loaded['staba.compat'] = compat
  package.loaded['staba.helper'] = helper
  package.loaded['staba.lsp'] = lsp
  package.loaded['staba.util'] = util
  package.loaded['staba.icon.symbol'] = icon_symbol
  package.loaded['staba.icon.ui'] = icon_ui
  package.loaded['matchwith.compat'] = compat
  package.loaded['matchwith.helper'] = helper
  package.loaded['matchwith.position'] = position
  package.loaded['matchwith.render'] = render
  package.loaded['matchwith.timer'] = timer
  package.loaded['matchwith.treesitter'] = treesitter
  package.loaded['matchwith.util'] = util
end

return tartar
