local M = {}

---@alias BgMode "light"|"dark"

---@alias RGB {[1]:Red,[2]:Green,[3]:Blue}
---@alias Red integer 0-255
---@alias Green integer 0-255
---@alias Blue integer 0-255

---@param hex  string
---@return RGB
function M.to_rgb(hex)
  hex = string.lower(hex)
  return { tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16) }
end

---Adjusts the brightness of an HSL color.
---@param hsl_color table HSL color table (e.g., {H, S, L})
---@param adjustment number Brightness adjustment value
---@return table The adjusted HSL color table
function M.adjust_luminance(hsl_color, adjustment)
  local current_luminance = hsl_color[3]
  local adjusted_luminance = math.max(0, math.min(100, current_luminance + adjustment))

  local new_hsl_color = {}
  for i, v in ipairs(hsl_color) do
    new_hsl_color[i] = v
  end
  new_hsl_color[3] = adjusted_luminance

  return new_hsl_color
end

---Adjusts the contrast of a given hex color.
---@param hex string The hex color to adjust (e.g., "#RRGGBB")
---@param scale number The scale or rgb values
---@param contrast number The contrast adjustment factor
---@return string: The adjusted hex color.
function M.adjust_contrast(hex, scale, contrast)
  local rgb = M.to_rgb(hex)
  scale = scale or 0.9
  contrast = contrast or 1.5

  local contrast_channel = function(i)
    local ret = rgb[i] / 255 - scale
    ret = ret * contrast
    ret = (ret + scale) * 255
    return math.max(0, math.min(255, ret))
  end

  return string.format('#%02x%02x%02x', contrast_channel(1), contrast_channel(2), contrast_channel(3))
end

---@param mode string 'light' or 'dark'
---@return function fun(target:RGB,base:RGB):R,G,B
function M.combine(mode)
  local function _combine_light(target, base, intensity)
    intensity = intensity or 1
    return math.max(0, math.floor(target[1] - (255 - base[1]) * intensity)),
      math.max(0, math.floor(target[2] - (255 - base[2]) * intensity)),
      math.max(0, math.floor(target[3] - (255 - base[3]) * intensity))
  end

  local function _combine_dark(target, base, intensity)
    intensity = intensity or 1
    local sr = 255 - ((255 - target[1]) * (255 - base[1]) / 255)
    local sg = 255 - ((255 - target[2]) * (255 - base[2]) / 255)
    local sb = 255 - ((255 - target[3]) * (255 - base[3]) / 255)

    return math.floor(target[1] + (sr - target[1]) * intensity),
      math.floor(target[2] + (sg - target[2]) * intensity),
      math.floor(target[3] + (sb - target[3]) * intensity)
  end

  return mode == 'light' and _combine_light or _combine_dark
end

---@param rgb RGB
---@return BgMode
function M.estimate_bg_mode(rgb)
  ---@see https://github.com/catppuccin/nvim/blob/fa42eb5e26819ef58884257d5ae95dd0552b9a66/lua/catppuccin/utils/colors.lua#L75
  local luminance = (0.299 * rgb[1] + 0.587 * rgb[2] + 0.114 * rgb[3]) / 255
  return luminance > 0.5 and 'light' or 'dark'
end

---@param int integer
---@return string hex
local function num_to_hex(int)
  local hex = string.format('%X', int)
  local len = #hex
  if len <= 6 then
    hex = string.rep('0', 6 - len) .. hex
  end
  return '#' .. hex
end

---@param value string|number
---@return boolean ok, string hex
local function value_to_hex(value)
  local value_type = type(value)
  if value_type == 'number' then
    value = num_to_hex(value)
  end
  if value:len() ~= 7 or not value:lower():match('^#[1234567890abcdef]*$') then
    return false, ''
  end

  return true, value
end

---Simple RGB color fader
---@param rgb string|integer
---@param attenuation number
---@return boolean ok, string RGB
function M.fade_color(rgb, attenuation)
  if attenuation < 0 or attenuation > 100 then
    return false, 'Invalid attenuation value'
  end

  local ok, hex = value_to_hex(rgb)
  if not ok then
    return false, 'rgb must be color-code.'
  end

  local r = tonumber(hex:sub(2, 3), 16)
  local g = tonumber(hex:sub(4, 5), 16)
  local b = tonumber(hex:sub(6, 7), 16)

  attenuation = attenuation / 100

  if vim.go.background == 'light' then
    r = math.min(255, r + attenuation * (255 - r))
    g = math.min(255, g + attenuation * (255 - g))
    b = math.min(255, b + attenuation * (255 - b))
  else
    r = math.max(0, r - attenuation * r)
    g = math.max(0, g - attenuation * g)
    b = math.max(0, b - attenuation * b)
  end

  return true, ('#%02X%02X%02X'):format(r, g, b)
end

return M
