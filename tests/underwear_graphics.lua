if arg[3] == "shifts" then return require("tests.shifts_graphics") end

local Fabrics = require("games.linden.character.fabrics")
local Ink = require("games.linden.tattoos.codec")
local Look = require("games.linden.character.look")
local Pieces = require("games.linden.character.separates")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Underwear = require("games.linden.character.underwear")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1560, 1050, "Wäsche", true)
assert(not window.visible())
if window.renderSize() > 1700 then window.resize(780, 525) end
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local dyes = {1, 8, 9, 14, 11, 12, 4, 2, 6, 16, 3, 10}
assert(#Underwear.bras >= 112 and #Underwear.briefs >= 132)

local designs = {}
for i = 11, 24 do
    local ink = Ink.default()
    ink.motif, ink.dye, ink.size = 12, 1, 5
    designs[i] = ink
end
local studioInk = Ink.encode(designs)
local angles = {0, 0.62, -1.31, math.pi}

-- The bow of a halter hangs free as its own part, as long as nothing is worn over it.
local function bow(look)
    return (look.bra == 11 or look.bra == 21) and look.top == 1 and look.vest == 1 and look.jacket == 1 and look.coat == 1
end

-- Check the actual GPU parts before drawing a complete, dressed figure.
local function fitted(look)
    assert(look.bra ~= 17, "The mannequin belongs in the geometry tests only")
    local code = Look.encode(look)
    local restored = Look.decode(code)
    assert(restored.bra == look.bra and restored.briefs == look.briefs)
    local _, parts = Wardrobe.fit(restored)
    local expected = {}
    look = Pieces.view(restored)
    if look.top > 1 then expected[1] = "top" end
    if look.vest > 1 then expected[#expected + 1] = "vest" end
    if look.bra > 1 and look.outfit == 8 then expected[#expected + 1] = "bra" end
    local tied = expected[#expected] == "bra" and bow(look)
    if tied then expected[#expected + 1] = "bra" end
    if look.briefs > 1 and look.trousers == 8 then expected[#expected + 1] = "briefs" end
    if look.jacket > 1 then expected[#expected + 1] = "jacket" end
    if look.coat > 1 then expected[#expected + 1] = "coat" end
    local count = 0
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            count = count + 1
            local slot = assert(expected[count])
            assert(part.mesh and part.texture and not part.transparent)
            assert(part.color == Fabrics.palette[look[slot .. "Color"]])
            assert((part.variant - 1) % 128 + 1 == look[slot .. "Print"])
            if slot == "briefs" or (count == 1 and slot ~= "coat" and slot ~= "jacket") then
                local skin = parts[tied and count == 1 and i + 2 or i + 1]
                assert(skin.mesh and skin.kind == 1 and skin.color == parts[1].color and not skin.transparent)
            end
        end
    end
    assert(count == #expected)
    return code
end

-- Reproduce the narrow athletic editor figure in both denim patterns and the original shorts.
local function jeans(body)
    local cuts = {1, 2, 8, 2}
    Studio.sheet(renderer, "underwear-jeans-" .. body, 4, #cuts, function(p, i)
        local look = Look.neutral()
        look.body, look.height, look.build, look.fitness = body, 9, 1, 7
        look.chest, look.bust, look.neckline = 5, 7, 1
        look.outfit, look.trousers, look.jacket, look.pants = 8, cuts[math.ceil(i / 4)], 1, 2
        look.bra, look.braColor, look.braPrint = 15, 5, 12
        p.yaw, p.state.sitting = angles[(i - 1) % 4 + 1], i > 12
        p.state.look = fitted(look)
        local scale = Stature.scale(body, look.height)
        local target = body == 1 and 1.05 or 0.96
        if p.state.sitting then target = target - Stature.seatDrop(body, scale) end
        return 5.2 * scale, target * scale, 1.75
    end)
end

local function sheet(body, name, setup)
    Studio.sheet(renderer, "underwear-" .. name .. "-" .. body, 4, 3, function(p, i)
        local look = Look.neutral()
        look.body, look.skin, look.hair = body, (i - 1) % 6 + 1, 9
        look.outfit, look.trousers, look.socks, look.shoes = 8, 8, 4, 4
        look.bra, look.briefs = i + 1, i + 1
        look.braColor, look.briefsColor, look.braPrint, look.briefsPrint = dyes[i], dyes[i], 1, 1
        p.yaw = 0
        setup(p, look, i)
        p.state.look = fitted(look)
        if p.state.sitting then return 6.7, 0.78, 1.75 end
        if p.speed > 0 then return 8.6, 0.94, 1.75 end
        return 6.9, body == 1 and 1.132 or 1.045, 1.75
    end)
end

-- Show the same cut, colour and shape on both sides, then test it in motion and under a separate.
local function collection(body)
    local function outfit(look, i)
        local cut = math.floor((i - 1) / 2)
        look.bra, look.briefs, look.skin = 18 + cut, 14 + cut % 5, 2
        look.braColor, look.briefsColor = dyes[cut + 1], dyes[cut + 1]
    end
    sheet(body, "cuts", function(p, look, i)
        outfit(look, i)
        p.yaw = i % 2 == 1 and 0 or math.pi
        if look.bra == 18 then p.ink = studioInk end
    end)
    sheet(body, "fits", function(p, look, i)
        outfit(look, i)
        look.braPrint, look.briefsPrint = i + 3, i + 6
        if i % 2 == 1 then
            p.yaw, p.speed, p.distance = -1.02, 5.8, 0.41 * i
            look.build, look.fitness = 1, 7
        else
            p.yaw, p.state.sitting = 0.66, true
            look.build, look.fitness = 9, 1
        end
    end)
    sheet(body, "layers", function(p, look, i)
        outfit(look, i)
        p.yaw = i % 2 == 1 and -0.3 or 0.29
        if i % 2 == 1 then look.top = 24 else look.vest, look.jacket = 6, 2 end
    end)
    sheet(body, "shapes", function(p, look, i)
        outfit(look, i)
        local broad = i % 2 == 1
        look.build, look.fitness = broad and 9 or 1, broad and 1 or 7
        look.chest, look.bust, look.neckline = broad and 7 or 1, 7, 5
        look.hipWidth, look.thighSize, look.fullness = broad and 9 or 1, 9, broad and 9 or 1
        p.yaw = broad and 0.51 or -2.69
    end)
end

for body = 1, 2 do
    jeans(body)
    sheet(body, "front", function() end)
    sheet(body, "studio", function(p, look, i)
        local column = (i - 1) % 4 + 1
        look.bra, look.briefs, p.yaw = 14 + math.floor((i - 1) / 4), 5, angles[column]
        if look.bra == 14 then p.ink = studioInk end
        if column == 2 then look.build, look.fitness = 9, 7 end
        if column == 3 then look.build, look.fitness = 1, 1 end
    end)
    sheet(body, "back", function(p, look)
        p.yaw, look.build, look.fitness = math.pi, 9, 7
    end)
    sheet(body, "prints", function(p, look, i)
        p.yaw, look.briefs, look.briefsColor = -0.31, 14 - i, dyes[13 - i]
        look.braPrint, look.briefsPrint = i, 13 - i
    end)
    sheet(body, "trousers", function(p, look, i)
        p.yaw, look.trousers, look.briefs = 3.03, (i - 1) % 8 + 1, 1
    end)
    sheet(body, "shirts", function(p, look, i)
        p.yaw, look.outfit, look.bra = 0.23, (i - 1) % 8 + 1, 1
        if i > 9 then look.jacket = i - 8 end
    end)
    sheet(body, "run", function(p, look, i)
        p.yaw, p.speed, p.distance, p.state.wave = 0.57, 5.8, 0.47 * i, 1.3
        look.build, look.fitness = 1, 7
    end)
    sheet(body, "seat", function(p, look)
        p.yaw, p.state.sitting, look.build, look.fitness = -0.52, true, 9, 1
    end)
end
for body = 1, 2 do collection(body) end
assert(not window.visible())
print("PASS underwear | both rigs, 21 tops, 17 bottoms, studio ink, prints, layers, trousers, run and seat")
