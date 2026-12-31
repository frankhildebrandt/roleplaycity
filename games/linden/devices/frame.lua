local Frame = {}
Frame.__index = Frame
local min, max, floor = math.min, math.max, math.floor
local rect, circle = overlay.rect, overlay.circle
local Theme = require("games.linden.devices.theme")

-- Both devices have their own logical screen. Use the same transform for clicks and scissoring.
function Frame.new(fonts, kind, theme)
    local sw, sh = window.size()
    local phone = kind == "phone"
    local h = phone and min(670, max(510, sh - 96)) or min(672, max(520, sh - 140))
    local w = phone and 324 or floor(h * 1.53)
    local scale = min((sw - 48) / w, (sh - 44) / h, max(1, min(1.4, sh / 960)))
    local x = phone and sw - w * scale - min(50, sw * 0.038) or (sw - w * scale) / 2
    local y = phone and sh - h * scale - min(45, sh * 0.055) or (sh - h * scale) / 2
    local f = setmetatable({x = floor(x), y = floor(y), scale = scale, w = w, h = h, phone = phone,
        fonts = fonts, theme = theme or Theme.light, areas = {}, sw = sw, sh = sh}, Frame)
    f.mx, f.my = f:cursor()
    return f
end

function Frame:cursor()
    local x, y = input.position()
    return (x - self.x) / self.scale, (y - self.y) / self.scale
end

function Frame:clip(x, y, w, h)
    local s = self.scale
    overlay.clip(floor(self.x + x * s), floor(self.y + y * s), math.ceil(w * s), math.ceil(h * s))
end

function Frame:area(id, x, y, w, h)
    self.areas[#self.areas + 1] = {id = id, x = x, y = y, w = w, h = h}
    return self.mx >= x and self.my >= y and self.mx < x + w and self.my < y + h
end

function Frame:hit()
    local x, y = self:cursor()
    for i = #self.areas, 1, -1 do
        local a = self.areas[i]
        if x >= a.x and y >= a.y and x < a.x + a.w and y < a.y + a.h then return a.id end
    end
    if x < -10 or y < -10 or x > self.w + 10 or y > self.h + 10 then return "close" end
end

function Frame:text(text, x, y, size, color, width, align, font)
    font = self.fonts[font or "body"]
    local length = font:width(text, size, 0)
    if width and length > width then size, length = size * width / length, width end
    if align == "center" then x = x - length / 2 elseif align == "right" then x = x - length end
    font:draw(text, floor(x + 0.5), floor(y - size / 2 + 0.5), size, color, 0)
end

function Frame:button(id, label, x, y, w, h, color, ink)
    local hot = self:area(id, x, y, w, h)
    rect(x, y, w, h, 11, color or self.theme.primary)
    if hot then rect(x, y, w, h, 11, 0x26ffffff) end
    self:text(label, x + w / 2, y + h / 2, 17, ink or 0xffffff, w - 12, "center", "bold")
end

function Frame:begin()
    local w, h, r = self.w, self.h, self.phone and 31 or 15
    rect(0, 0, self.sw, self.sh, 0, self.phone and 0x2007131c or 0x7008131b)
    overlay.push(self.x, self.y, self.scale)
    for i = 20, 2, -3 do rect(-9 - i, -3 - i, w + 18 + 2*i, h + 18 + 2*i, r + i + 8, 0x1105090d) end
    rect(w + 5, 104, 7, 53, 3, 0x45535e)
    rect(-12, 82, 6, 32, 3, 0x45535e)
    rect(-12, 122, 6, 32, 3, 0x45535e)
    rect(-10, -10, w + 20, h + 20, r + 10, 0xb5c4c7)
    rect(-9, -9, w + 18, h + 18, r + 9, 0x384651)
    rect(-7, -7, w + 14, h + 14, r + 7, 0x080c10)
    rect(0, 0, w, h, r, self.theme.paper)
end

function Frame:finish(dark)
    local w, h = self.w, self.h
    local ink = (dark or self.theme.dark) and 0xffffff or self.theme.ink
    self:text(self.time, self.phone and 22 or 16, 18, 15, ink, 74, nil, "bold")
    if self.phone then
        rect(w / 2 - 35, 7, 70, 19, 10, 0x080c10)
        circle(w / 2 + 23, 16, 4, 0x192837)
        circle(w / 2 + 22, 15, 1, 0x627c84)
    else
        circle(-5, h / 2, 2.5, 0x243b4c)
    end
    for i = 1, 4 do rect(w - 76 + 4*i, 24 - i*3, 3, i*3, 1.4, ink) end
    rect(w - 49, 12, 23, 11, 3, ink)
    rect(w - 24, 15, 2, 5, 1, ink)
    local over = self:area("home", w / 2 - 76, h - 24, 152, 24)
    rect(w / 2 - 48, h - 12, 96, over and 6 or 4, 2, ink)
    overlay.pop()
end

return Frame
