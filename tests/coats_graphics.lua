local Coats = require("games.linden.character.coats")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tailoring = require("games.linden.character.tailoring")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1200, 820, "Jacken", true)
assert(not window.visible())
window.limit(0)
if arg[3] == "trade" then window.resize(1350, 1032)
elseif arg[3] == "shift" then window.resize(2192, 1352)
else window.resize(1900, 1640) end
local renderer = Renderer.new(1024, require("engine.client.shader"))
if arg[3] == "fall" then return require("tests.coat_fall")(renderer) end
if arg[3] == "fit" then return require("tests.coat_silhouettes")(renderer) end
-- Let the hidden window settle on its final display scale before the first clipped sheet.
for _ = 1, 3 do
    window.begin()
    overlay.clear(0x243b42)
    window.finish()
end
if arg[3] == "shift" then return require("tests.shift_graphics")(renderer) end
if arg[3] == "trade" then return require("tests.trade_graphics")(renderer) end
local dyes = {
    9, 3, 14, 16, 1, 8, 6, 12, 15, 4, 7, 7, 6, 5, 3, 11, 13, 9, 14, 10,
    2, 12, 3, 9, 5, 14, 5, 16, 3, 13, 6, 8, 15, 1, 9, 11, 4, 1,
    3, 12, 5, 9, 14, 1, 11, 4, 8, 3, 4, 7, 6, 12,
    47, 1, 84, 27, 3, 92, 123, 112, 32, 127, 14, 16, 98,
    23, 47, 2, 3, 87, 30, 47, 62, 16, 28, 12, 14,
    48, 30, 87, 16, 6, 7, 12, 9, 14, 1, 3, 4, 15,
    30, 62, 2, 7, 14, 13, 5, 14, 9, 123, 16, 8,
    7, 1, 16, 9, 3, 14, 11,
    25, 2, 40,
    60, 46, 48, 7, 3, 85,
    25, 30, 39, 27, 32, 39, 49, 23, 3, 42, 102, 98, 1, 23, 29,
    30, 22, 32, 2, 23, 9, 5, 28, 72, 54, 42,
}
local prints = {
    1, 13, 3, 5, 4, 2, 9, 6, 8, 7, 1, 1, 3, 11, 4, 15, 10, 12, 16, 14,
    17, 3, 1, 29, 33, 41, 28, 1, 2, 40, 60, 57, 34, 24, 4, 23, 58, 1,
    1, 3, 28, 4, 1, 6, 2, 1, 1, 13, 29, 1, 1, 3,
    30, 4, 1, 2, 1, 84, 22, 18, 86, 1, 45, 3, 1,
    1, 3, 1, 1, 1, 1, 1, 24, 1, 1, 29, 1,
    1, 1, 1, 1, 4, 1, 1, 14, 16, 1, 1, 1, 4,
    1, 1, 1, 1, 1, 4, 1, 1, 1, 24, 1, 29,
    1, 1, 74, 1, 1, 1, 1,
    82, 1, 87,
    1, 1, 1, 82, 1, 1,
    83, 82, 81, 73, 1, 1, 1, 1, 76, 1, 1, 1, 1, 1, 1,
    2, 3, 81, 1, 1, 1, 82, 3, 1, 1, 1,
}
assert(#Coats.names > #dyes and #prints == #dyes)

local function outfit(body, i)
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, (i - 1) % 6 + 1, 1
    look.coat, look.coatColor, look.coatPrint = i + 1, dyes[(i - 1) % #dyes + 1], prints[(i - 1) % #prints + 1]
    look.trousers, look.lower, look.shoes = (i - 1) % 8 + 1, 3, (i - 1) % 3 + 1
    return look
end

-- The matching legacy outfit must still split at the waist when a jacket is worn.
local function fitted(look)
    local _, parts = Wardrobe.fit(look)
    local cloth, trousers, shirts
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            local cut = look.coat
            local finish = (cut == 116 or cut == 131 or cut == 138) and Fabrics.finish.satin or
                           (cut == 125 or cut == 140) and Fabrics.finish.velvet or
                           cut == 52 and Fabrics.finish.ribbedLeather or
                           (cut == 24 or cut == 126 or cut == 127 or cut == 129) and Fabrics.finish.leather or 0
            assert(not cloth and not part.transparent and part.variant == Tailoring.cloth(look, "coat") + finish)
            assert(part.mesh and part.texture and part.color == Fabrics.palette[look.coatColor])
            if Coats.closed[look.coat] then
                local trim = parts[i + 1]
                assert(trim.kind == 1 and trim.mesh and trim.texture and trim.texture ~= part.texture)
                assert(not trim.transparent and trim.color == parts[1].color)
            end
            cloth = part
        elseif part.kind == 4 and part.accent == Wardrobe.dye[look.dye] and not shirts
            and not Coats.closed[look.coat] then
            shirts = part
        elseif (part.kind == 4 and part.accent) or (part.kind == 14 and part.variant == 3) then
            assert(not trousers and not part.transparent)
            trousers = part.mesh
        end
    end
    assert((shirts == nil) == (Coats.closed[look.coat] == true))
    return assert(cloth), assert(trousers)
end

-- Mix corsets, short tops, shirts and a two-piece swimsuit beneath the new jackets.
local tops = {2, 20, 22, 6, 8, 6, 20, 2, 7, 21, 8, 20, 2, 20, 7, 1, 10,
              20, 10, 20, 2, 17, 8, 4, 20, 7, 2, 20, 10, 2, 6}
local function layers(look)
    if look.coat == 3 then look.outfit, look.top = 8, 2 end
    if look.coat < 23 then return end
    look.outfit = 8
    look.top = tops[look.coat - 22] or ({2, 20, 23, 31, 44})[look.coat % 5 + 1]
    look.topColor = look.coatColor == 5 and 1 or 2
    if look.top == 1 or look.top == 7 then
        look.swimTop, look.swimTopColor = 2, 8
        look.swimBottom, look.swimBottomColor, look.trousers = 2, 8, 8
    end
end

local pages = {
    {first = 2, last = 21, columns = 5, rows = 4, prefix = "coats-"},
    {first = 22, last = 39, columns = 6, rows = 3, prefix = "coats-open-"},
    {first = 40, last = 53, columns = 5, rows = 3, prefix = "coats-ride-"},
    {first = 54, last = 66, columns = 5, rows = 3, prefix = "coats-atelier-"},
    {first = 67, last = 78, columns = 4, rows = 3, prefix = "coats-rider-"},
    {first = 79, last = 91, columns = 5, rows = 3, prefix = "coats-metro-"},
    {first = 92, last = 103, columns = 4, rows = 3, prefix = "coats-baltic-"},
    {first = 104, last = 110, columns = 4, rows = 2, prefix = "coats-shift-"},
    {first = 111, last = 113, columns = 3, rows = 1, prefix = "coats-trade-"},
    {first = 114, last = 119, columns = 3, rows = 2, prefix = "coats-revier-"},
    {first = 120, last = 132, columns = 5, rows = 3, prefix = "coats-nordsteg-work-"},
    {first = 133, last = 145, columns = 5, rows = 3, prefix = "coats-nordsteg-night-"},
}
local function sheet(body, name, setup, page)
    local legacy = page == pages[1]
    local file = page.prefix .. name .. "-" .. body
    if arg[3] == "pixels" then file = name end
    Studio.sheet(renderer, file, page.columns, page.rows, function(p, i)
        i = i + page.first - 2
        -- Put the released biker vest beside the new cuts in the last spare tile.
        if i >= page.last then i = 2 end
        local look = outfit(body, i)
        if not legacy and arg[3] ~= "pixels" then layers(look) end
        p.yaw, p.id = 0.08, 1
        setup(p, look, i)
        local scale = Stature.scale(body, look.height)
        local target = body == 1 and 1.232 or 1.132
        if p.state.sitting then target = target - Stature.seatDrop(body, scale) end
        p.state.look = Look.encode(look)
        local saved = Look.decode(p.state.look)
        assert(saved.coat == look.coat and saved.coatColor == look.coatColor and saved.coatPrint == look.coatPrint)
        if name == "wave" then
            p.center = -0.035
            return (legacy and 11.10 or 10.9) * scale, (target + 0.095) * scale, 0
        end
        local distance = (name == "front" or name == "back") and 10.44 or 8.58
        return (legacy and distance or 7.9 * page.rows / 3) * scale, target * scale, 0
    end)
end

local function series(body, page)
    sheet(body, "front", function(_, look) look.coatPrint = 1 end, page)
    sheet(body, "back", function(p, look) p.yaw, look.coatPrint = math.pi, 1 end, page)
    sheet(body, "prints", function(p, look)
        p.yaw, look.build, look.fitness = -0.5, 9, 1
    end, page)
    sheet(body, "wave", function(p, look)
        p.state.wave, p.yaw = 1.1, 0.51
        look.height, look.build, look.fitness = 1, 1, 7
    end, page)
    sheet(body, "seat", function(p, look)
        p.state.sitting, p.yaw = true, -0.68
        look.height, look.build, look.fitness = 9, 9, 7
    end, page)
    sheet(body, "run", function(p, look, i)
        p.speed, p.distance, p.yaw = 5.8, i * 0.42, 2.35
        look.height, look.build, look.fitness, look.hair = 1, 1, 1, 8
    end, page)
end

if arg[3] == "pixels" then return require("tests.coats_pixels")(sheet, pages) end

for body = 1, 2 do
    for i = 1, #dyes do
        local look = outfit(body, i)
        look.outfit = ({1, 4, 5, 6})[(i - 1) % 4 + 1]
        look.trousers = look.outfit
        local a, pants = fitted(look)
        look.coatColor, look.coatPrint = 2, 16
        local b, same = fitted(look)
        assert(a.mesh == b.mesh and a.texture == b.texture and pants == same)
        look.trousers = look.trousers % 8 + 1
        local c, other = fitted(look)
        -- An open jacket hangs over the trousers it was fitted to.
        assert((c.mesh == b.mesh) == (Coats.closed[look.coat] == true) and other ~= same)
    end
    if not arg[3] then series(body, pages[1]) end
    if arg[3] ~= "ride" and arg[3] ~= "new" then series(body, pages[2]) end
    if arg[3] ~= "new" then series(body, pages[3]) end
    if not arg[3] or arg[3] == "new" then
        for i = 4, #pages do series(body, pages[i]) end
    end
end
assert(not window.visible())
print("PASS coats | 144 cuts on both rigs, trousers, dyes and prints")
