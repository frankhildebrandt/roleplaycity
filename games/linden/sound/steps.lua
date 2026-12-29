local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Wind = require("games.linden.environment.wind")
local min = math.min
local heels = {[9] = true, [10] = true, [11] = true, [15] = true, [16] = true, [17] = true,
               [18] = true, [19] = true, [27] = true, [28] = true, [29] = true, [31] = true}

local function ground(actor, outside, moisture)
    if not outside then return "inside" end
    local x, z = actor.x, actor.z
    local height, biome = Terrain.sample(x, z)
    if height < Terrain.level(x, z) + 0.22 then return "wet" end
    local gap = Lanes.nearest(x, z)
    if gap <= 0 or biome == "town" then return moisture > 0.66 and "wet" or "stone" end
    if gap < 1 or biome == "rock" then return "gravel" end
    return biome == "sand" and "sand" or "grass"
end

local function footfall(bus, actor, avatar, volume, pan, track)
    local look, landed = avatar.look, track.air
    local cut = look.shoeCut or 1
    local bare = cut == 1 and look.shoes == 4
    local heelsOn = heels[cut]
    local surface = ground(actor, avatar.motion.openAir, bus.weather[4])
    if surface == "inside" then surface = bare and "soft" or "wood" end
    if surface == "stone" then
        if bare then surface = "soft" elseif heelsOn then surface = "wood" end
    end
    local rate = (bare and 0.94 or heelsOn and 1.17 or 1) + min(0.1, actor.speed * 0.014)
    local force = landed and 1.35 or 0.66 + min(0.55, actor.speed * 0.09)
    if surface == "wet" then force = force * 0.76 end
    if not landed then
        track.strike = (track.strike + 7) % 17
        rate = rate * (1 + (track.strike - 8) * 0.0035)
        force = force * (1 + ((track.strike * 5) % 17 - 8) * 0.006)
    end
    bus.bank:play("steps", surface, volume * force * (bare and 0.56 or 0.86), pan, landed and 0.83 or rate)
end

-- Use each rendered foot's contact edge, including turning steps. A new pose is a baseline.
local function contact(bus, actor, avatar, track, gain, pan)
    local motion, state = avatar.motion, actor.state
    if state.depth then
        local phase = motion.swimming and motion.swimming.t or 0
        if track.pose == motion and track.free then
            bus.bank:play("steps", "wet", gain*0.84, pan, 0.63)
        elseif state.depth == 0 and actor.speed > 0.15 and track.phase and phase < track.phase then
            bus.bank:play("steps", "wet", gain*0.42, pan, 0.73)
        end
        track.pose, track.free, track.phase = motion, false, phase
        return
    end
    track.phase = nil
    local feet = motion.gait.feet
    local left, right = feet[1].planted, feet[2].planted
    local airborne = motion.leap.height > 0.03
    local free = not (state.car or state.bed or state.sitting or state.climb or state.ragdoll)
    if track.pose == motion and track.free and free and not airborne then
        local strike = (left and not track.left) or (right and not track.right)
        if track.air or (strike and actor.speed > 0.15 and bus.now - track.hit >= 0.105) then
            local side = track.air and 0 or left and not track.left and -1 or 1
            if bus.listener == actor then pan = side * 0.10 end
            footfall(bus, actor, avatar, gain, pan, track)
            track.hit = bus.now
        end
    end
    track.pose, track.free, track.air, track.left, track.right = motion, free, airborne, left, right
end

-- Actors can leave interest or be replaced in the same slot. Never replay a remote history on entry.
return function(bus, actors, avatars, world)
    for id, actor in pairs(actors) do
        local avatar = avatars[id]
        local gain, pan = bus:locate(actor, 15)
        if avatar and avatar.motion and gain > 0 then
            local track = bus.people[id]
            if not track or track.actor ~= actor then
                track = {actor = actor, hit = -1, carry = actor.state.carry, strike = id}
                bus.people[id] = track
            end
            if actor ~= bus.listener then
                if avatar.motion.flex == 0 then Wind.exposure(avatar.motion, world, actor, bus.now) end
                if (avatar.motion.openAir or false) ~= bus.outside then gain = gain * 0.26 end
            end
            if track.carry ~= actor.state.carry then
                track.carry = actor.state.carry
                bus.bank:play("action", track.carry and "take" or "drop", 0.72 * gain, pan)
            end
            contact(bus, actor, avatar, track, gain, pan)
        else
            bus.people[id] = nil
        end
    end
    for id in pairs(bus.people) do
        if not actors[id] then bus.people[id] = nil end
    end
end
