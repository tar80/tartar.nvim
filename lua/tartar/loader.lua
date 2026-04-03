local M = {}
local lazy_loaders = {}
local pkg_loaded = package.loaded

--- Synchronously retrieves a module.
--- Returns the module if it is already loaded or can be required.
--- Throws an error if the module exists but returns an invalid type.
--- @param name string The name of the module to retrieve.
--- @return table|function|nil mod The loaded module, or nil if not found.
function M.get(name)
  if pkg_loaded[name] then
    return pkg_loaded[name]
  end

  local ok, mod = pcall(require, name)

  if ok then
    local _type = type(mod)

    if _type ~= 'table' and _type ~= 'function' then
      error(("Module '%s' did not return a table or function"):format(name), 2)
    end

    return mod
  end

  return nil
end

--- Checks if a module exists in the Lua search path.
--- @param name string The name of the module to search for.
--- @return boolean exists True if the module is found, false otherwise.
function M.find(name)
  return package.searchpath(name, package.path) ~= nil
end

--[[
  Copyright 2024 folke

  Licensed under the Apache License, Version 2.0 (the "License");
  you may not use this file except in compliance with the License.
  You may obtain a copy of the License at

      http://www.apache.org/licenses/LICENSE-2.0

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an "AS IS" BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.
]]

-- This function is based on folke's _require, with modifications to
-- return values, error messaging, and type validation.
---@source https://github.com/folke/flash.nvim/blob/main/lua/flash/require.lua
---@param name string The name of the module to lazy-load.
---@return table|function proxy A proxy table with a metatable that triggers loading.
function M.lazy_load(name)
  local loaded = pkg_loaded[name]
  local mod_type = type(loaded)

  if mod_type == 'table' or mod_type == 'function' then
    return loaded
  end

  lazy_loaders[name] = true
  local mod = nil

  local function load()
    if not mod then
      mod = require(name)
      pkg_loaded[name] = mod
    end
    return mod
  end

  return setmetatable({}, {
    __index = function(_, key)
      return load()[key]
    end,
    __newindex = function(_, key, value)
      load()[key] = value
    end,

    __call = function(_, ...)
      local _mod = load()

      if type(_mod) ~= 'function' then
        error(('%s is a %s'):format(name, type(_mod)), 2)
      end

      return _mod(...)
    end,
  })
end

--- Returns the current status of all modules registered via lazy_load.
--- Primarily used for debugging and performance profiling.
--- @return table stats A list of tables containing module 'name' and 'status'.
function M._load_stats()
  local stats = {}
  local names = {}
  for name in pairs(lazy_loaders) do
    table.insert(names, name)
  end

  table.sort(names)

  for _, name in ipairs(names) do
    table.insert(stats, {
      name = name,
      status = pkg_loaded[name] and 'loaded' or 'pending',
    })
  end
  return stats
end

return setmetatable(M, {
  __index = function(_, k)
    error('Access denied: ' .. tostring(k), 2)
  end,
  __newindex = function()
    error('Read-only', 0)
  end,
  __call = function()
    error('Call forbidden', 0)
  end,
})
