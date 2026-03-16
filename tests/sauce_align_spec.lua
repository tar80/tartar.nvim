local assert = require('luassert')
local sauce = require('tartar.sauce.align')

describe('align', function()
  local ns = vim.api.nvim_create_namespace('align_unit_test')
  local instance

  before_each(function()
    local startline = 0
    local endline = 2
    local base_lines = {
      'a = 1',
      'bcde = 2',
      'f = 3',
    }

    instance = setmetatable({
      ns = ns,
      bufnr = 0,
      hlgroup = 'IncSearch',
      lines = {
        base = base_lines,
        expand = base_lines,
      },
      startline = startline,
      endline = endline + 1,
      ctx = { '', '' },
    }, sauce._align)

    instance.set_extmark = function() end
  end)

  it('should calculate correct alignment for "="', function()
    local res = instance:align('=', false)

    assert.is_not_nil(res)
    assert.are.equal('a    = 1', res[1])
    assert.are.equal('bcde = 2', res[2])
    assert.are.equal('f    = 3', res[3])
  end)

  it('should handle regex with capture groups or magic characters', function()
    instance.lines.base = { 'apple is red', 'banana is yellow' }
    instance.lines.expand = { 'apple is red', 'banana is yellow' }

    local res = instance:align('is', false)

    assert.are.equal('apple  is red', res[1])
    assert.are.equal('banana is yellow', res[2])
  end)

  it('should return nil for non-matching regex', function()
    local res = instance:align('NON_EXISTENT_PATTERN', false)
    assert.is_nil(res)
  end)

  it('should handle "+" as a regex quantifier (should fail to match or return nil)', function()
    local res = instance:align('+', false)
    assert.is_nil(res)
  end)

  it('should handle invalid regex like "[" or "(" without crashing', function()
    local res_bracket = instance:align('[', false)
    local res_paren = instance:align('(', false)

    assert.is_nil(res_bracket)
    assert.is_nil(res_paren)
  end)

  it('should treat "." as any character (matching at the second char)', function()
    instance.lines.base = { 'a=1', 'bc+2', 'def-3' }
    instance.lines.expand = { 'a=1', 'bc+2', 'def-3' }

    local res = instance:align('[=+-]', false)

    assert.is_not_nil(res)
    assert.are.equal('a  =1', res[1])
    assert.are.equal('bc +2', res[2])
    assert.are.equal('def-3', res[3])
  end)

  it('should handle complex regex like "\\d" with correct padding', function()
    instance.lines.base = { 'v1', 'var2' }
    instance.lines.expand = { 'v1', 'var2' }

    local res = instance:align([[\d]], false)

    assert.are.equal('v  1', res[1])
    assert.are.equal('var2', res[2])
  end)

  it('should handle multi-byte characters (Japanese) correctly', function()
    instance.lines.base = { 'あ = 1', 'a = 2' }
    instance.lines.expand = { 'あ = 1', 'a = 2' }

    local res = instance:align('=', false)

    assert.is_not_nil(res)
    assert.are.equal('あ = 1', res[1])
    assert.are.equal('a   = 2', res[2])
  end)

  it('should handle tabs correctly using expand_lines', function()
    instance.lines.base = { '\t=', '        =' }
    instance.lines.expand = { '        =', '        =' }

    local res = instance:align('=', false)

    assert.are.equal('\t=', res[1])
    assert.are.equal('        =', res[2])
  end)
end)
