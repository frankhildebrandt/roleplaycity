local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1980, 1260, "Underboob", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

local dyes = {1, 2, 14, 11, 1, 8, 1, 1, 12, 1, 9, 14, 2, 1, 8}

local function femaleLook()
    local look = Look.neutral()
    look.body, look.skin, look.hair = 2, 2, 9
    look.outfit, look.trousers, look.socks, look.shoes = 8, 1, 4, 4
    look.bra = 17
    look.bust = 5
    return look
end

-- 1. All 15 underboob tops on female rig, "Ohne BH" (bra = 17), close-up front / slight 3/4.
Studio.sheet(renderer, "underboob-tops-front", 5, 3, function(p, i)
    local look = femaleLook()
    look.top, look.topColor, look.topPrint = 229 + i, dyes[i], 1
    p.yaw, p.id = (i % 2 == 0) and 0.24 or -0.18, 1
    p.state.look = Look.encode(look)
    return 3.45, 1.16, 0
end)

-- 2. Hero tops from 3/4, side, and back views (checking underboob curve, sweatshirt hang, nape bows).
local heroes = {230, 231, 233, 234, 238, 239}
local views = {0.42, -1.18, math.pi}
Studio.sheet(renderer, "underboob-tops-angles", 6, 3, function(p, i)
    local col = (i - 1) % 6 + 1
    local row = math.floor((i - 1) / 6) + 1
    local look = femaleLook()
    look.top, look.topColor, look.topPrint = heroes[col], dyes[heroes[col] - 229], 1
    p.yaw, p.id = views[row], 1
    p.state.look = Look.encode(look)
    return 3.55, 1.16, 0
end)

-- 3. All 8 underboob bras on female rig, front (top row) and back (bottom row, showing nape bows).
local braDyes = {1, 9, 11, 14, 1, 1, 8, 12}
Studio.sheet(renderer, "underboob-bras-front", 4, 4, function(p, i)
    local idx = (i - 1) % 8 + 1
    local back = i > 8
    local look = femaleLook()
    look.bra, look.braColor, look.braPrint = 112 + idx, braDyes[idx], 1
    look.briefs, look.briefsColor, look.briefsPrint = 5, braDyes[idx], 1
    look.trousers = 8
    p.yaw, p.id = back and math.pi or 0.16 * (-1) ^ idx, 1
    p.state.look = Look.encode(look)
    return 3.55, 1.15, 0
end)

-- 4. Comparison: "Ohne BH" vs peeking bra, sitting, body morphs, and male rig.
Studio.sheet(renderer, "underboob-compare", 4, 3, function(p, i)
    local look = femaleLook()
    p.id = 1
    if i == 1 then
        -- "Ohne BH" (bra = 17) alone, 3/4 view
        look.trousers, look.briefs, look.briefsColor = 8, 5, 1
        p.yaw = 0.35
    elseif i == 2 then
        -- Top 230 WITHOUT bra ("Ohne BH")
        look.top, look.topColor, look.bra = 230, 1, 17
        p.yaw = 0.25
    elseif i == 3 then
        -- Top 230 WITH contrasting red bra (intentional peeking!)
        look.top, look.topColor, look.bra, look.braColor = 230, 1, 4, 9
        p.yaw = 0.25
    elseif i == 4 then
        -- Top 233 (window halter) WITH contrasting bra peeking through the window
        look.top, look.topColor, look.bra, look.braColor = 233, 11, 12, 2
        p.yaw = -0.22
    elseif i == 5 then
        -- Top 238 (loose sweatshirt) WITHOUT bra, side 3/4
        look.top, look.topColor, look.bra = 238, 12, 17
        p.yaw = 0.55
    elseif i == 6 then
        -- Top 238 (loose sweatshirt) WITH peeking bra
        look.top, look.topColor, look.bra, look.braColor = 238, 12, 5, 1
        p.yaw = 0.35
    elseif i == 7 then
        -- Narrow athletic morph (build=1, fitness=7), top 239 (O-ring collar halter)
        look.top, look.topColor, look.build, look.fitness, look.bust = 239, 1, 1, 7, 7
        p.yaw = -0.30
    elseif i == 8 then
        -- Broad morph (build=9, fitness=1), top 231 (open collared shirt)
        look.top, look.topColor, look.build, look.fitness, look.bust = 231, 2, 9, 1, 7
        p.yaw = 0.35
    elseif i == 9 then
        -- Sitting pose: top 230 without bra
        look.top, look.topColor, look.bra = 230, 1, 17
        p.state.sitting, p.yaw = true, -0.45
        p.state.look = Look.encode(look)
        local scale = Stature.scale(2, look.height)
        return 4.3, 1.12 - Stature.seatDrop(2, scale) * scale, 1.75
    elseif i == 10 then
        -- Sitting pose: top 234 (ladder cutout) without bra
        look.top, look.topColor, look.bra = 234, 1, 17
        p.state.sitting, p.yaw = true, 0.38
        p.state.look = Look.encode(look)
        local scale = Stature.scale(2, look.height)
        return 4.3, 1.12 - Stature.seatDrop(2, scale) * scale, 1.75
    elseif i == 11 then
        -- Male rig: top 235 (raglan crop)
        look.body, look.hair, look.top, look.topColor, look.bra = 1, 1, 235, 8, 17
        p.yaw = 0.28
        p.state.look = Look.encode(look)
        return 3.7, 1.26, 0
    else
        -- Male rig: top 234 (ladder cutout)
        look.body, look.hair, look.top, look.topColor, look.bra = 1, 1, 234, 1, 17
        p.yaw = -0.28
        p.state.look = Look.encode(look)
        return 3.7, 1.26, 0
    end
    p.state.look = Look.encode(look)
    return 3.55, 1.15, 0
end)

assert(not window.visible())
print("PASS underboob graphics | 15 tops, 8 bras, angles, bra-peeking, morphs, sitting and male rig")
