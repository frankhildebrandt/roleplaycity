local Look = require("games.linden.character.look")
local Fabrics = require("games.linden.character.fabrics")
local Stockings = require("games.linden.character.stockings")
local Wardrobe = require("games.linden.character.wardrobe")
local Ink = require("games.linden.tattoos.codec")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1560, 900, "Strümpfe", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold

local examples = {[3] = 2, [6] = 4, [10] = 6, [11] = 7, [12] = 8, [13] = 9}
local function outfit(body, cut, color, pattern, weave)
    local look = Look.neutral()
    look.body, look.skin = body, body == 1 and 2 or 5
    look.outfit, look.trousers, look.lower = 4, 8, 4
    look.stockings, look.stockingsColor, look.stockingsPrint = cut, color, pattern
    look.stockingsWeave, look.stockingsCuff = weave or 1, examples[cut] or 1
    return look
end

-- Exercise real meshes with the old sock selection still present in the saved look.
local function fits(body)
    local look = outfit(body, 13, 3, 4)
    for build = 1, Look.limits.build do
        for fitness = 1, Look.limits.fitness do
            look.build, look.fitness = build, fitness
            look.height, look.socks = build, (build + fitness) % 4 + 1
            look.stockingsWeave = (build + fitness) % #Stockings.weaves + 1
            for _, shoes in ipairs({1, 4}) do
                look.shoes = shoes
                local _, parts = Wardrobe.fit(look)
                local stockings = {}
                for _, part in ipairs(parts) do
                    if part.kind == 16 then stockings[#stockings + 1] = part end
                end
                assert(#stockings == (look.socks == 4 and 2 or 1))
                if stockings[2] then assert(stockings[1].mesh ~= stockings[2].mesh) end
                for _, part in ipairs(stockings) do
                    assert(part.color == parts[1].color and not part.transparent)
                    assert(part.texture == stockings[1].texture and part.variant == stockings[1].variant)
                end
            end
        end
    end
end

local function sheet(name, columns, rows, setup, label)
    local function caption(i, x, y, w, h)
        Panel.label(font, label(i), x, y + h/2 - 18, 17, 0xfff9ee, w - 24, "center")
    end
    Studio.sheet(renderer, "stockings-" .. name, columns, rows, function(p, i)
        p.id, p.yaw = 1, 0.14
        local look, distance, height = setup(p, i)
        p.state.look = Look.encode(look)
        return distance or 4.12, height or 0.42, 0
    end, label and caption)
end

local function length(i)
    return Stockings.names[Stockings.order[i + 1]]
end

local function finish(i)
    return Stockings.cuffs[i]
end

-- The sixth cut bit must survive the profile and reach the shader on both sides of the ankle.
local function motif(look)
    local restored = Look.decode(Look.encode(look))
    assert(restored.stockings == look.stockings and restored.stockingsWeave == look.stockingsWeave)
    local _, parts = Wardrobe.fit(restored)
    local fields = 1048576 + look.stockings - 33 + (look.body - 1) * 512 + (look.stockingsWeave - 1) * 1024
    local count = 0
    for _, part in ipairs(parts) do
        if part.kind == 16 then
            assert(part.variant == -64 * fields and part.accent == Fabrics.palette[3])
            assert(part.color == parts[1].color and not part.transparent)
            count = count + 1
        end
    end
    assert(count == 2)
end

for body = 1, 2 do
    fits(body)
    sheet("overknees-" .. body, 2, 2, function(p, i)
        local cut = i <= 2 and 36 or 37
        local look = outfit(body, cut, 3, 1, cut == 36 and 6 or 1)
        look.briefs, look.socks, look.shoes = 6, 4, 4
        motif(look)
        p.yaw = i % 2 == 1 and 0 or 0.97
        return look, 2.45, body == 1 and 0.637 or 0.575
    end)
    sheet("cuts-" .. body, 5, 4, function(p, i)
        local look = outfit(body, Stockings.order[i + 1], 1, 1)
        look.briefs, look.socks, look.shoes, look.stockingsCuff = 6, 4, 4, 4
        return look, 8.95, 0.38
    end, length)
    sheet("cuffs-" .. body, 4, 4, function(p, i)
        local look = outfit(body, 11, 3, 1, 2)
        look.briefs, look.stockingsCuff = 6, i
        return look, 2.45, body == 1 and 0.66 or 0.593
    end, finish)
    sheet("ankle-" .. body, 4, 4, function(p, i)
        local look = outfit(body, 2, 1, 1, 2)
        look.stockingsCuff, look.shoes = i, 4
        p.yaw = 0.61
        return look, 3.04, body == 1 and 0.114 or 0.104
    end, finish)
    for page = 1, 4 do
        sheet("yarn-" .. body .. "-" .. page, 6, 2, function(p, i)
            local pattern = 16 + (page - 1) * 12 + i
            local look = outfit(body, 11, 3, pattern)
            look.stockingsCuff, look.briefs, look.shoes = 5, 6, 4
            assert(Look.decode(Look.encode(look)).stockingsPrint == pattern)
            return look, 3.05, body == 1 and 0.53 or 0.472
        end)
    end
    sheet("prints-" .. body, 6, 2, function(p, pattern)
        p.yaw = pattern == 5 and 1.06 or 0.12
        return outfit(body, 9, 1, pattern)
    end)
    sheet("welts-" .. body, 3, 2, function(p, i)
        p.yaw = i <= 3 and 0.02 or 2.98
        local look = outfit(body, 10 + (i - 1) % 3, i <= 3 and 3 or 9, 1)
        return look, 2.1, body == 1 and 0.62 or 0.558
    end)
end

sheet("goth", 4, 2, function(p, i)
    local pattern = 13 + (i - 1) % 4
    return outfit(i <= 4 and 1 or 2, 11, 3, pattern, i <= 4 and 1 or 3), 3.85, 0.391
end)
sheet("weaves", 6, 2, function(p, i)
    local look = outfit(i <= 6 and 1 or 2, 9, 3, 1, (i - 1) % 6 + 1)
    look.skin = i <= 6 and 2 or 4
    return look
end)

-- Change only the ink and the stocking layer between comparison pairs.
local designs = {}
for i, region in ipairs(Ink.regions) do
    if region.name:match("^Oberschenkel") or region.name:match("^Schienbein") or region.name:match("^Fußrücken") then
        designs[i] = Ink.default()
    end
end
local ink = assert(Ink.encode(designs))
for _, layer in ipairs({"reference", "worn", "sheer", "high"}) do
    for _, tattoo in ipairs({false, true}) do
        local name = layer .. (tattoo and "-ink" or "")
        sheet(name, 4, 2, function(p, i)
            p.ink = tattoo and ink or nil
            local j, body = (i - 1) % 4 + 1, i <= 4 and 1 or 2
            if layer == "high" then
                local cut = j == 1 and 10 or 13
                return outfit(body, cut, 3, j == 4 and 16 or 1, ({1, 1, 5, 3})[j]), 3.94, 0.407
            end
            local cut = layer == "reference" and 1 or layer == "sheer" and 10 or ({3, 6, 10, 12})[j]
            local look = outfit(body, cut, 1, 1, layer == "sheer" and j + 1 or 1)
            if layer == "worn" and j == 3 then look.stockingsCuff = 7 end
            look.socks, look.shoes = 4, 4
            return look
        end)
    end
end
assert(not window.visible())
print("PASS stockings | 126 shapes, 20 lengths, two overknee motifs, 16 cuffs, prints, weaves and tattoo references")
