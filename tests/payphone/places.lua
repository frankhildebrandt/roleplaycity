-- Every public telephone can be reached from its front and only from there.
local Game = require("games.linden")
local Booths = require("games.linden.payphone.booths")
local Sites = require("games.linden.payphone.sites")
local world = require("engine.world").new(Game.layout)
local guest = Game.spawn(1, "Robin")

local function stand(site, ahead, aside)
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    guest.x, guest.z = site.x + ahead*s + (aside or 0)*c, site.z + ahead*c - (aside or 0)*s
    return Sites.at(world, guest)
end

-- A figure finds room in front, and neither behind the wall nor two steps away does the telephone answer.
local function check(site)
    local place = ("%s at %.2f / %.2f"):format(Sites.name(site), site.x, site.z)
    local found = stand(site, 1.1)
    assert(found and Sites.same(found, site), place)
    assert(not world:blocked(guest.x, guest.z, Game.radius), place .. " is blocked")
    assert(Sites.holds(world, guest, site))
    assert(not stand(site, -1), place .. " works from behind")
    assert(not stand(site, 2.2), place .. " works from afar")
    assert(not Sites.holds(world, guest, site))
    local other = stand(site, 1.1, 1.1)
    assert(not other or not Sites.same(other, site), place .. " works from the side")
end

assert(#Sites.walls == 5 and #Booths >= 3)
for _, site in ipairs(Sites.walls) do check(site) end
for _, booth in ipairs(Booths) do
    check(booth)
    assert(booth.id and booth.id >= 1e10, "A booth needs its replicated bit")
end

-- The booths of Klint are part of its streets.
local count = 0
for x = -400, 1300, 48 do
    for z = 11500, 13100, 48 do
        local cell = world.grid:at(x, z)
        for _, item in ipairs(cell and cell.furniture or {}) do
            if item.kind == "phone" then
                count = count + 1
                check(item)
            end
        end
    end
end
assert(count >= 15, count)

-- What a car has knocked over is out of order until it stands again. Nobody telephones with full hands, from a seat or
-- from another floor.
local booth = Booths[1]
assert(stand(booth, 1.1) == booth)
world.open[booth.id] = true
assert(not Sites.at(world, guest) and not Sites.holds(world, guest, booth))
world.open[booth.id] = nil
assert(Sites.at(world, guest) == booth)
for field, value in pairs({cuffs = true, carry = 1, car = 1, sitting = true, depth = 1, floor = 1, ragdoll = true}) do
    guest.state[field] = value
    assert(not Sites.at(world, guest), field)
    guest.state[field] = nil
end
print(("%d public telephones can be reached from the front"):format(count + #Booths + #Sites.walls))
