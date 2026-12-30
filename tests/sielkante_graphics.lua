local Clothing = require("games.linden.character.clothing")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")
local Swimwear = require("games.linden.character.swimwear")
local Tailoring = require("games.linden.character.tailoring")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1400, 1000, "Sielkante", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

-- Garment dye, fabric, and a representative shoe. Keep both rigs on the same swatches.
local styles = {
    {28, 1, 10}, {35, 3, 10}, {32, 1, 9}, {30, 1, 10}, {40, 85, 11}, {71, 82, 9},
    {22, 1, 163}, {4, 74, 15}, {47, 9, 18}, {29, 1, 158},
    {27, 73, 5}, {91, 1, 6}, {33, 82, 5}, {95, 1, 39},
    {14, 1, 8}, {2, 1, 8}, {36, 82, 13}, {22, 85, 15}, {27, 1, 158}, {60, 1, 159},
    {5, 82, 7}, {32, 81, 26}, {71, 1, 14}, {20, 1, 2}, {76, 1, 2}, {91, 74, 16},
    {33, 1, 7}, {27, 74, 5}, {55, 1, 13}, {63, 1, 36}, {47, 1, 2}, {22, 1, 18},
    {90, 1, 1}, {47, 1, 1}, {85, 1, 1}, {1, 1, 1}, {82, 1, 1}, {54, 1, 1}, {91, 1, 1}, {28, 1, 1},
}

local function choice(i)
    if i <= 26 then return "bottom", 70 + i end
    return i <= 32 and "shorts" or "swimBottom", i - 17
end

local function outfit(body, i)
    local slot, cut = choice(i)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers, look.top = body, body + 1, 8, 8, 11
    look.topColor, look.lower, look.socks, look.shoes = 2, 5, 4, 4
    look[slot], look[slot .. "Color"], look[slot .. "Print"], look.shoeCut = cut, unpack(styles[i])
    look.shoeColor, look.shoeAccent = 42, 3
    return look
end

-- Force the actual rig and compare live meshes across a dye change and a change of body.
local function fitting(body, i)
    local slot = choice(i)
    local look = outfit(body, i)
    local function mesh(dye)
        look[slot .. "Color"], look[slot .. "Print"] = dye, dye
        local _, parts = Wardrobe.fit(Look.decode(Look.encode(look)))
        assert(parts.lapRest and math.abs(parts.lapRest.pitch) < 0.16)
        for _, piece in ipairs(parts) do
            if piece.kind == 15 and piece.variant == dye and piece.color == Fabrics.palette[dye] then
                assert(piece.texture and not piece.transparent)
                return piece.mesh
            end
        end
        error("Missing garment " .. i)
    end
    local plain = mesh(128)
    assert(mesh(127) == plain)
    look.hipWidth, look.thighSize = 9, 9
    assert(mesh(127) ~= plain)
end

-- The released rashguard, the standalone neoprene and the new bottoms need disjoint mesh names.
local function swim(body, cut, number, family)
    local look = Look.neutral()
    look.body, look.swimBottom = body, cut
    local rig = Tailoring.rig(body, family)
    local names = {"swimBottom", "swimBottomEdge", "swimBottomTrim", "swimBottomLegs"}
    local count = 0
    local function add(name, _, _, _, _, source)
        count = count + 1
        assert(source == rig and name == names[count] .. number)
        return {}
    end
    local _, rest = Swimwear.half(look, add, {worn = {}}, "swimBottom", "fit", "skin", 0)
    assert((rest ~= nil) == (cut >= 16))
    assert(count == #names)
end

local function pose(p, look, view)
    p.id, p.yaw, p.state.walk = 1, 0.34, 1
    if view == "back" then
        p.yaw, look.build, look.fitness = 3.60, 9, 1
        look.hipWidth, look.glutes, look.thighSize = 9, 9, 9
    elseif view == "stride" then
        p.yaw, p.speed, p.lead = 1.24, 1.55, 76
        look.build, look.fitness = 1, 7
        if look.shorts > 1 then look.bottom, look.bottomColor = 5, 30 end
    elseif view == "seat" then
        p.yaw, p.state.sitting, p.tilt = 0.65, true, math.rad(-16)
        look.build, look.fitness, look.thighSize, look.hipWidth = 9, 7, 9, 9
    elseif view == "rest" then
        p.yaw, p.state.sitting, p.state.walk, p.tilt = 0.49, true, 2, math.rad(-20)
    elseif view == "sprint" then
        p.speed, p.lead, p.yaw = 7.6, 90, 0.43
        look.build, look.fitness, look.belly, look.glutes, look.calfSize = 9, 1, 9, 9, 9
        look.top, look.outfit = 1, 4
    end
end

local function sheet(body, view, offset)
    local name = "sielkante-" .. view .. "-" .. body .. "-" .. (offset / 20 + 1)
    Studio.sheet(renderer, name, 5, 4, function(p, tile)
        local i = offset + tile
        local look = outfit(body, i)
        local scale = body == 1 and 1 or 0.925
        local height, centre = 1.43, 0.54
        pose(p, look, view)
        if i > 26 then height, centre = 0.94, 0.74 end
        if p.speed > 0 then height, centre = 1.59, 0.52 end
        if p.state.sitting then
            height, centre = 1.34, 0.32
            p.center = -math.sin(p.yaw) * 0.29 / (height * 4)
        end
        p.state.look = Look.encode(look)
        return 4 * height * scale / 0.462 + 0.09, centre * scale, view == "rest" and 4 or 0
    end, function(tile, x, y, w, h)
        local slot, cut = choice(offset + tile)
        local title = cut .. "   " .. Clothing.labels[slot][cut]
        overlay.rect(x - w/2, y + h/2 - 33, w, 33, 0, 0xe2233c43)
        Panel.label(fonts.bold, title, x, y + h/2 - 16, 16, 0xfff9ee, w - 18, "center")
    end)
end

-- Each row wears the same six hems over a different opaque base layer.
local function layers(body)
    Studio.sheet(renderer, "sielkante-layers-" .. body, 6, 3, function(p, tile)
        local look = outfit(body, 27 + (tile - 1) % 6)
        look.bottom, look.bottomColor = 5 + math.floor((tile - 1) / 6), 30
        if look.bottom == 6 then look.top = 18 end
        look.hipWidth, look.thighSize, look.glutes = 9, 9, 9
        p.state.look, p.state.walk, p.id, p.yaw = Look.encode(look), 1, 1, 0.63
        local scale = body == 1 and 1 or 0.925
        return 3 * 1.24 * scale / 0.462, 0.60 * scale, 0
    end)
end

Studio.resize(1800, 1600)
for body = 1, 2 do
    swim(body, 11, 15)
    swim(body, 15, 21, "swimwear-kaje")
    for cut = 16, 23 do swim(body, cut, cut + 6, "swimwear-sielkante") end
    for i = 1, #styles do fitting(body, i) end
    if not arg[3] or arg[3] == "layers" then layers(body) end
    for _, view in ipairs({"front", "back", "stride", "seat", "rest", "sprint"}) do
        if not arg[3] or arg[3] == view then
            sheet(body, view, 0)
            sheet(body, view, 20)
        end
    end
end
assert(not window.visible())
print("PASS sielkante | 40 cuts, both rigs, wardrobe cache and studio poses")
