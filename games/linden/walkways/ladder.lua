local Collision = require("engine.world.collision")
local Gear = require("games.linden.gear")
local Plan = require("games.linden.walkways.plan")
local Ladder = {}
local abs, min, max, pi = math.abs, math.min, math.max, math.pi

function Ladder.near(player)
    local state = player.state
    if state.climb then return Plan.sites[state.climb] end
    if state.sitting or state.lift or state.device or state.bed or state.car or state.ragdoll
        or state.carry or state.activity or (state.wave or 0) > 0 then return end
    local site, u, v = Plan.locate(player.x, player.z)
    if not site or abs(u) > 0.74 then return end
    if state.floor == Plan.level and v >= -1.45 and v <= -0.32 then return site end
    if state.floor == 0 and v >= 0.5 and v <= 1.55 then return site end
end

-- Save a supported position even if a checkpoint occurs between two rungs.
function Ladder.exit(state)
    local site = Plan.sites[state.climb]
    local above = state.lift >= site.height/2
    local x, z = Plan.point(site, 0, above and -0.88 or 1.06)
    return {x = x, z = z, yaw = site.yaw}, above and Plan.level or 0
end

function Ladder.clear(player)
    local state = player.state
    state.climb, state.grip, state.lift = nil, nil, nil
    player.transfer, player.release, player.move, player.speed = nil, nil, nil, 0
end

-- Only a mounted player can cross the sill. Recheck moving loads, people and vehicles at every step.
local function clear(world, player, x, z, lift, radius)
    local y = world:height(x, z) + lift
    if world.occupants and world.occupants:occupied(player, x, z, y, radius) then return false end
    if lift < 1.8 and world.vehicles and world.vehicles:blocked(x, z, radius) then return false end
    return not world:solids(x-radius, z-radius, x+radius, z+radius, function(box)
        if box.crossing or not Collision.overlaps(box, x, z, radius) then return end
        return not box.volume or (box.y < y + world.clearance and box.y + box.h > y + 0.04)
    end)
end

-- Align on the flat approach before crossing between the two handholds. Reverse the same path to abort.
local function ease(t)
    t = min(1, max(0, t))
    return t*t*(3 - 2*t)
end

local function transfer(world, player, site, dt, radius)
    local state, path = player.state, player.transfer
    local u, v = path.x - site.x, (path.z - site.z)*site.facing
    local lane = path.floor == 0 and max(v, 0.58) or min(v, -0.72)
    local aside = abs(u) > 0.07 and lane - v or 0
    local duration = 0.50 + 0.67*abs(u) + 0.81*abs(Plan.anchor - v) + 0.58*abs(aside)
    local t = min(1, max(0, state.grip + (path.enter and 1 or -1)*dt/duration))
    local turn, slide = ease(t/0.43), ease((t-0.36)/0.64)
    local x = path.x - u*ease((t-0.13)/0.27)
    local start = v + aside*ease(t/0.14)
    local z = site.z + site.facing*(start + (Plan.anchor - start)*slide)
    if not clear(world, player, x, z, state.lift, radius) then
        if not path.returning then path.enter, path.returning = not path.enter, true end
        player.move = nil
        return
    end
    player.x, player.z, state.grip = x, z, t
    local angle = (site.yaw - path.yaw + pi) % (2*pi) - pi
    player.yaw = (path.yaw + angle*turn + pi) % (2*pi) - pi
    if t == 1 then
        player.transfer = nil
    elseif t == 0 then
        state.floor = path.floor
        Ladder.clear(player)
    end
end

-- Each narrow ladder admits one person. A second E reverses a transfer or cancels an automatic exit.
function Ladder.use(world, player, players, site, radius)
    local state = player.state
    if player.transfer then
        player.transfer.enter, player.transfer.returning = not player.transfer.enter, nil
    elseif state.climb then
        if player.release then player.release = nil
        else player.release = state.lift >= site.height/2 and 1 or -1 end
    else
        for _, other in pairs(players or {}) do
            if other ~= player and other.state.climb == site.id then return false end
        end
        local lift = state.floor == Plan.level and site.height or 0
        local x, z = Plan.point(site, 0, Plan.anchor)
        if not clear(world, player, x, z, lift, radius) or Gear.hinders(world, player) then return false end
        player.transfer = {x = player.x, z = player.z, yaw = player.yaw, floor = state.floor, enter = true}
        state.floor, state.climb, state.lift, state.grip = 0, site.id, lift, 0
    end
    player.move, player.speed = nil, 0
    return true
end

-- W/S move along the ladder, independently of camera heading. No input holds the current height.
function Ladder.step(world, player, move, dt, radius)
    local state = player.state
    local site = Plan.sites[state.climb]
    if player.transfer then return transfer(world, player, site, dt, radius) end
    local direction = player.release or (move and -move.z) or 0
    if direction == 0 then return end
    local lift = min(site.height, max(0, state.lift + direction*0.64*dt))
    if not clear(world, player, player.x, player.z, lift, radius) then
        player.release = nil
        return
    end
    state.lift = lift
    if lift == 0 or lift == site.height then
        local exit, floor = Ladder.exit(state)
        player.release = nil
        if clear(world, player, exit.x, exit.z, lift, radius) then
            exit.floor = floor
            player.transfer = exit
        end
    end
end

return Ladder
