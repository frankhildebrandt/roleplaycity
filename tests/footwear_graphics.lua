if arg[3] == "overknees" then return require("tests.overknees_graphics") end
if arg[3] == "heels" then return require("tests.heel_graphics") end
if arg[3] == "quarter" then return require("tests.quarter_graphics") end
if arg[3] == "docklauf" then return require("tests.docklauf_graphics") end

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
require("tests.heel_fitting")(renderer)
local font = require("engine.client.fonts").new().bold
local palette = {
    12, 14, 8, 3, 2, 6, 5, 9, 3, 6, 7, 5, 15, 3, 6, 3, 16, 9, 2, 6, 8, 14, 5, 11, 1, 2, 9, 8, 13, 3,
    9, 6, 14, 10, 7, 12, 13, 8, 3, 1, 9, 3, 14, 11, 3, 8,
    [148] = 85, [149] = 6, [150] = 3, [151] = 1, [152] = 30, [153] = 49,
    [154] = 3, [155] = 17, [156] = 9,
}
local accents = {[32] = 3, [33] = 5, [34] = 6, [36] = 12, [37] = 8, [38] = 11, [40] = 6,
                 [42] = 10, [43] = 8, [45] = 10, [46] = 9, [47] = 2,
                 [149] = 52, [150] = 39, [151] = 47, [152] = 26, [153] = 81, [154] = 9,
                 [155] = 54, [156] = 82, [157] = 31}

local function outfit(body, cut)
    local look = Look.neutral()
    look.body, look.bottom, look.socks, look.shoes = body, 2, 4, 4
    look.shoeCut, look.shoeColor = cut, palette[cut - 1] or (cut % 15 + 2)
    look.shoeAccent = accents[cut] or (cut % 3 == 0 and 7 or 2)
    return look
end

-- Exercise real exported meshes, ankle seams, stocking layers and the shape cache.
local function check(look, bare)
    local restored = Look.decode(Look.encode(look))
    assert(restored.shoeCut == look.shoeCut and restored.shoePattern == look.shoePattern)
    local _, parts = Wardrobe.fit(restored)
    local pair, stockings, printed = nil, 0, false
    for _, part in ipairs(parts) do
        if part.kind == 18 then
            assert(not pair and not part.transparent and part.variant % 256 == look.shoeCut)
            assert(math.floor(part.variant / 1024) == (look.shoeCut == 257 and look.shoePattern - 1 or 0))
            assert(part.color == Fabrics.palette[look.shoeColor] and part.accent == Fabrics.palette[look.shoeAccent])
            pair = part.mesh
        elseif part.kind == 16 then stockings = stockings + 1
        elseif part.kind == 15 and part.variant == 8192 + look.socksPrint then printed = true end
    end
    assert(pair and pair ~= bare and parts.sole)
    if look.stockings ~= 1 then assert(stockings == (look.bottom == 2 and 2 or 1)) end
    if look.socksPrint > 1 then assert(printed) end
    return pair
end

-- Material changes reuse one open pair and its foot mesh on each body.
local function boardwalk()
    local pairs = {}
    Studio.sheet(renderer, "schuhmuster-193", 4, 2, function(p, i)
        local body, pattern = i <= 4 and 1 or 2, (i - 1) % 4 + 1
        local look = outfit(body, 257)
        look.shoeColor, look.shoeAccent, look.shoePattern = 40, 46, pattern
        local pair = check(look)
        assert(not pairs[body] or pair == pairs[body])
        pairs[body] = pair
        p.id, p.yaw, p.tilt, p.state.look = 1, 0.71, -0.32, Look.encode(look)
        return body == 1 and 2.85 or 2.65, body == 1 and 0.205 or 0.19, 3
    end)
end

local function catalog(body, start, columns, rows)
    local function pose(p, index)
        local cut = start + index
        local look = outfit(body, cut)
        local scale = Stature.scale(body, look.height)
        p.yaw, p.id, p.state.look = body == 1 and 0.81 or -1.16, 1, Look.encode(look)
        local height = cut >= 32 and 0.39 or 0.51
        if cut == 40 or cut >= 83 and cut <= 97 then height = 0.51 end
        if cut >= 12 and cut <= 20 or cut == 41 or cut >= 48 and cut <= 57 then height = 0.63 end
        height = height * scale
        p.center = -math.sin(p.yaw) * 0.088 * scale / (height * rows)
        return rows * height / 0.462 + 0.09, height * 0.285, 0
    end
    local function label(i, x, y, w, h)
        Panel.label(font, Footwear.names[start + i], x, y + h/2 - 22, 18, 0xfff9ee, w - 24, "center")
    end
    local name = ("schuhregal-%d-%d"):format(body, start + 1)
    Studio.sheet(renderer, name, columns, rows, pose, label)
end

-- Look across the open heels, then follow a step and inspect the same shafts inside three hems.
local function extra(body)
    catalog(body, 31, 4, 4)
    Studio.sheet(renderer, "absaetze-" .. body, 3, 2, function(p, i)
        local look = outfit(body, 41 + i)
        p.yaw, p.id, p.state.look = body == 1 and 0.48 or -1.32, 1, Look.encode(look)
        p.center = -math.sin(p.yaw) * 0.088 / 0.85
        return body == 1 and 2.45 or 1.99, 0.14, 0
    end)
    Studio.sheet(renderer, "schuhschritte-" .. body, 4, 4, function(p, i)
        local look = outfit(body, 31 + i)
        look.stockings, look.stockingsColor, look.stockingsWeave, look.stockingsCuff = 15, 3, 2, 11
        p.speed, p.lead, p.yaw = 1.55, body == 1 and 70 or 80, 1.21
        p.id, p.state.look = 1, Look.encode(look)
        return body == 1 and 6.5 or 5.95, 0.235, 1.5
    end)
    local cuts, trousers = {39, 40, 41, 45, 46}, {5, 12, 22}
    Studio.sheet(renderer, "schuhsaum-" .. body, 5, 3, function(p, i)
        local look = outfit(body, cuts[(i - 1) % 5 + 1])
        look.bottom, look.bottomColor = trousers[math.ceil(i / 5)], 12
        look.shoeColor, look.shoeAccent, look.socks, look.socksPrint = 8, 7, 2, 12
        p.yaw, p.id, p.state.look = body == 1 and -1.17 or 0.93, 1, Look.encode(look)
        p.center = -math.sin(p.yaw) * 0.088 / 1.58
        return 3.42, 0.135, 0
    end)
end

boardwalk()
for body = 1, 2 do
    for cut = 2, #Footwear.names do
        local look = outfit(body, cut)
        local original = check(look)
        look.shoeColor, look.shoeAccent = 1, 7
        look.shoePattern = 4
        assert(check(look) == original)
        look.stockings, look.stockingsWeave = 9, 2
        assert(check(look) == original)
        look.bottom = 5
        check(look, original)
        look.stockings, look.socks = 1, 2
        check(look, original)
        look.socksPrint = 12
        check(look, original)
    end
    catalog(body, 1, 5, 3)
    catalog(body, 16, 5, 3)
    extra(body)
    catalog(body, 47, 5, 2)
    catalog(body, 67, 5, 3)
    catalog(body, 82, 5, 3)
    catalog(body, 97, 6, 3)
    catalog(body, 148, 3, 3)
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
print("PASS footwear | " .. (#Footwear.names - 1) .. " pairs on both rigs, colour changes, bare ankles, socks, stockings and trousers")
