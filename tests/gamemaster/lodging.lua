local Holdings = require("tests.holdings")
local Scene = require("tests.gamemaster.scene")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
-- A guest role in the locked flat of the own figure starts and ends on the spot, and no cuffs wait for the next one.
local s = Scene.new()
local sim, world = s.sim, s.sim.world
Stock.all()
local unit = Stock.units["slate-mason-2/3b"]
world.leases:sign("Test:0", unit, math.floor(clock.unix()))
world.leases:lock(world.leases:of("Test:0", unit.id), true)
for _, door in ipairs(Storeys.get(world.objects, unit.building, unit.level).doors) do
    if door.unit == unit and door.closer then
        local inside = door.swing > 0 and 1 or -1
        s:player(1).state.floor = door.floor
        s:put(1, door.x + 1.2 * inside * door.sin, door.z + 1.2 * inside * door.cos)
    end
end
local x, z = s:player(1).x, s:player(1).z
assert(Spot.inside(s:player(1)) == unit)

local function there()
    local player = s:player(1)
    return Spot.inside(player) == unit and math.abs(player.x - x) < 0.01 and math.abs(player.z - z) < 0.01
end
local role = "run role 64 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers"
s:direct(role, "started")
assert(s:player(1).guest and there(), "The guest does not start in front of the door")
local number, bonds = s:player(1).number, sim.service.police.bonds
s:direct("stop role", "ended")
assert(not s:player(1).guest and there(), "The own figure does not come back in front of the door")

-- Somebody else may rent the flat during the role. Then the own figure comes back in front of the door.
local lease = world.leases:of("Test:0", unit.id)
world.leases:finish(lease)
world.leases:forget(lease)
s:direct(role, "started")
world.leases:sign("Ida:0", unit, math.floor(clock.unix()))
s:direct("stop role", "ended")
assert(Spot.inside(s:player(1)) ~= unit)

-- A crash in the middle of a role may leave cuffs and a monitor behind.
bonds.kept[number] = {cuffs = 1, zone = {radius = 50, x = 0, z = 0, place = "Hafen", officer = "Emil", at = 0}}
s:direct(role, "started")
assert(s:player(1).number == number and not s:player(1).state.cuffs and not s:player(1).state.monitor and not bonds.kept[number])
