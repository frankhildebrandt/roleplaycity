-- Show the two Corvane series together, in catalogue order and with their saved finishes.
local Corvane = require("games.linden.character.corvane")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1980, 1440, "Underboob", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

local function dress(look, slot, cut)
    local row = Corvane.cuts[slot][cut]
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, row.color, row.print
end

local function model(top, bra)
    local look = Look.neutral()
    look.body, look.skin, look.hair, look.bust = 2, 2, 9, 5
    look.outfit, look.trousers, look.socks, look.shoes = 8, 1, 4, 4
    look.bra, look.briefs = 17, 5
    if top then dress(look, "top", top) end
    if bra then dress(look, "bra", bra) end
    return look
end

-- At maximum volume, separation and lift the exposed cup must still cover the skin.
Studio.sheet(renderer, "shirt-lift", 4, 3, function(p, i)
    local look = model()
    look.build, look.fitness, look.bust, look.chest, look.fullness = 2, 7, 9, 9, 1
    look.bra, look.braColor, look.braPrint = 10, 21, 2
    look.trousers, look.bottom, look.briefs, look.armSize = 8, 8, 28, 4
    look.bustL, look.bustR, look.liftL, look.liftR, look.bustGap, look.cleavage = 5, 5, 5, 5, 5, 1
    look.top = ({1, 7, 8, 227})[(i - 1) % 4 + 1]
    p.id, p.yaw, p.state.look = 1, ({0, 0.65, -0.65})[math.ceil(i / 4)], Look.encode(look)
    return 2.45, 1.24, 0
end)

-- The band should run continuously through an open back and below a short hem.
Studio.sheet(renderer, "shirt-back", 4, 4, function(p, i)
    local look = model()
    look.build, look.fitness, look.bust, look.chest, look.fullness = 2, 7, 9, 9, 1
    look.bra, look.braColor, look.braPrint, look.bustGap = 10, 21, 2, 1.4375
    look.top = ({1, 227, 8, 2})[(i - 1) % 4 + 1]
    p.id, p.yaw, p.state.look = 1, ({math.pi, 2.45, 0, 0.9})[math.ceil(i / 4)], Look.encode(look)
    return 3.25, 1.28, 0
end)

-- Compare the same neckline and straps at several angles.
Studio.sheet(renderer, "shirt-composition", 4, 4, function(p, i)
    local look = model()
    look.build, look.fitness, look.bust, look.chest, look.fullness = 2, 7, 9, 9, 1
    look.bra, look.braColor, look.braPrint, look.bustGap = 10, 21, 2, 1.4375
    local row = math.ceil(i / 4)
    local cuts = row == 1 and {1, 2, 108, 57} or {1, 22, 42, 20}
    look.top, look.topCloth = cuts[(i - 1) % 4 + 1], ({1, 1, 3, 6})[row]
    p.id, p.yaw, p.state.look = 1, row <= 2 and 0 or 0.94, Look.encode(look)
    return 3.25, 1.28, 0
end)

-- Keep the same support and pose when switching between ordinary shirts.
Studio.sheet(renderer, "shirt-profile", 5, 4, function(p, i)
    local look = model(nil, 181)
    look.build, look.bust, look.neck = 2, 9, 8
    if i > 10 then look.bra = 10 end
    look.coat, look.top = 1, ({1, 20, 21, 22, 35})[(i - 1) % 5 + 1]
    p.id, p.yaw, p.state.look = 1, ({-1.57, -0.75, 0, 1.57})[math.ceil(i / 5)], Look.encode(look)
    return 3.25, 1.21, 0
end)

-- Check both armholes and the back seam in motion, including the edge of the exposed band.
Studio.sheet(renderer, "bustier-back", 5, 4, function(p, i)
    local look = model(255, 181)
    local row = math.ceil(i / 5)
    look.bust, look.build, look.fullness = 8, 1, 1
    if row == 3 then look.build, look.fullness = 7, 7 end
    if row == 4 then look.bra = 5 end
    if row == 2 then p.speed, p.lead, p.state.walk = 3.2, 60, 1 end
    p.id, p.yaw, p.state.look = 1, ({math.pi, 2.45, -2.45, 0.96, -0.96})[(i - 1) % 5 + 1], Look.encode(look)
    return 3.25, 1.21, 0
end)

-- The same waistcoat bustier must remain visible below the hem, with and without a jacket.
Studio.sheet(renderer, "bustier-layers", 5, 4, function(p, i)
    local look = model(255, 181)
    local row = math.ceil(i / 5)
    look.coat, look.coatColor, look.coatPrint = ({1, 80, 32, 80})[row], 87, 52
    look.coatClosure = row == 4 and 2 or 1
    look.bust, look.build, look.fullness = 8, 1, 1
    look.trousers, look.lower, look.briefs = 8, 5, 28
    p.id, p.yaw, p.state.look = 1, ({0, 0.4, 0.85, 1.35, -0.85})[(i - 1) % 5 + 1], Look.encode(look)
    return 3.25, 1.21, 0
end)

-- Check the space at the open placket from both sides with different inner layers.
Studio.sheet(renderer, "western-fit", 5, 4, function(p, i)
    local row = math.ceil(i / 5)
    local look = model(row == 4 and 255 or nil)
    look.coat, look.coatColor, look.coatPrint, look.coatClosure = 32, 87, 52, 1
    look.bust, look.build, look.fullness = 8, 1, 1
    if row == 2 then look.vest = 13 end
    if row >= 3 then look.bra = 5 end
    p.id, p.yaw, p.state.look = 1, ({0, 0.85, 1.08, 1.45, -1.08})[(i - 1) % 5 + 1], Look.encode(look)
    return 3.25, 1.21, 0
end)

Studio.sheet(renderer, "underboob-tops-front", 5, 4, function(p, i)
    p.id, p.yaw = 1, i % 2 == 0 and 0.24 or -0.18
    p.state.look = Look.encode(model(249 + i))
    return 3.9, 1.16, 0
end)

local heroes = {255, 256, 258, 259, 263, 264}
local views = {0.42, -1.18, math.pi}
Studio.sheet(renderer, "underboob-tops-angles", #heroes, #views, function(p, i)
    p.id, p.yaw = 1, views[math.ceil(i / #heroes)]
    p.state.look = Look.encode(model(heroes[(i - 1) % #heroes + 1]))
    return 3.55, 1.16, 0
end)

-- The last tile of each half shows the two window cuts layered together.
Studio.sheet(renderer, "underboob-bras-front", 7, 4, function(p, i)
    local id = (i - 1) % 14
    local look = id == 13 and model(258, 391) or model(nil, 388 + id)
    look.trousers, look.briefsColor = 8, look.braColor
    p.id, p.yaw = 1, i > 14 and math.pi or 0.16 * (-1) ^ id
    p.state.look = Look.encode(look)
    return 4.65, 1.17, 0
end)

-- Compare layers, extreme builds, seated poses and the second rig.
local samples = {
    {250}, {255}, {255, 389}, {258, 392}, {263}, {263, 388},
    {264}, {256}, {255}, {259}, {260}, {259},
}
local angles = {0.25, 0.25, 0.25, -0.22, 0.55, 0.35, -0.30, 0.35, -0.45, 0.38, 0.28, -0.28}
Studio.sheet(renderer, "underboob-compare", 4, 3, function(p, i)
    local look = model(unpack(samples[i]))
    if i == 7 then look.build, look.fitness, look.bust = 1, 7, 7 end
    if i == 8 then look.build, look.fitness, look.bust = 9, 1, 7 end
    if i > 10 then look.body, look.hair = 1, 1 end
    p.id, p.yaw = 1, angles[i]
    p.state.look, p.state.sitting = Look.encode(look), i == 9 or i == 10
    if p.state.sitting then
        local scale = Stature.scale(2, look.height)
        return 4.3, 1.12 - Stature.seatDrop(2, scale) * scale, 1.75
    end
    return 3.55, look.body == 1 and 1.26 or 1.15, 0
end)

-- Compare the same cut with natural support, an underwire, push-up and a tightly gathered cup in motion.
local cuts = {251, 254, 257, 263, 266}
local fits = {{17, 1, 1}, {5, 1, 1}, {5, 6, 5}, {5, 8, 7}}
Studio.sheet(renderer, "underboob-support", #cuts, #fits, function(p, i)
    local row = math.ceil(i / #cuts)
    local look = model(cuts[(i - 1) % #cuts + 1])
    look.bra, look.braLift, look.braGather = unpack(fits[row])
    look.bust = 7
    p.id, p.yaw, p.state.look = 1, 0.42, Look.encode(look)
    if row == 4 then p.speed, p.lead, p.state.walk = 5.8, 73, 1 end
    return 3.9, 1.16, 0
end)

-- Compare the original halter and its open lace version at the same size and viewing angles.
Studio.sheet(renderer, "halter-lace", 5, 3, function(p, i)
    local look = model(279)
    look.bust, look.neck, look.topColor = 8, 8, 48
    if i > 5 then look.topCloth, look.topSheer = 20, 7 end
    if i > 10 then look.bra = 5 end
    p.id, p.yaw, p.state.look = 1, -((i - 1) % 5) * 0.39, Look.encode(look)
    return 3.5, 1.24, 0
end)

-- Follow the front edges of the Klint jacket over skin, structured cups and an open hem.
Studio.sheet(renderer, "underboob-jacket", 5, 4, function(p, i)
    local row = math.ceil(i / 5)
    local look = model(row == 4 and 252 or nil)
    look.coat, look.coatColor, look.coatPrint = 165, 87, 52
    look.bust, look.bra = 8, row == 2 and 5 or row == 3 and 113 or 17
    look.coatClosure = i % 5 == 0 and 2 or 1
    p.id, p.yaw, p.state.look = 1, i % 5 == 0 and (row - 1) * 0.5 or ((i - 1) % 5) * 0.45, Look.encode(look)
    return 3.6, 1.18, 0
end)

-- Keep the same pose and lighting when changing the bra at the collarbones.
Studio.sheet(renderer, "collarbones", 2, 1, function(p, i)
    local look = model(nil)
    look.bust, look.build, look.fullness, look.bra = 8, 1, 1, i == 1 and 17 or 5
    p.id, p.yaw, p.state.look = 1, 0, Look.encode(look)
    return 3.2, 1.38, 0
end)

assert(not window.visible())
print("PASS underboob graphics | 20 tops, 13 bras, angles, layers, morphs, sitting and both rigs")
