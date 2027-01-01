local Shoes = require("games.linden.sound.shoes")
local Wind = require("games.linden.environment.wind")
local ground = require("games.linden.sound.ground")
local min = math.min

-- Loudness of each kind of shoe. Hard soles set down the ball as a second contact with its own sound, loudness and pitch.
local kinds = {
    pin = {gain = 1.20, toe = "ball", share = 0.20, pitch = 1.20},
    block = {gain = 1.10, toe = "ball", share = 0.35, pitch = 1.08},
    leather = {gain = 0.95, toe = "ball", share = 0.50, pitch = 1.00},
    boot = {gain = 1.30, toe = "boot", share = 0.55, pitch = 1.20},
    sandal = {gain = 0.60, toe = "sandal", share = 0.75, pitch = 1.20},
    sneaker = {gain = 0.75},
    soft = {gain = 0.85},
}
local hard = {asphalt = true, paving = true, tile = true, wood = true, metal = true}
local climate = {}

-- The ball follows the heel sooner the faster somebody walks. A landing sets both down almost at once.
local function roll(bus, kind, floor, force, pan, pitch, track, landed, speed)
    local shoe = kinds[kind]
    bus.bank:play("steps", kind .. floor, force * shoe.gain, pan, pitch)
    if not shoe.toe then return end
    track.toe = {at = bus.now + (landed and 0.03 or 0.15 / (1 + 0.45 * speed)), sound = shoe.toe .. floor,
                 gain = force * shoe.gain * shoe.share, pan = pan, pitch = pitch * shoe.pitch}
end

local function footfall(bus, world, actor, avatar, volume, pan, track, side)
    local motion, landed = avatar.motion, track.air
    climate.snow, climate.moisture = bus.snow, bus.weather[4]
    local floor, puddle = ground(world, actor.x, actor.z, motion.ground, actor.state.floor or 0, motion.openAir, climate)
    local kind = Shoes.of(avatar.look)
    local pitch, force = 0.83, 1.35
    if not landed then
        track.strike = (track.strike + 7) % 17
        pitch = (1 + min(0.1, actor.speed * 0.014)) * (1 - side * 0.025) * (1 + (track.strike - 8) * 0.0035)
        force = min(1.2, 0.38 + actor.speed * 0.17) * (1 + ((track.strike * 5) % 17 - 8) * 0.012)
    end
    force = force * volume * 0.86
    if hard[floor] then
        roll(bus, kind, floor, force * (puddle and 0.7 or 1), pan, pitch, track, landed, actor.speed)
        if puddle then bus.bank:play("steps", "wet", force * 0.6, pan, pitch) end
    else
        if floor == "grass" then force = force * 0.14 end
        bus.bank:play("steps", floor, force * (0.5 + 0.5 * kinds[kind].gain), pan, pitch)
    end
end

-- Use each rendered foot's contact edge, including turning steps. A new pose is a baseline.
local function contact(bus, world, actor, avatar, track, gain, pan)
    local motion, state = avatar.motion, actor.state
    if state.depth then
        local phase = motion.swimming and motion.swimming.t or 0
        if track.pose == motion and track.free then
            bus.bank:play("steps", "wet", gain*0.84, pan, 0.63)
        elseif state.depth == 0 and actor.speed > 0.15 and track.phase and phase < track.phase then
            bus.bank:play("steps", "wet", gain*0.42, pan, 0.73)
        end
        track.pose, track.free, track.phase = motion, false, phase
        track.toe = nil
        return
    end
    track.phase = nil
    local feet = motion.gait.feet
    local left, right = feet[1].planted, feet[2].planted
    local airborne = motion.leap.height > 0.03
    if track.pose ~= motion then track.toe = nil end
    local toe = track.toe
    if toe and bus.now >= toe.at then
        bus.bank:play("steps", toe.sound, toe.gain, toe.pan, toe.pitch)
        track.toe = nil
    end
    local free = not (state.car or state.bed or state.sitting or state.climb or state.ragdoll)
    if track.pose == motion and track.free and free and not airborne then
        local strike = (left and not track.left) or (right and not track.right)
        if track.air or (strike and actor.speed > 0.15 and bus.now - track.hit >= 0.105) then
            local side = track.air and 0 or left and not track.left and -1 or 1
            if bus.listener == actor then pan = side * 0.10 end
            footfall(bus, world, actor, avatar, gain, pan, track, side)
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
            contact(bus, world, actor, avatar, track, gain, pan)
        else
            bus.people[id] = nil
        end
    end
    for id in pairs(bus.people) do
        if not actors[id] then bus.people[id] = nil end
    end
end
