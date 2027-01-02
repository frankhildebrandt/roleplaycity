local Clearance = require("games.linden.klint.airport.clearance")
local Clinic = require("games.linden.klint.hospital.clearance")
local Townhall = require("games.linden.klint.townhall.clearance")
local Aside = require("games.linden.doors.aside")
local Breach = require("games.linden.doors.breach")
local Motion = require("games.linden.doors.motion")
local Night = require("games.linden.doors.night")
local Acts = require("games.linden.activities")
local Homes = require("games.linden.klint.homes.access")
local Doors = {}
local delay = 1.8

local function localPoint(door, x, z)
    x, z = x - door.x, z - door.z
    return door.cos*x - door.sin*z, door.sin*x + door.cos*z
end

local function inSweep(door, x, z, radius)
    local u, v = localPoint(door, x, z)
    local padding = radius + door.d / 2
    if door.travel then
        local side = door.travel > 0 and u or -u
        return math.abs(v) < padding and side > door.w/2 - radius
            and side < math.abs(door.travel) + door.w/2 + radius
    end
    if door.swing == 0 then return math.abs(v) < padding and math.abs(u) < door.w + 0.02 + radius end
    return math.abs(u) <= door.w/2 + padding
        and math.abs(v - door.swing * door.depth/2) < door.depth/2 + padding
end

-- A runner must let an oncoming panel clear the approach or sliding pocket first.
function Doors.waiting(world, player, dx, dz, radius)
    if Clearance.blocked(world, player, dx, dz, radius) then return true end
    if not world.opening then return false end
    for door in pairs(world.opening) do
        local u, v = localPoint(door, player.x, player.z)
        local hinge = door.swing and door.swing ~= 0
        if (player.state.floor or 0) == (door.floor or 0)
            and (hinge and v * door.swing > 0 or not hinge and math.abs(u) > door.w/2 - radius)
            and inSweep(door, player.x + dx, player.z + dz, radius)
            and not inSweep(door, player.x, player.z, radius) then return true end
    end
end

-- Include the standing spot of a seated player, who may get up at any time.
local function occupied(door, players, radius)
    for _, player in pairs(players) do
        if not player.flight and (player.state.floor or 0) == (door.floor or 0) then
            if inSweep(door, player.x, player.z, radius) then return true end
            local spot = player.standing
            if spot and inSweep(door, spot.x, spot.z, radius) then return true end
        end
    end
end

-- Project actual movement onto the opening. Walking along the facade must not trigger it.
local function approaching(door, player, radius)
    local move = player.move
    if not move or player.flight or player.state.sitting or player.state.ragdoll or (player.state.floor or 0) ~= (door.floor or 0) then return false end
    local u, v = localPoint(door, player.x, player.z)
    if door.style=="lift" then return math.abs(v)<2.4 and math.abs(u)<1.1 and v*(door.sin*move.x+door.cos*move.z)<0 end
    if math.abs(v) > 4 or math.abs(u) > door.w / 2 + 0.65 then return false end
    local du = door.cos * move.x - door.sin * move.z
    local dv = door.sin * move.x + door.cos * move.z
    if v * dv >= 0 or math.abs(du) > math.abs(dv) then return false end
    local jamb = door.swing == 0 and 0 or door.d / 2
    if math.abs(u - v * du / dv) > door.w / 2 - radius - jamb then return false end
    local lead = move.run and (move.control and 2.85 or 2.18) or 1.29
    if v * door.swing > 0 then lead = lead + door.depth + 0.32 end
    return math.abs(v) < lead
end

-- A manual opening lasts while its operator waits on the original side of the door.
local function held(world, door, state, players)
    local player = state.holder
    if not player then return false end
    local u, v = localPoint(door, player.x, player.z)
    if players[player.id] == player and (not door.access or Clearance.allowed(world,player,door))
        and not player.flight and (player.state.floor or 0) == (door.floor or 0)
        and u*u + v*v < 2.5^2 and v * state.side > 0 then return true end
    if door.access and not Clearance.allowed(world,player,door) then state.remaining = 0 end
    state.holder = nil
end

-- Whether a car stands this close in front of or behind a gate.
local function driven(world, door, range)
    for _, car in pairs(world.vehicles and world.vehicles.list or {}) do
        local u, v = localPoint(door, car.x, car.z)
        if math.abs(u) < door.w / 2 and math.abs(v) < range and car.y > -1 then return true end
    end
    return false
end

-- Lock or unlock the closest door. At a flat that takes its key, anywhere else the job that owns the door. A broken one
-- needs repair first, and a new lock replaces the seal of the police.
function Doors.lock(world, player, players, radius)
    local flat = world.exchange and Homes.entrance(world, player)
    if flat then
        local turned = world.exchange.tenancy:lock(player, flat)
        if turned then Acts.door(player, flat) end
        return turned
    end
    local door = require("games.linden.klint.kcpd.access").door(world,player)
    if not door or not world.locks:may(player, door) then return false end
    if world.open[door.lockId] then
        world.open[door.lockId], world.open[door.brokenId] = nil, nil
    elseif Breach.broken(world, door) then
        return world.exchange ~= nil and world.exchange.police:try(player, "mendDoor")
    else
        if occupied(door, players, radius) or door.style == "gate" and driven(world, door, 3) then return false end
        if world.open[door.id] and not Doors.toggle(world, player, players, door, radius) then return false end
        world.open[door.lockId] = true
    end
    Acts.door(player, door)
    return true
end

-- The pocket between the open leaf and the wall beside its hinge.
local function behindLeaf(door, x, z)
    if not door.single or door.swing == 0 then return false end
    local u, v = localPoint(door, x, z)
    return u * door.leaves[1].side > 0 and v * door.swing > 0 and v * door.swing < door.depth + 0.3
end

-- Whoever uses a door steps out of its way. Everybody else keeps it from moving.
local function makeRoom(world, player, players, door, radius)
    if not door.leaves or not occupied(door, players, radius) then return true, players end
    local others = {}
    for id, other in pairs(players) do
        if other ~= player then others[id] = other end
    end
    if occupied(door, others, radius) then return false end
    local plan = Aside.plan(world, player, radius,
        function(x, z) return select(2, localPoint(door, x, z)) > 0 end,
        function(x, z) return inSweep(door, x, z, radius) end,
        function(x, z) return behindLeaf(door, x, z) end)
    return plan ~= nil, others, plan
end

function Doors.toggle(world, player, players, door, radius)
    if world.open[door.lockId] and not Night.leaves(world, door, player) then return false end
    if door.access and not Clearance.allowed(world,player,door) then return false end
    if door.teamOnly and not Clearance.escort(player,door) then return false end
    if not Homes.allowed(world,player,door) then return Homes.knock(world,player,door) end
    local ready, others, plan = makeRoom(world, player, players, door, radius)
    if not ready or not world:toggle(door, others, radius) then return false end
    Homes.track(world,door)
    if door.leaves then Motion.state(world, door).aside = plan end
    if door.automatic then
        local state = Motion.state(world, door)
        if world.open[door.id] then
            state.holder, state.side = player, select(2, localPoint(door, player.x, player.z))
            state.remaining, state.ignore = delay, nil
        else
            state.holder, state.ignore = nil, player
        end
    end
    return true
end

function Doors.clear(door, players, radius)
    return not occupied(door, players, radius)
end

-- Close a door unless it already is. Somebody in the doorway keeps it open.
function Doors.close(world, player, players, door, radius)
    if not Doors.clear(door, players, radius) or door.style == "gate" and driven(world, door, 3) then return false end
    return not world.open[door.id] or Doors.toggle(world, player, players, door, radius)
end

local function automatic(world, door, players, radius, dt)
    local state = Motion.state(world, door)
    local locked = world.open[door.lockId]
    local approachingDoor
    if state.ignore and (players[state.ignore.id] ~= state.ignore
        or not approaching(door, state.ignore, radius)) then state.ignore = nil end
    for _, player in pairs(players) do
        if player ~= state.ignore and approaching(door, player, radius)
            and (not door.access or Clearance.allowed(world,player,door))
            and (not locked or Night.leaves(world, door, player)) then
            approachingDoor = player
            break
        end
    end
    if not approachingDoor and not world.open[door.id] and state.phase == 0 then return end
    local busy = occupied(door, players, radius)
    if world.open[door.id] then
        if approachingDoor or busy or held(world, door, state, players) then
            state.remaining = delay
        else
            state.remaining = (state.remaining or delay) - dt
            if state.remaining <= 0 then world.open[door.id] = nil end
        end
    elseif (approachingDoor and not busy) or (state.phase > 0 and busy) then
        if approachingDoor and not door.travel then Acts.door(approachingDoor, door) end
        world.open[door.id], state.remaining = true, delay
    end
end

-- An unattended checkpoint relocks as soon as the last passenger clears its panels.
local function attended(door, players)
    for _, player in pairs(players) do
        if Clearance.escort(player,door) and not player.flight
            and (player.x-door.x)^2 + (player.z-door.z)^2 < 6^2 then return true end
    end
    return false
end

-- A closing leaf waits until its user has left the doorway. An opening one follows them.
local function waits(world, door, players, dt, radius)
    local state = Motion.state(world, door)
    if not state.aside then return false end
    if not Aside.step(world, players, state.aside, dt, radius) then state.aside = nil end
    return state.aside and not world.open[door.id]
end

local function update(world, door, players, dt, radius)
    if waits(world, door, players, dt, radius) then return end
    if door.teamOnly and world.open[door.id] and not attended(door, players)
        and not occupied(door, players, radius) then world.open[door.id] = nil end
    if door.automatic and (not world.open[door.lockId] or Night.keeps(world, door)) then automatic(world, door, players, radius, dt) end
    if not Motion.advance(world, door, dt, players, radius) then
        world.open[door.id] = true
        if door.lockId and not Night.keeps(world, door) then world.open[door.lockId] = nil end
    end
    world.opening[door] = world.open[door.id] and Motion.state(world, door).phase < 1 or nil
end

-- The pharmacies close at night. Somebody in the doorway gets the time to leave it.
function Doors.hours(world, players, radius)
    Night.step(world, function(door)
        if occupied(door, players, radius) then return false end
        world.open[door.id] = nil
        return true
    end)
end

-- Resolve every panel before anyone moves. A zero timestep primes collision before the first spawn.
function Doors.step(world, players, dt, radius)
    local objects = world.objects
    world.opening = world.opening or {}
    Clinic.watch(world, players)
    Townhall.watch(world, players)
    for _, door in ipairs(objects.klintDoors or {}) do
        if door.style=="gate" and not world.open[door.lockId] and driven(world,door,7) then
            world.open[door.id] = true
            Motion.state(world,door).remaining = delay
        end
        update(world, door, players, dt, radius)
    end
    for _, door in pairs(objects.entrances or {}) do update(world, door, players, dt, radius) end
    for _, door in ipairs(objects.slidingDoors or {}) do update(world, door, players, dt, radius) end
    for _, door in ipairs(objects.polizeiDoors or {}) do update(world, door, players, dt, radius) end
    for _, door in ipairs(objects.motelDoors or {}) do update(world, door, players, dt, radius) end
    Homes.step(world, players, dt, radius, update)
end

return Doors
