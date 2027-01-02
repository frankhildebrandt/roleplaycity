local Bags = require("games.linden.gear.bags")
local Catalogue = require("games.linden.economy.goods")
local Climbing = require("games.linden.climbing")
local Figure = require("tests.animation_figure")
local Gear = require("games.linden.gear")
local Goods = require("games.linden.gear.goods")
local Ground = require("games.linden.gear.ground")
local Kit = require("tests.luggage")
local Look = require("games.linden.character.look")
local Pendulum = require("games.linden.gear.pendulum")
local Rotation = require("games.linden.character.animation.rotation")
local Slots = require("games.linden.gear.slots")
local State = require("games.linden.state")
local Straps = require("games.linden.gear.straps")
local Weapons = require("games.linden.combat.weapons")
local kinds = {"pack", "suitcase", "briefcase", "sports", "shopping", "holster", "food", "parcel"}

local function exists(path)
    local file = io.open(path, "rb")
    return file and file:close()
end

-- Every bag and every good of the shops has a model, a plain form or a weapon.
for _, id in ipairs(kinds) do
    assert(exists(Bags[id].model), "Missing model of " .. id)
    assert(not Bags[id].slack or exists(Bags[id].slack), "Missing loose straps of " .. id)
end
for _, good in ipairs(Catalogue) do
    local shown = Bags[good.id] or Goods(good.id)
    assert((good.rank ~= nil) == (Bags[good.id] ~= nil), good.id .. " is a bag on one side only")
    assert(shown ~= Goods("unknown"), good.id .. " has no shape of its own")
    assert(shown.weapon or shown.form or exists(shown.model), good.id .. " cannot be drawn")
end

-- What a figure shows in each position: back, hip, left and right.
local function shown(expected, fields, raised)
    local state = {gear = {back = "pack", hip = "holster", left = "shopping", right = "coffee"}}
    for name, value in pairs(fields) do state[name] = value end
    local back, hip = Slots.worn(state)
    local found = (back and "b" or "-") .. (hip and "h" or "-") .. (Slots.held(state, "left", raised) and "l" or "-")
        .. (Slots.held(state, "right", raised) and "r" or "-")
    assert(found == expected, ("Shows %s instead of %s"):format(found, expected))
end
shown("bhlr", {})
shown("-h-r", {sitting = true})
shown("bhl-", {device = 1})
shown("bh--", {device = 2})
shown("bhl-", {weapon = 1})
shown("bh--", {weapon = 1}, true)
shown("bh--", {carry = 1})
shown("-hlr", {tank = 1})
for _, hidden in ipairs({{car = 1}, {climb = {}}, {bed = 1}, {ragdoll = {}}, {depth = 1},
                         {activity = Climbing.activity}}) do
    shown("----", hidden)
end
assert(Slots.worn({}) == nil and Slots.held({}, "left") == nil)
assert((Straps.needed(nil) or "") == "" and Straps.needed({back = "pack"}) ~= Straps.needed({hip = "holster"}))

-- Everybody sees a holstered pistol. What else a holster or a bag holds never leaves the server.
local player = {id = 1, state = {look = Look.encode(Look.neutral()), mode = 2, wave = 0}}
local function seen(holster, pack, weapon)
    player.economy = {worn = Kit.fill("worn", {})}
    Kit.wear(player.economy, "back", Kit.fill("pack", pack))
    if holster then Kit.wear(player.economy, "hip", Kit.fill("holster", holster)) end
    player.state.weapon = weapon and Weapons[weapon].index or nil
    Gear.update(player)
    local state = State.decode(State.encode(player.state))
    assert(state.gear.back == "pack" and state.gear.hip == (holster and "holster" or nil))
    return state.holstered
end
assert(seen({pistol = 1}, {}) == "pistol" and seen({pistol = 1, knife = 1}, {}, "knife") == "pistol")
assert(not seen({}, {pistol = 1}) and not seen({knife = 1}, {}) and not seen(nil, {pistol = 1}))
assert(not seen({pistol = 1}, {}, "pistol"), "A drawn pistol leaves its holster")
seen({pistol = 1}, {})
local code = State.encode(player.state)
assert(State.decode(code) and not State.decode(code .. "P") and not State.decode(code:sub(1, -2) .. "Q"))
player.state.gear.hip = nil
assert(not State.decode(State.encode(player.state)), "No pistol without a holster")

-- The swing stays bounded at any frame rate, comes to rest and forgets a teleport.
for _, rate in ipairs({20, 60, 144}) do
    local swing, x, widest = Pendulum.new(), 0, 0
    for i = 1, rate * 3 do
        x = x + (i < rate and 5 or 0) / rate
        swing:follow(x, 0, 0.3, 1 / rate)
        widest = math.max(widest, math.abs(swing.x))
    end
    assert(widest > 0.05 and widest <= 0.42, "Starting and stopping swings a bag")
    assert(math.abs(swing.x) < 0.01 and swing.z == 0, "The bag comes to rest")
    swing:follow(x + 50, 0, 0.3, 1 / rate)
    assert(swing.x == 0 and swing.vx == 0, "A teleport does not throw the bag")
end

-- Carry a point of a resting model into the world.
local function placed(row, x, y, z)
    x, y, z = Rotation.apply({row[8], row[5], row[6], row[7]}, x * row[4], y * row[4], z * row[4])
    return x + row[1], y + row[2], z + row[3]
end

-- The floor of a standing bag touches even ground and follows a slope to all four corners.
local function rests(id, gradient)
    local bag = Bags[id]
    local w, d = bag.stand[1], bag.stand[2]
    local function height(x) return 2 + x * gradient end
    local row = Ground.place(bag, {id = id, x = 1, y = 2, z = -3, yaw = 0.7}, height)
    for i = -1, 1, 2 do
        for k = -1, 1, 2 do
            local x, y = placed(row, i * w, 0, k * d)
            assert(math.abs(y - height(x)) < 0.003, ("%s floats by %.3f m"):format(id, y - height(x)))
        end
    end
end
for _, id in ipairs({"briefcase", "sports", "shopping", "food"}) do
    rests(id, 0)
    rests(id, 0.15)
end

-- A bag falls over on a steep bank, lies on top of a step and keeps its place until it is moved.
local item = {id = "shopping", x = 0, y = 0, z = 0, yaw = 0}
local function bank(x) return x * 0.4 end
local first = Ground.place(Bags.shopping, item, bank)
local _, foot = placed(first, 0, 0, 0)
local _, top = placed(first, 0, 0.4, 0)
assert(top - foot < 0.25, "A tall bag does not stand on a steep bank")
assert(Ground.place(Bags.shopping, item, bank) == first)
item.x = 1
assert(Ground.place(Bags.shopping, item, bank) ~= first, "A moved bag finds its new place")
local edge = Ground.place(Bags.sports, {id = "sports", x = 0, y = 0, z = 0, yaw = 0}, function(x)
    return x > 0.05 and 0.15 or 0
end)
for i = -2, 2 do
    local x, y = placed(edge, i * 0.11, 0, 0)
    assert(y > (x > 0.05 and 0.15 or 0) - 0.02, "A bag does not sink into a step")
end

-- On a flight a small bag moves to the middle of a tread and stands there. Where only a slope is known, a bag lies on
-- the edges of the treads.
local function step(_, z) return 0.17 * math.ceil(-z / 0.29) end
for _, z in ipairs({-1, -1.1, -1.2, -1.3}) do
    local row = Ground.place(Bags.food, {id = "food", x = 0, y = 0, z = z, yaw = 0}, step)
    for _, half in ipairs({-0.05, 0.05}) do
        local _, y, depth = placed(row, 0, 0, half)
        assert(math.abs(y - step(0, depth)) < 1e-6 and math.abs(depth - z) < 0.25, "A small bag stands on one tread")
    end
end
for turn = 0, 1.5, 0.25 do
    local function across(x, z) return step(0, x * math.sin(turn) + z * math.cos(turn)) end
    local row = Ground.place(Bags.suitcase, {id = "suitcase", x = 0, y = 0, z = 0, yaw = turn + 0.6}, across)
    local _, low = placed(row, -0.35, 0.14, -0.28)
    local _, other = placed(row, 0.35, 0.14, -0.28)
    assert(math.abs(low - other) < 1e-6, "A suitcase stands across the flight")
end
local smooth = Ground.place(Bags.suitcase, {id = "suitcase", x = 0, y = 0, z = 0, yaw = 0, floor = 3}, function(_, z)
    return -0.58 * z
end)
local _, lowest = placed(smooth, 0, 0, 0)
assert(lowest > 0.05 and lowest < 0.1, "A suitcase lies on the edges of a stair")
local empty = Ground.place(Bags.food, {id = "food", x = 0, y = 7, z = 0, yaw = 0}, function() end)
assert(math.abs(empty[2] - 7) < 1e-6, "Without ground a bag keeps its own height")

local function figure(body, gear, state)
    state = state or {}
    state.gear = gear
    return Figure.new(body, state)
end

-- How far the elbow is from a straight arm, in degrees.
local function bend(f, side)
    local a = f:distance("upperarm_" .. side, "lowerarm_" .. side)
    local b = f:distance("lowerarm_" .. side, "hand_" .. side)
    local c = f:distance("upperarm_" .. side, "hand_" .. side)
    return 180 - math.deg(math.acos((a*a + b*b - c*c) / (2*a*b)))
end

-- The smallest gap between the lower edge of a carried bag and the steps of a house stair below it.
local function clearance(body, yaw, id, depth)
    local function height(_, _, z) return 0.17 * math.ceil(-z / 0.29) end
    local f, least = Figure.new(body, {gear = {right = id}}, {height = height}), 9
    f.player.yaw, f.player.speed = yaw, 1.2
    f:run(1)
    for _ = 1, 120 do
        f:step(1 / 60)
        local hold = f.motion.arms.gear
        hold:follow(f.motion, 1 / 60)
        local _, palm, back = hold:hand(1)
        local _, y, z = f:at("hand_r", palm, back - select(3, f.pose:pivot("hand_r")))
        local lean = hold.right.z
        local size = 1 / math.sqrt(1 + lean * lean)
        for i = -2, 2 do
            local half = i / 2 * Bags[id].stand[1]
            local low = y - (depth - half * lean) * size
            least = math.min(least, low - height(0, 0, z + (depth * lean + half) * size))
        end
    end
    return least
end

for body = 1, 2 do
    for id, depth in pairs({suitcase = 0.467, briefcase = 0.342, sports = 0.398, shopping = 0.470, food = 0.283}) do
        for _, yaw in ipairs({0, math.pi}) do
            local gap = clearance(body, yaw, id, depth)
            assert(gap > 0, ("%s comes within %.3f m of a step"):format(id, gap))
        end
    end

    -- A load straightens its own arm and calms its swing. The free arm keeps both.
    local f, reach = figure(body, {left = "suitcase"}), {l = {9, -9}, r = {9, -9}}
    f.player.speed = 1.4
    f:run(2)
    for _ = 1, 120 do
        f:step(1 / 60)
        assert(bend(f, "l") < 20, "A suitcase hangs on a nearly straight arm")
        for side, range in pairs(reach) do
            local _, _, ahead = f:near("hand_" .. side)
            range[1], range[2] = math.min(range[1], ahead), math.max(range[2], ahead)
        end
        f.motion.arms.gear:follow(f.motion, 1 / 60)
        local hand = f.motion.arms.gear.left
        assert(math.sqrt(hand.x^2 + hand.z^2) < 0.6, "A carried bag keeps hanging down")
    end
    local loaded, free = reach.l[2] - reach.l[1], reach.r[2] - reach.r[1]
    assert(loaded > 0.05 and loaded < 0.75 * free, ("Loaded %.2f m, free %.2f m"):format(loaded, free))

    -- Both hands hold on their own, also on a chair, where only the small good stays.
    f = figure(body, {left = "water", right = "shopping"}):run(1)
    local _, high = f:near("hand_l")
    local _, low = f:near("hand_r")
    assert(high > low + 0.20, "A bottle is held up, a bag hangs down")
    f.player.state.sitting = true
    f:run(1)
    assert(f.motion.arms.gear.left.shown and not f.motion.arms.gear.right.shown)

    -- A cup stays in front of the belly, and two goods keep clear of each other.
    f = figure(body, {right = "coffee"}):run(1)
    local single, _, ahead = f:near("hand_r")
    assert(ahead < 0.27, "A cup stays close to the body")
    f = figure(body, {left = "water", right = "burger"}):run(1)
    local right, left = f:near("hand_r"), f:near("hand_l")
    assert(math.abs(right - left) > 0.20, "Two goods do not touch")

    -- A phone takes the right hand and leaves the left one its bag.
    f = figure(body, {left = "shopping", right = "coffee"}, {device = 1}):run(1)
    assert(not f.motion.arms.gear.right.shown and bend(f, "l") < 20 and bend(f, "r") > 60)

    -- Without gear an arm moves as before.
    local plain, emptied = figure(body, nil), figure(body, {left = "sports"}):run(1)
    plain:run(1)
    emptied.player.state.gear = {}
    plain:run(1)
    emptied:run(1)
    for _, side in ipairs({"l", "r"}) do
        local x, y, z = plain:near("hand_" .. side)
        local u, v, w = emptied:near("hand_" .. side)
        assert((x-u)^2 + (y-v)^2 + (z-w)^2 < 1e-6, "An emptied hand returns")
    end
end
