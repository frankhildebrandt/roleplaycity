local Clothing = require("games.linden.character.clothing")
local Fabrics = require("games.linden.character.fabrics")
local Ink = require("games.linden.tattoos.codec")
local Look = require("games.linden.character.look")
local Stockings = require("games.linden.character.stockings")
local Wardrobe = require("games.linden.character.wardrobe")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1680, 1000, "Rollenmode", true)
assert(not window.visible())
if window.renderSize() > 1800 then window.resize(840, 500) end
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local brands = {"Deichfaden", "Krachgarn", "Taktstrom"}
local colors = {27, 3, 14}

-- Keep both adult rigs fully dressed, including when framing the feet alone.
local function dressed(body, line)
    local look = Look.neutral()
    look.body, look.age, look.skin, look.hair = body, 2, body == 1 and 2 or 4, body == 1 and 1 or 5
    look.outfit, look.trousers, look.socks, look.shoes = 8, 8, 4, 4
    look.bra, look.briefs, look.stockings = 23 + line, 18 + line, 23 + line
    look.braColor, look.briefsColor, look.stockingsColor = colors[line], colors[line], colors[line]
    return look
end

local function fit(look)
    assert(look.bra >= 24 and look.briefs >= 19)
    local code = Look.encode(look)
    local _, parts = Wardrobe.fit(Look.decode(code))
    local fabric, stockings, socks = 0, 0, 0
    for _, part in ipairs(parts) do
        if part.kind == 15 or part.kind == 16 then
            assert(part.mesh and part.texture and not part.transparent)
            if part.kind == 16 then
                stockings = stockings + 1
            elseif part.variant >= 131072 then
                socks = socks + 1
                local knit = (look.socks - 4) * 131072 + (look.body - 1) * 32768
                assert(part.variant == knit + 8192 + look.socksPrint)
                if look.socksColor > 1 then assert(part.color == Fabrics.custom[look.socksColor]) end
            else
                fabric = fabric + 1
            end
        end
    end
    assert(fabric == 2 and socks == (look.socks > 4 and 1 or 0))
    assert(stockings == (look.stockings == 1 and 0 or 2 - socks))
    return code
end

-- Exercise bare feet, covered ankles, boot shafts and open footwear with the highest print bits.
for body = 1, 2 do
    local look = dressed(body, 3)
    look.socksPrint, look.socksColor = 128, Look.limits.socksColor
    look.braPrint, look.briefsPrint, look.stockingsPrint = 93, 112, 128
    for pair = 5, 8 do
        look.socks = pair
        for _, cut in ipairs({1, 7, 12, 21, 41, Look.limits.shoeCut}) do
            look.shoeCut = cut
            fit(look)
        end
    end
end

-- Each pair of columns keeps the same garments and camera on the two different rigs.
local function collection(name, setup)
    Studio.sheet(renderer, "rollenmode-" .. name, 6, 1, function(p, i)
        local body, line = (i - 1) % 2 + 1, math.ceil(i / 2)
        local look = dressed(body, line)
        p.id, p.yaw = 1, body == 1 and 0.22 or -0.22
        setup(p, look, line)
        p.state.look = fit(look)
        return 4.75, body == 1 and 0.865 or 0.81, 1.75
    end, function(i, x, y, w, h)
        Panel.label(font, brands[math.ceil(i / 2)], x, y + h * 0.46, h * 0.020, 0xfff9ee, w - 12, "center")
    end)
end

collection("schichten", function() end)
collection("ruecken", function(p) p.yaw = p.yaw + math.pi end)

-- Inspect the moving knee and shoulder on the extreme builds, then the heel when seated.
Studio.sheet(renderer, "rollenmode-bewegung", 3, 2, function(p, i)
    local body, line = math.ceil(i / 3), (i - 1) % 3 + 1
    local look = dressed(body, line)
    look.build, look.fitness = body == 1 and 9 or 1, body == 1 and 1 or 7
    look.socks, look.shoeCut = line + 4, ({13, 5, 2})[line]
    p.id, p.state.look = 1, fit(look)
    if line == 3 then
        p.yaw, p.center, p.state.sitting = 1.03, -0.035, true
        return 7.15, body == 1 and 0.665 or 0.635, 1.75
    end
    p.yaw, p.speed, p.lead = line == 1 and 0.95 or -0.85, line == 1 and 1.55 or 5.8, 39
    return 8.95, body == 1 and 0.90 or 0.85, 1.75
end)

local designs = {}
for i, region in ipairs(Ink.regions) do
    if region.name:match("^Schienbein") or region.name:match("^Fußrücken") then designs[i] = Ink.default() end
end
local ink = assert(Ink.encode(designs))

-- Use identical light, pose and frame within each row so the pixel checks can compare swatches.
local function legs(name, socks, mode)
    local columns = socks and 4 or 3
    local function caption(i, x, y, w, h)
        local n = (i - 1) % columns + 1
        local label = socks and Clothing.labels.socks[4 + n] or Stockings.names[23 + n]
        Panel.label(font, label, x, y + h * 0.44, h * 0.037, 0xfff9ee, w - 14, "center")
    end
    Studio.sheet(renderer, "rollenmode-" .. name, columns, 2, function(p, i)
        local body, n = math.ceil(i / columns), (i - 1) % columns + 1
        if mode == "swap" then n = n % columns + 1 end
        local look = dressed(body, 2)
        look.stockings, look.socks = socks and 1 or 23 + n, socks and 4 + n or 4
        look.stockingsColor = mode and 1 or colors[n] or 1
        look.socksColor = mode and 2 or 1
        if mode == "ink" then look.stockingsWeave, p.ink = 3, ink end
        p.id, p.yaw, p.state.look = 1, socks and 0.69 or 0.21, fit(look)
        if socks then
            p.center = -0.054
            return 2.35, 0.117, 0
        end
        return 3.91, body == 1 and 0.315 or 0.29, 0
    end, not mode and caption or nil)
end

legs("struempfe", false)
legs("socken", true)
legs("struempfe-uni", false, "plain")
legs("struempfe-tausch", false, "swap")
legs("struempfe-dicht", false, "ink")
legs("socken-uni", true, "plain")
legs("socken-tausch", true, "swap")
require("tests.shifts_gallery")(renderer, dressed)
assert(not window.visible())
print("PASS shifts | both adult rigs, front and back, three opaque knits and four pairs of socks")
