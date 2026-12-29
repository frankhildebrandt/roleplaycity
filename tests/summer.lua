if not ... then package.path = "./?/init.lua;" .. package.path end

local Game = require("games.linden")
local City = require("games.linden.scenery.city")
local sites = require("games.linden.places.summer")
local Grounds = require("games.linden.places.summer.grounds")
local Atlas = require("games.linden.island.atlas")
local Probe = require("tests.traces_probe")
local world = require("engine.world").new(Game.layout.withObjects(require("games.linden.placements")({})))
Game.prepare(world)

-- Exercise the same placement used by island travel, independently of map registration.
local function crowd(site)
    local players = {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id,"Test")
        assert(Atlas.targets[site.id] == site)
        assert(Game.action(world, p, players, "travel:" .. site.id))
        assert(p.x and world:height(p.x,p.z) > world.terrain.sea + 1 and not world:blocked(p.x,p.z,Game.radius), site.id)
        local limit = id <= 16 and 2 or 11
        assert(math.abs(p.x-site.x) < limit and math.abs(p.z-site.z) < limit, site.id)
        assert(Game.location(world,p) == site.name, site.id)
        for _, other in ipairs(players) do
            assert((p.x-other.x)^2+(p.z-other.z)^2 > (2*Game.radius)^2, site.id)
        end
        players[id] = p
    end
end

local function sit(site, seat)
    local p = Game.spawn(1,"Test")
    local x,z = seat.x+1.13,seat.z
    p.x,p.z = site.x,site.z
    world:move(p,x-p.x,0,Game.radius)
    world:move(p,0,z-p.z,Game.radius)
    assert(math.abs(p.x-x)+math.abs(p.z-z) < 0.001, site.id .. " blocked row")
    local fromX, fromZ = p.x, p.z
    assert(Game.action(world,p,{p},"use") and p.state.sitting, site.id)
    assert(p.x == seat.x and p.z == seat.z and p.yaw == seat.yaw, site.id)
    if site.id == "trau" or site.id == "kino" then
        local y = world:height(p.x,p.z)
        local target = site.id == "trau" and {x=site.x+13,y=y+1.6,z=site.z}
            or {x=site.x+17.5,y=y+4.4,z=site.z}
        assert(world:trace({x=p.x,y=y+1.32,z=p.z}, target) == 1, site.id .. " view obstructed")
    end
    assert(Game.action(world,p,{p},"use") and not p.state.sitting and p.x == fromX and p.z == fromZ)
end

local function inspect(site)
    local seats, lights, models = 0, 0, {}
    local counts = {0,0,0}
    world.grid:visit(site.x-8,site.z-14,site.x+22,site.z+14,function(cell)
        for _, seat in ipairs(cell.seats) do
            if Grounds.at(seat.x,seat.z,0) == site then
                sit(site,seat)
                seats = seats+1
            end
        end
        local tile = {x=cell.x,z=cell.z,city={}}
        for _, item in ipairs(cell.city or {}) do
            if Grounds.at(item.x,item.z,0) == site then
                tile.city[#tile.city+1] = item
                models[item.kind] = (models[item.kind] or 0)+1
                if item.model.light then lights = lights+1 end
            end
        end
        for detail = 0, 2 do
            local probe = Probe.new()
            City.draw(probe,tile,detail)
            if Geometry then
                local g = Geometry.new()
                City.draw(g,tile,detail)
                assert(g:triangles() == probe.triangles, site.id)
            end
            counts[detail+1] = counts[detail+1]+probe.triangles
        end
    end)
    if site.id == "putt" then
        assert(models.summer_lane == 5 and models.summer_tee == 5)
        for _, id in ipairs({"gate","loop","mill","cutter","beacon"}) do assert(models["summer_"..id] == 1) end
    end
    print(("%s: %d seats, %d lights, %d / %d / %d triangles"):format(site.id,seats,lights,unpack(counts)))
    assert(lights >= 2 and counts[1] > counts[2] and counts[2] > counts[3] and counts[3] > 0, site.id)
    assert(counts[1] < 9000 and counts[2] < 4500 and counts[3] < 2000, site.id .. " geometry budget")
    return seats
end

local expected = {trau=12, kino=16, surf=2, segelbar=8, putt=4}
assert(#sites == 5)
for _, site in ipairs(sites) do
    assert(site.x > 2350 and site.z > -3290 and site.z < -490 and site.yaw == math.pi/2, site.id)
    assert(site.id:match("^[a-z]+$") and #site.name > 0 and #site.description > 0)
    crowd(site)
    assert(inspect(site) == expected[site.id], site.id)
    expected[site.id] = nil
end
local length = require("tests.summer_routes")(world,sites)
print(("East coast: %.0f m of trails, %d arrivals"):format(length,Game.capacity*#sites))
