if not ... then package.path = "./?/init.lua;" .. package.path end

local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Seats = require("games.linden.seats")
local parking = require("games.linden.vehicles.parking")
local City = require("games.linden.scenery.city")
local fixtures = require("games.linden.scenery.city.fixtures")
local layout = Game.layout.withObjects(require("games.linden.placements")({}))
local world = require("engine.world").new(layout)
local abs = math.abs
local count, seats, lights, labels = 0, 0, 0, 0
local cells, sources, signs = {}, 0, 0

-- Test the full rotated footprint, including the two separate poles of each festoon.
local function footprint(item, part)
    local c, s = math.cos(item.yaw), math.sin(item.yaw)
    local u, v = part.x or 0, part.z or 0
    local x, z = item.x + u*c + v*s, item.z + v*c - u*s
    local w, d, h = unpack(part)
    if abs(s) > 0.5 then w, d = d, w end
    local tag = ("%s at %.2f / %.2f"):format(item.kind,x,z)
    local function clear(p, rx, rz)
        return abs(x-p.x) >= w/2 + rx - 0.0001 or abs(z-p.z) >= d/2 + rz - 0.0001
    end
    for i = -1, 1 do
        for j = -1, 1 do
            local a, b = x+i*w/2, z+j*d/2
            assert(Lanes.nearest(a,b) > 1.5, "Verge blocked by " .. tag)
            assert(abs(world:height(a,b) - item.y) < 0.15, "Steep slope at " .. tag)
        end
    end
    for _, lot in ipairs(Atlas.plots) do assert(clear(lot,lot.w/2,lot.d/2), tag) end
    for _, target in pairs(Atlas.targets) do
        assert(clear(target,(target.w or 4)/2,(target.d or 4)/2), tag)
    end
    for _, venue in ipairs(world.objects.venues) do assert(clear(venue,venue.rx,venue.rz), tag) end
    for _, bay in ipairs(parking) do
        local rx, rz = 2.1, 3.2
        if abs(bay.yaw) == 90 then rx, rz = rz, rx end
        assert(clear(bay,rx,rz), tag)
    end
    local found
    world:solids(x-w/2,z-d/2,x+w/2,z+d/2,function(p)
        if p.x == x and p.z == z and p.w == w and p.d == d and p.h == h then
            assert(not found or p == found, "Duplicate collider at " .. tag)
            found = p
        else
            assert(clear(p,p.rx or p.w/2,p.rz or p.d/2), "Overlap at " .. tag)
        end
    end)
    assert(found, "Missing collider at " .. tag)
end

-- Try both sides of a table, or the front of a bench, using the normal interaction.
local function sit(x, z, yaw, dx, dz)
    local c, s = math.cos(yaw), math.sin(yaw)
    local u, v = x + dx*c + dz*s, z + dz*c - dx*s
    if world:blocked(u,v,Game.radius) then return false end
    local player = {x = u, z = v, yaw = yaw, state = {}}
    local seat = Seats.nearest(world,player,{})
    if not seat or abs(seat.x-x)+abs(seat.z-z) > 0.001 then return false end
    Seats.sit(player,seat)
    assert(abs(player.yaw-yaw) < 0.001 and Seats.stand(player,world,{},Game.radius))
    assert(player.x == u and player.z == v)
    return true
end

require("games.linden.scenery.city.plan")(function(kind, x, z, degrees, title)
    local model = fixtures[kind]
    if not model then return end
    local cell = world.grid:at(x,z)
    local item
    for _, p in ipairs(cell.city) do
        if p.kind == kind and p.x == x and p.z == z then
            assert(not item, "Duplicate " .. kind)
            item = p
        end
    end
    local yaw = math.rad(degrees or 0)
    assert(item and item.yaw == yaw and abs(item.y-world:height(x,z)) < 0.001, kind)
    assert(item.model == model and item.title == title, kind)
    count, cells[cell] = count+1, true
    if model.light then sources = sources+1 end
    if model.sign then signs = signs+1 end
    for _, part in ipairs(model.parts or {model}) do footprint(item,part) end
    if not model.seat then return end
    for side = -1, 1, 2 do
        local u, v = x+side*model.seat*math.cos(yaw), z-side*model.seat*math.sin(yaw)
        local a = yaw + (model.table and side*math.pi/2 or 0)
        local ok = model.table and (sit(u,v,a,1.13,0) or sit(u,v,a,-1.13,0))
        assert(ok or not model.table and sit(u,v,a,0,-1.13), ("Blocked seat at %.2f / %.2f"):format(u,v))
        seats = seats+1
    end
end)

local probe = {}
function probe:width(text,size,spacing) return #text*(size*0.68+spacing) end
function probe:sign(text, x, y, z, size)
    assert(#text > 0 and size > 0 and y > world:height(x,z))
    labels = labels+1
end
function probe:light(x, y, z, radius, color, power)
    assert(radius > 0 and power > 0 and y > world:height(x,z))
    lights = lights+1
end
for cell in pairs(cells) do
    City.label({bold = probe, serif = probe}, cell)
    City.glow(probe, cell, 0)
end
assert(lights == 0)
for cell in pairs(cells) do City.glow(probe, cell, 1) end
assert(lights == sources and labels == signs)
assert(lights > 60 and labels == 35 and count >= 500 and seats >= 200)
print(("Squares and streets: %d fixtures, %d seats, %d lights, %d signs"):format(count,seats,lights,labels))
