local Look = require("games.linden.character.look")
local Fabrics = require("games.linden.character.fabrics")
local Footwear = require("games.linden.character.footwear")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1560, 960, "Schuhprobe", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local palette = {12, 14, 8, 3, 2, 6, 5, 9, 3, 6, 7, 5, 15, 3, 6, 3, 16, 9, 2, 6, 8, 14, 5, 11, 1, 2, 9, 8, 13, 3}

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.bottom, look.socks, look.shoes = body, 2, 4, 4
    look.shoeCut, look.shoeColor, look.shoeAccent = cut, palette[cut - 1], cut % 3 == 0 and 7 or 2
    return look
end

-- Exercise real exported meshes, ankle seams, stocking layers and the shape cache.
local function check(look, bare)
    local _, parts = Wardrobe.fit(Look.decode(Look.encode(look)))
    local pair, stockings = nil, 0
    for _, part in ipairs(parts) do
        if part.kind == 18 then
            assert(not pair and not part.transparent and part.variant == look.shoeCut)
            assert(part.color == Fabrics.palette[look.shoeColor] and part.accent == Fabrics.palette[look.shoeAccent])
            pair = part.mesh
        elseif part.kind == 16 then stockings = stockings + 1 end
    end
    assert(pair and pair ~= bare and parts.sole)
    if look.stockings ~= 1 then assert(stockings == (look.bottom == 2 and 2 or 1)) end
    return pair
end

local function catalog(body, start)
    local function pose(p, index)
        local cut = start + index
        local look = outfit(body, cut)
        local tall = cut >= 12 and cut <= 20
        local scale = Stature.scale(body, look.height)
        p.yaw, p.id, p.state.look = body == 1 and 0.81 or -1.16, 1, Look.encode(look)
        local height = (tall and 0.63 or 0.51) * scale
        p.center = -math.sin(p.yaw) * 0.088 * scale / (height * 3)
        return 3 * height / 0.462 + 0.09, height * 0.285, 0
    end
    local function label(i, x, y, w, h)
        Panel.label(font, Footwear.names[start + i], x, y + h/2 - 22, 18, 0xfff9ee, w - 24, "center")
    end
    local name = ("schuhregal-%d-%d"):format(body, start + 1)
    Studio.sheet(renderer, name, 5, 3, pose, label)
end

for body = 1, 2 do
    for cut = 2, #Footwear.names do
        local look = outfit(body, cut)
        local original = check(look)
        look.shoeColor, look.shoeAccent = 1, 7
        assert(check(look) == original)
        look.stockings, look.stockingsWeave = 9, 2
        assert(check(look) == original)
        look.bottom = 5
        check(look, original)
        look.stockings, look.socks = 1, 2
        check(look, original)
    end
    catalog(body, 1)
    catalog(body, 16)
    local cuts = {2, 12, 17, 22, 29}
    Studio.sheet(renderer, "schritte-" .. body, 5, 3, function(p, i)
        local look = outfit(body, cuts[(i-1)%5+1])
        look.bottom = i <= 5 and 12 or 2
        look.stockings = i > 5 and i <= 10 and 6 or 1
        look.stockingsColor, look.stockingsWeave = 3, 2
        p.speed, p.distance, p.yaw = i > 10 and 3.25 or 1.55, i > 5 and 0.41 or 0.19, 1.17
        p.id, p.state.look = 1, Look.encode(look)
        return 5.2, 0.27, 0
    end)
    local summer = {24, 26, 27, 29, 31}
    Studio.sheet(renderer, "abrollen-" .. body, 5, 3, function(p, i)
        local look = outfit(body, summer[(i - 1) % 5 + 1])
        local phase = math.floor((i - 1) / 5)
        look.stockings, look.stockingsColor, look.stockingsCuff = 15, 3, 11
        look.stockingsWeave = 2
        p.id, p.state.look = 1, Look.encode(look)
        p.speed, p.lead, p.yaw = 1.55, 60 + phase * 10, 1.14
        return body == 1 and 7.85 or 6.9, 0.28, 1.5
    end)
end
assert(not window.visible())
print("PASS footwear | 30 pairs on both rigs, colour changes, bare ankles, socks, stockings and trousers")
