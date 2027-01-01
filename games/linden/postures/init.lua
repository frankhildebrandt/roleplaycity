local Beds = require("games.linden.rest")
local Catalog = require("games.linden.postures.catalog")
local Levels = require("games.linden.levels")
local Numbers = require("games.linden.aid.litter.numbers")
local Slots = require("games.linden.gear.slots")
local Support = require("games.linden.postures.support")
local Postures = {catalog = Catalog, seat = {}, bed = {}}

for id = 1, 63 do
    local pose = Catalog[id]
    if pose then table.insert(Postures[pose.support], id) end
end

-- The kind of furniture that carries somebody, or nothing for people on their feet, in vehicles and on stretchers, which
-- leave no choice.
function Postures.kind(state)
    return state.bed and not Numbers.lying(state) and "bed" or state.sitting and not state.car and "seat" or nil
end

-- The pose somebody has changed to, as long as it belongs to what carries them now.
function Postures.active(state)
    local pose = Catalog[state.pose]
    return pose and pose.support == Postures.kind(state) and state.pose or nil
end

-- What the chosen pose says about one of its measures, or nothing where it does not differ from the plain one.
function Postures.measure(state, name)
    local id = Postures.active(state)
    return id and Catalog[id][name]
end

-- How far the feet of somebody stand in front of the seat, for the obstacles.
function Postures.feet(state)
    return Postures.measure(state, "feet")
end

-- Describe what carries somebody. Without a world it is a wide, free sofa.
function Postures.support(world, player)
    local state = player.state
    local kind, layer = Postures.kind(state), world and Levels.view(world, state.floor)
    if kind == "seat" then return Support.seat(layer, player.x, player.z, player.yaw) end
    local bed = kind and Beds.get(layer, state.bed)
    return bed and Support.bed(bed) or nil
end

-- A skirt covers the legs and keeps its shape only while they stay side by side.
-- Returns the first thing a pose needs and does not get here.
function Postures.missing(id, support, skirted)
    local pose = Catalog[id]
    if not pose or not support or pose.support ~= support.kind then return "support" end
    for _, need in ipairs(pose.needs) do
        if need == "trousers" and skirted or need ~= "trousers" and not support.has[need] then return need end
    end
end

function Postures.fits(id, support, skirted)
    return not Postures.missing(id, support, skirted)
end

-- The pose itself, the next one that fits, or nothing for the plain way of sitting or lying.
function Postures.resolve(id, support, skirted)
    while id and not Postures.fits(id, support, skirted) do id = Catalog[id] and Catalog[id].instead end
    return id
end

-- Whether the hands hold something that has no room in this pose.
local function clashes(id, state)
    local clash = Catalog[id] and Catalog[id].clash
    return clash and (clash[state.device] or clash.goods and (Slots.held(state, "left") or Slots.held(state, "right")))
end

-- The pose to show, or nothing for the plain one. Look at the furniture once per place and choice, and keep the result
-- and the support in "memo".
function Postures.choose(memo, world, player, skirted)
    local id = Postures.active(player.state)
    if id and (memo.id ~= id or memo.x ~= player.x or memo.z ~= player.z) then
        memo.id, memo.x, memo.z, memo.support = id, player.x, player.z, Postures.support(world, player)
        memo.shown = Postures.resolve(id, memo.support, skirted)
    end
    return id and (clashes(memo.shown, player.state) and Catalog[memo.shown].instead or memo.shown)
end

-- Change the pose on the server, which knows the furniture but not the cut of a skirt. Zero is the plain one.
function Postures.take(world, player, id)
    local state = player.state
    local kind = Postures.kind(state)
    if not kind or id > 0 and not (Catalog[id] and Catalog[id].support == kind) then return false end
    state.pose = id > 0 and Postures.resolve(id, Postures.support(world, player)) or nil
    return true
end

-- Step to the next pose that fits. The plain one comes after the last.
function Postures.next(state, support, skirted, direction)
    local list, place = Postures[Postures.kind(state)], 0
    local active = Postures.active(state)
    for i, id in ipairs(list) do
        if id == active then place = i end
    end
    for _ = 1, #list do
        place = (place + direction) % (#list + 1)
        if place == 0 or Postures.fits(list[place], support, skirted) then break end
    end
    return list[place]
end

return Postures
