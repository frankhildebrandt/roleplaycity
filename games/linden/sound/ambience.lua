local shore = require("games.linden.island.shore")
local exposure = require("games.linden.island.exposure")
local Wind = require("games.linden.environment.wind")
local Winter = require("games.linden.environment.winter")
local Lightning = require("games.linden.environment.lightning")
local Scanner = require("games.linden.klint.airport.scanner")
local hoists = require("games.linden.sound.hoists")
local max, min, sqrt = math.max, math.min, math.sqrt

-- The coast is a diffuse source, louder under cloud and rain and quiet at lakes and harbours. Its local gradient points inland, so pan toward the opposite side.
local function coast(bus, x, z, cover)
    if (bus.listener.state.depth or 0) > 0 then
        local breath = bus.listener.state.tank and math.sin(bus.now*1.6) or 0
        return bus.bank:loop(3, "nature", "surf", 0.29 + breath*0.045, 0, 0.53)
    end
    local distance = shore(x, z)
    local water = max(0, min(1, (90 - distance) / 78))
    local pan, swell = 0, 0
    if water > 0 then
        swell = (0.22 + 0.78 * exposure(x, z)) * (0.62 + 0.14 * bus.weather[1] + 0.24 * bus.weather[2])
        local dx, dz = shore(x-7, z) - shore(x+7, z), shore(x, z-7) - shore(x, z+7)
        pan = (dx * bus.rightX + dz * bus.rightZ) * 0.62 / max(1, sqrt(dx*dx + dz*dz))
    end
    bus.bank:loop(3, "nature", "surf", cover * water * water * 0.81 * swell, pan)
end

-- Thunder follows the flash at the speed of sound. A near one cracks, a distant one rolls.
local function thunder(bus, climate, seconds, x, z, cover)
    local heard = bus.thunder
    bus.thunder = seconds
    if not climate or not heard or seconds <= heard or seconds - heard > 1 then return end
    Lightning.thunder(climate, heard, seconds, x, z, function(strike)
        local dx, dz, far = strike.x - x, strike.z - z, strike.distance
        local gain = strike.strength * strike.power * math.max(cover, 0.22) / (1 + (far / 900)^2)
        local pan = 0.7 * (dx * bus.rightX + dz * bus.rightZ) / max(1, far)
        bus.bank:play("nature", far < 700 and "crack" or "thunder", 1.6 * gain, pan, 1.1 - 0.2 * strike.power)
    end)
end

-- One door that somebody could hear. "pitch" is lower for a big one.
local function door(bus, world, item, pitch)
    local gain, pan = bus:locate(item, 15)
    if gain <= 0 then return end
    local id = item.id
    local state = world.doorState and world.doorState[id]
    local opened = world.open[id] or (state and state.phase > 0) or false
    local last = bus.doors[id]
    if not last then
        last = {}
        bus.doors[id] = last
    elseif last.opened ~= opened then
        bus.bank:play("action", opened and "open" or "close", gain * 0.81, pan, pitch)
    end
    local switched = item.switchId and world.open[item.switchId] or false
    if last.seen and last.switched ~= switched then
        bus.bank:play("action", "tap", gain * 0.6, pan, switched and 1.1 or 0.95)
    end
    last.opened, last.switched, last.seen = opened, switched, bus.now
end

local function doors(bus, world, player)
    local x, z = player.x, player.z
    local floor = player.state.floor or 0
    world.grid:visit(x-15, z-15, x+15, z+15, function(cell)
        for _, item in ipairs(cell.doors) do
            if (item.floor or 0) == floor then door(bus, world, item, item.automatic and 1.15 or 1) end
        end
        -- Among the switches only a garage has a bay.
        for _, item in ipairs(cell.switches or {}) do
            if item.bay and floor == 0 then door(bus, world, item, 0.6) end
        end
    end)
    for id, last in pairs(bus.doors) do
        if last.seen ~= bus.now then bus.doors[id] = nil end
    end
end

-- One clip covers the whole alarm. Arriving in the middle of it stays silent.
local function scanner(bus, world)
    local active = Scanner.active(world)
    if active and bus.scanner == false then
        local gain, pan = bus:locate(Scanner, 48)
        if gain > 0 then bus.bank:play("action", "alarm", gain*0.8, pan) end
    end
    bus.scanner = active
end

return function(bus, world)
    local player = bus.listener
    local x, z = player.x, player.z
    local cover = player.state.car and 0.26 or (player.state.depth or bus.outside) and 1 or 0.13
    if (player.state.depth or 0) > 0 then cover = 0.03 end
    local seconds = world.environment and world.environment.seconds or bus.now
    local gust = Wind.speed(x, z, seconds, bus.weather)
    bus.bank:loop(1, "nature", "wind", cover * (0.069 + 0.23 * gust), 0.10 * math.sin(bus.now * 0.4), 0.94 + 0.14 * gust)
    bus.bank:loop(2, "nature", "rain", cover * bus.weather[2] * 0.42 * (1 - Winter.cold(world.environment)))
    thunder(bus, world.environment, seconds, x, z, cover)
    coast(bus, x, z, cover)
    doors(bus, world, player)
    scanner(bus, world)
    hoists(bus, world)
end
