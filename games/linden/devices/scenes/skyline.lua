-- Klint across the water: the stepped tower of Crown Point, brick blocks in front and the steel arch to Ironhook.
local Paint = require("games.linden.devices.scenes.paint")
local rect, line, tri, circle = overlay.rect, overlay.line, overlay.triangle, overlay.circle

local palettes = {
    evening = {
        sky = {{24, 214, 1.9}, {27, 117, 1.8}, {58, 38, 1.1}}, water = {{122, -98, 0.6}, {79, -57, 0.6}, {90, -44, 0.6}},
        base = 0x16182e, top = 0x181b3a, sun = 0xffdc9c, glow = 0x80ffb066,
        far = 0x6b4664, tower = 0x3a2c52, near = 0x211d38, steel = 0x9c5a55, light = 0xffcf7f, lit = 0.35,
        shine = 0x70ffc27a,
    },
    night = {
        sky = {{6, 34, 1.5}, {9, 34, 1.5}, {24, 52, 1.2}}, water = {{26, -18, 0.6}, {30, -19, 0.6}, {54, -30, 0.6}},
        base = 0x080b18, top = 0x06091a, glow = 0x30b9a0ff, stars = 40,
        far = 0x222a49, tower = 0x1a2140, near = 0x0f142a, steel = 0x414c7c, light = 0xffd98f, lit = 0.05,
        shine = 0x60ffd08a,
    },
    mist = {
        sky = {{62, 160, 1.3}, {82, 120, 1.2}, {108, 78, 1.1}}, water = {{178, -136, 0.6}, {168, -104, 0.6}, {160, -76, 0.6}},
        base = 0x2a4054, top = 0x3e526c, sun = 0xfff1d8, glow = 0x70fff0d8,
        far = 0xa8a9b2, tower = 0x8b92a2, near = 0x5f6c80, steel = 0x3f4c60, light = 0xffe2ae, lit = 0.9,
        shine = 0x38ffffff, fog = 0x12e8e2dc,
    },
}

local function stars(w, horizon, count)
    for i = 1, count do
        local x, y = w * (0.5 + 0.49 * math.sin(i * 7.31)), 34 + (horizon - 150) * (0.5 + 0.5 * math.sin(i * 3.77 + 1))
        circle(x, y, 0.7 + 0.6 * math.sin(i * 1.9)^2, 0xb0e6e4f2)
    end
end

-- Fixed numbers decide which windows are lit.
local function windows(x, top, width, bottom, seed, p)
    for column = 0, math.floor((width - 6) / 6) - 1 do
        for floor = 0, math.floor((bottom - top) / 9) - 2 do
            if math.sin(seed * 12.9 + floor * 7.7 + column * 3.1) > p.lit then
                rect(x + 4 + column * 6, top + 7 + floor * 9, 2.6, 4, 0, p.light)
            end
        end
    end
end

local function blocks(w, horizon, p)
    local count = math.floor(w / 25)
    for i = 0, count - 1 do
        local x, height = i * w / count, 44 + 66 * math.sin(i * 1.7 + 0.6)^2
        rect(x, horizon - height, w / count - 3, height, 0, p.far)
        rect(x + 4, horizon - height - 7, w / count - 11, 8, 0, p.far)
    end
end

local function tower(x, horizon, p)
    local steps = {{66, 74}, {52, 112}, {38, 142}, {24, 160}, {12, 170}}
    for i, step in ipairs(steps) do rect(x - step[1] / 2, horizon - step[2], step[1], step[2], 0, p.tower) end
    line(x, horizon - 168, x, horizon - 190, 2, p.tower)
    for i = 1, 4 do
        windows(x - steps[i][1] / 2, horizon - steps[i][2], steps[i][1], horizon - (i > 1 and steps[i - 1][2] or 40), i, p)
    end
    circle(x, horizon - 190, 1.6, 0xff6a52)
end

-- A tank on four legs, as on the old lofts.
local function tank(x, y, color)
    for side = -1, 1 do line(x + side * 4, y, x + side * 4, y - 8, 1.2, color) end
    rect(x - 6, y - 18, 12, 11, 0, color)
    tri(x - 7, y - 18, x + 7, y - 18, x, y - 24, color)
end

local function lofts(w, horizon, p)
    local count = math.floor(w / 36)
    for i = 0, count - 1 do
        local x, width = i * w / count, w / count
        local height = 22 + 34 * math.sin(i * 2.1 + 1.2)^2
        rect(x, horizon - height, width, height, 0, p.near)
        windows(x, horizon - height, width, horizon, i + 7, p)
        if i % 3 == 1 then tank(x + width * 0.6, horizon - height, p.near) end
    end
end

local function arch(w, horizon, p)
    local span, deck = math.min(150, w * 0.42), horizon + 6
    for i = 0, 15 do
        local a, b = i / 16, (i + 1) / 16
        local y, z = deck - 176 * a * (1 - a), deck - 176 * b * (1 - b)
        line(a * span + 2, y, b * span + 2, z, 3.4, p.steel)
        line(a * span + 2, y, a * span + 2, deck, 1.1, p.steel)
    end
    rect(0, deck - 2, span + 16, 5, 0, p.steel)
    for _, x in ipairs({8, span}) do rect(x - 3, deck, 8, 16, 0, p.steel) end
end

local function water(w, horizon, x, p)
    Paint.bands(w, horizon, horizon + 140, p.water, 60)
    for i = 1, 46 do
        local spread = i % 2 == 0 and w * 0.48 or 14 + i
        local center = i % 2 == 0 and w / 2 or x
        local left = math.max(4, math.min(w - 24, center + spread * math.sin(i * 5.3) - 8))
        rect(left, horizon + 5 + i * 2.4, 5 + 13 * math.sin(i * 1.7)^2, 1.4, 0, p.shine)
    end
end

return function(ui, name)
    local p, w = palettes[name], ui.w
    local horizon, x = math.floor(ui.h * 0.57), w * (ui.phone and 0.66 or 0.70)
    Paint.base(ui, p.base, p.top)
    Paint.bands(w, 31, horizon, p.sky, 70)
    if p.stars then stars(w, horizon, p.stars) end
    overlay.glow(x - 60, horizon - 40, w * 0.5, 150, p.glow)
    if p.sun then circle(x - 62, horizon - 74, ui.phone and 26 or 36, p.sun) end
    blocks(w, horizon, p)
    tower(x, horizon, p)
    lofts(w, horizon, p)
    water(w, horizon, x, p)
    arch(w, horizon, p)
    for i = 1, p.fog and 24 or 0 do rect(0, horizon - i * 4, w, i * 4, 0, p.fog) end
end
