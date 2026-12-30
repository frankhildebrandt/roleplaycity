local Belts = require("games.linden.character.belts")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1940, 1100, "Gürtelprobe", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local dyes = {6, 9, 6, 6, 6, 11, 3, 3, 4, 5, 14, 12, 16, 6, 8, 9, 15, 3, 11, 1, 39, 3, 1, 14, 49, 43, 42, 30, 45, 48, 39}
assert(#dyes <= #Belts.names - 1)

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.top, look.outfit, look.topColor = body, 5, 8, 2
    look.trousers, look.bottom, look.bottomColor = 8, 14, 1
    look.belt, look.beltColor, look.buckleColor = cut, dyes[(cut - 2) % #dyes + 1], ({2, 7, 13, 7})[cut % 4 + 1]
    return look
end

local function mesh(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.belt == look.belt)
    local _, parts = Wardrobe.fit(restored)
    local belt
    for _, part in ipairs(parts) do
        if part.kind == 18 then
            assert(not belt and part.texture and part.mesh and not part.transparent)
            assert(part.color == Fabrics.palette[look.beltColor] and part.accent == Fabrics.palette[look.buckleColor])
            belt = part.mesh
        end
    end
    return belt
end

-- Recolour a live part, then change waistband and body without losing the cached original.
local function check(body, cut)
    local look = outfit(body, cut)
    local cargo = assert(mesh(look))
    look.beltColor, look.buckleColor = #Fabrics.palette, 1
    assert(mesh(look) == cargo)
    look.bottom = 12
    local low = assert(mesh(look))
    look.top = 22
    local covered = assert(mesh(look))
    look.top, look.outfit = 1, 4
    local tucked = assert(mesh(look))
    assert(covered ~= low and covered ~= tucked and tucked ~= low)
    look.top, look.outfit = 5, 8
    look.bottom = 7
    local high = assert(mesh(look))
    assert(cargo ~= low and cargo ~= high and low ~= high)
    look.bottom, look.trousers = 1, 2
    local denim = assert(mesh(look))
    look.trousers = 3
    local suit = assert(mesh(look))
    assert(denim ~= cargo and suit ~= denim)
    look.trousers = 8
    assert(not mesh(look))
    if Look.limits.skirt then
        look.skirt = 2
        assert(mesh(look) == cargo)
        look.skirt = 1
    end
    look.bottom, look.belly = 14, 9
    assert(mesh(look) ~= cargo)
    look.belly = 5
    assert(mesh(look) == cargo)
    look.shoeCut = 6
    local _, parts = Wardrobe.fit(look)
    local belt, shoe
    for _, part in ipairs(parts) do
        if part.mesh == cargo then belt = part elseif part.kind == 18 then shoe = part end
    end
    assert(belt and shoe and belt.texture == shoe.texture and parts.sole)
    assert(shoe.color == Fabrics.palette[look.shoeColor] and belt.color == Fabrics.palette[look.beltColor])
    look.shoeCut = 1
    look.belt = 1
    assert(not mesh(look))
end

local function caption(i, x, y, w, h)
    Panel.label(font, Belts.names[i + 1], x, y + h/2 - 20, 17, 0xfff9ee, w - 24, "center")
end

local function sheet(body, mode, pose)
    Studio.sheet(renderer, "belts-" .. mode .. "-" .. body, 5, 5, function(p, i)
        local look = outfit(body, i + 1)
        p.yaw, p.id = 0.04, 1
        pose(p, look, i)
        p.state.look = Look.encode(look)
        local scale = Stature.scale(body, look.height)
        local height = body == 1 and 0.992 or 0.900
        if p.state.sitting then height = height - Stature.seatDrop(body, scale) end
        return (mode == "layers" and 3.4 or 2.22) * scale, height * scale, 0
    end, mode == "front" and caption or nil)
end

for body = 1, 2 do
    Studio.sheet(renderer, "belts-flohgold-" .. body, 3, 2, function(p, i)
        local column = (i - 1) % 3 + 1
        local look = outfit(body, i <= 3 and 27 or 28)
        look.buckleColor = 62
        local height = body == 1 and 0.974 or 0.883
        p.yaw, p.id = 0.04, 1
        if column == 2 then
            look.bottom, look.trousers, p.yaw = 1, 2, 0.37
            look.build, look.fitness = body == 1 and 9 or 1, body == 1 and 7 or 1
            p.speed, p.distance, height = 1.55, 0.35, height - 0.024
        elseif column == 3 then
            p.state.sitting, p.yaw, p.tilt = true, 0.18, math.rad(-34)
            height = height - Stature.seatDrop(body, 1) - 0.05
        end
        p.state.look = Look.encode(look)
        return column == 2 and 1.23 or 1.65, height, 0
    end)
end
if arg[3] == "vintage" then return end

for body = 1, 2 do
    for cut = 2, #Belts.names do check(body, cut) end
    sheet(body, "front", function() end)
    sheet(body, "classic", function(p, look, i)
        look.bottom, look.trousers = 1, ({1, 2, 3, 7})[i % 4 + 1]
        p.yaw, p.speed, p.distance = -0.3, 1.55, i * 0.17
    end)
    sheet(body, "seat", function(p, look, i)
        p.state.sitting, p.yaw = true, i % 2 == 0 and 3.23 or 0.02
        look.bottom, look.trousers = i <= 10 and 1 or 12, i <= 10 and 3 or 8
        look.build, look.fitness = 1, 7
    end)
    sheet(body, "layers", function(p, look, i)
        p.yaw = 0.43
        look.build, look.fullness, look.hipWidth, look.belly = 9, 9, 9, 9
        look.coat, look.bottom = ({2, 4, 1, 8, 1})[i % 5 + 1], i <= 10 and 7 or 14
        if i == 14 or i == 17 then look.top = 22 end
        if i > 10 and Look.limits.skirt then look.bottom, look.skirt = 1, 2 end
    end)
end
assert(not window.visible())
print("PASS belts | two rigs, 31 designs, separate dyes, mesh cache, walking, sitting and outerwear")
