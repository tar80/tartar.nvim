---@diagnostic disable: need-check-nil
local assert = require('luassert')
local loader = require('tartar.loader')

describe('loader', function()
  describe('get()', function()
    it('should load a valid standard module (e.g., string)', function()
      local s = loader.get('string')
      assert.is_table(s)
      assert.is_function(s.upper)
    end)

    it('should return nil for non-existent modules', function()
      local mod = loader.get('non_existent_module_xyz')
      assert.is_nil(mod)
    end)
  end)

  describe('find()', function()
    it('should return true for existing modules', function()
      local root = vim.fn.fnamemodify(vim.fn.getcwd(), ':p') .. 'lua/?.lua'
      if not string.find(package.path, root, 1, true) then
        package.path = package.path .. ';' .. root
      end
      assert.is_true(loader.find('tartar.loader'))
    end)

    it('should return false for non-existent modules', function()
      assert.is_false(loader.find('non_existent_module_xyz'))
    end)
  end)

  describe('lazy_load()', function()
    local test_mod_name = 'plenary.path'

    it('should return a proxy table initially', function()
      package.loaded[test_mod_name] = nil

      local proxy = loader.lazy_load(test_mod_name)
      assert.is_table(proxy)
      assert.is_nil(package.loaded[test_mod_name])
    end)

    it('should trigger load when accessing a property', function()
      local proxy = loader.lazy_load(test_mod_name)
      local _ = proxy.new

      assert.is_not_nil(package.loaded[test_mod_name])
      assert.is_table(proxy)
    end)

    it('should handle callable modules (function type)', function()
      local mock_name = 'mock_func_mod'
      package.preload[mock_name] = function()
        return function(val)
          return val * 2
        end
      end

      local proxy = loader.lazy_load(mock_name)
      assert.is_nil(package.loaded[mock_name])

      local result = proxy(10)
      assert.are.equal(20, result)
      assert.is_not_nil(package.loaded[mock_name])

      package.preload[mock_name] = nil
      package.loaded[mock_name] = nil
    end)
  end)

  describe('_load_stats()', function()
    it('should track registered lazy modules', function()
      loader.lazy_load('test')
      local stats = loader._load_stats()

      local found = false
      for _, item in ipairs(stats) do
        if item.name == 'test' then
          found = true
          assert.is_string(item.status)
        end
      end
      assert.is_true(found)
    end)
  end)

  describe('security (guard metatable)', function()
    it('should deny access to undefined properties', function()
      local mod_name = 'unknown_field'
      local ok, err = pcall(function()
        return loader[mod_name]
      end)
      assert.is_false(ok)
      assert.match('Access denied: ' .. mod_name, err)
    end)

    it('should prevent modification (read-only)', function()
      local ok, err = pcall(function()
        loader.new_field = 'test'
      end)
      assert.is_false(ok)
      assert.are.equal('Read-only', err)
    end)

    it('should prevent calling the module itself', function()
      local ok, err = pcall(function()
        loader()
      end)
      assert.is_false(ok)
      assert.are.equal('Call forbidden', err)
    end)
  end)
end)
