local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local Houses = require("games.linden.klint.houses")
local Collision = require("games.linden.vehicles.collision")
local world = require("engine.world").new(Game.layout)
local fleet = {world=world, list={}}
local player = Game.spawn(1,"Nora")
local terrain = world.terrain
player.x,player.z = Plan.stops[1].x,Plan.stops[1].z

for _, target in ipairs(Plan.stops) do
    assert(Game.action(world,player,{player},"travel:"..target.id),target.name)
    assert(Game.location(world,player) == target.name, target.name .. " · " .. Game.location(world,player))
end

-- Compare the submerged bed to the playable deck on both lanes and both footpaths.
local sample = terrain.sampler()
for _, bridge in ipairs(Plan.bridges) do
    local x,z = bridge.x,bridge.z
    local bed, cover = terrain.sample(x,z)
    assert(cover == "sea" and bed < terrain.sea and terrain.blocked(x,z+15.5))
    for side = -1, 1, 2 do
        assert(world:blocked(x,z+side*9.14,Game.radius))
        local walker = {x=x-96,z=z+side*7.6}
        world:move(walker,192,0,Game.radius)
        assert(math.abs(walker.x-x-96)<0.001,bridge.name.." "..walker.x.." "..walker.z)
        for u = x-96, x+96 do
            local lane = z+side*2.7
            local y = terrain.height(u,lane)
            assert(y>=0.03 and y<=0.052 and sample(u,lane)==y,bridge.name)
            if math.abs(u-x)<80 then assert(terrain.height(u,z+side*8.5)==0.11,bridge.name) end
            assert(not Collision.blocked(fleet,{},u,0,lane,side*math.pi/2),bridge.name)
        end
    end
end

-- Exercise both traffic directions and sidewalks all the way through each landing.
local function traverse(a,b,name)
    local dx,dz = b.x-a.x,b.z-a.z
    local length = math.sqrt(dx*dx+dz*dz)
    if length == 0 then return end
    local u,v = dx/length,dz/length
    local n = math.ceil(length)
    for side = -1,1,2 do
        local yaw = math.atan2(side*u,side*v)
        for i = 0,n do
            local x,z = a.x+dx*i/n,a.z+dz*i/n
            local wx,wz = x+side*v*4.05,z-side*u*4.05
            local cx,cz = x+side*v*1.7,z-side*u*1.7
            assert(not world:blocked(wx,wz,Game.radius),name.." pedestrian "..wx..","..wz)
            assert(not Collision.blocked(fleet,{},cx,0,cz,yaw),name.." car "..cx..","..cz)
        end
    end
end

local routes = {}
for _, link in ipairs(Plan.links) do
    local a,b = link.a,link.b
    local x,z = (a.x+b.x)/2,(a.z+b.z)/2
    local yaw = math.atan2(b.x-a.x,b.z-a.z)
    local bed, cover = terrain.sample(x,z)
    assert(cover == "sea" and bed < terrain.sea and sample(x,z) == 0.049,link.name)
    for side = -1,1,2 do
        assert(world:blocked(x+side*5.79*math.cos(yaw),z-side*5.79*math.sin(yaw),Game.radius),link.name)
    end
    local route = Plan.district(a.x,a.z).." to "..Plan.district(b.x,b.z)
    routes[route] = true
    traverse(a,b,link.name)
end
assert(#Plan.links == 3 and routes["Crown Point to Ironhook"] and routes["Crown Point to The Breakers"])
assert(routes["Cinder Works to Ironhook"] and terrain.blocked(408,12840))
for _, lane in ipairs(require("games.linden.klint.lanes.roads").lanes) do
    for i = 2,#lane.path do traverse(lane.path[i-1],lane.path[i],lane.name) end
end

local shops, seats, park, yards, houses = {},0,0,0,0
local shopfronts, chimneys, grates = 0, 0, 0
local checkSoundcheck = require("tests.klint_soundcheck")
local soundchecks = 0
local bounds = Plan.bounds
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _, item in ipairs(cell.furniture or {}) do
        if item.kind == "soundcheck" then
            checkSoundcheck(cell,item)
            soundchecks = soundchecks+1
        end
    end
    if cell.style == "park" then
        park = park+1
        seats = seats+#cell.seats
    end
    if cell.freight then yards = yards+1 end
    for _, plume in ipairs(cell.plumes or {}) do
        if plume.y > 1 then chimneys = chimneys+1 else grates = grates+1 end
    end
    for _, b in ipairs(cell.oldtown or {}) do
        houses = houses+1
        if not (b.rebuilt or b.residents) then assert(world:blocked(b.x,b.z,Game.radius)==(not b.interior)) end
        assert(Plan.shore(b.x,b.z) > 0)
        if b.shop then
            assert(not shops[b.shop.name],b.shop.name)
            shops[b.shop.name] = true
            local d = b.d/2+1.6
            assert(not world:blocked(b.x+b.sin*d,b.z+b.cos*d,Game.radius),b.shop.name)
        end
    end
    for _, b in ipairs(cell.houses) do
        if b.store then shopfronts = shopfronts+1 end
        houses = houses+1
        -- Morrow's kitchen aisle now passes straight through the centre of its lot.
        if b.store and b.store.mark=="fork" then
            assert(b.d>23 and b.w>18 and not world:blocked(b.x,b.z,Game.radius))
            assert(world:blocked(b.x,b.store.origin.z-23.1,Game.radius))
        elseif b.store and b.store.till then
            local back = require("games.linden.klint.houses.rook_rooms").back
            assert(b.d>back and b.w>14 and not world:blocked(b.x,b.store.origin.z-back+1,Game.radius))
            assert(world:blocked(b.x,b.store.origin.z-back-0.1,Game.radius))
        elseif not b.rebuilt then
            assert(world:blocked(b.x,b.z,Game.radius))
        end
        if b.shop then
            assert(not shops[b.shop.name],b.shop.name)
            shops[b.shop.name] = true
            assert(not world:blocked(b.x,b.z+b.facing*(b.d/2+0.6),Game.radius),b.shop.name)
        end
    end
end)
for _, list in pairs(Houses.shops) do
    for _, shop in ipairs(list) do assert(shops[shop.name],shop.name) end
end
for _, shop in ipairs(require("games.linden.klint.oldtown.shops")) do assert(shops[shop.name],shop.name) end
assert(houses > 1400)
assert(soundchecks == 5)
assert(shopfronts == #require("games.linden.klint.stores") and chimneys > 0 and grates > 0,
    "Storefronts, chimneys and street steam must coexist on Klint")
assert(park == 32 and seats >= 40 and yards == 8)
assert(world:blocked(408,11880,Game.radius) and not world:blocked(408,11839,Game.radius))
print(("Klint · %d buildings, %d seats, %d bridges"):format(houses,seats,#Plan.bridges+#Plan.links))
require("tests.klint_junctions")
require("tests.klint_bends")
require("tests.klint_signals")(world)
require("tests.klint_signal_head")
require("tests.klint_markings")
require("tests.klint_wear")
require("tests.klint_footing")
require("tests.klint_park")
require("tests.klint_gutter")
require("tests.klint_verge")
require("tests.klint_quarter_details")
require("tests.klint_canopy")
require("tests.klint_ads")(world)
require("tests.klint_facades")
require("tests.klint_plinth")
require("tests.klint_stoops")
require("tests.klint_collision")
require("tests.klint_windows")
require("tests.klint_window_rows")
require("tests.klint_home_light")
require("tests.klint_addresses")(world)
require("tests.klint_scenes")(world)
require("tests.klint_trees")(world)
require("tests.klint_streetlife")(world)
require("tests.klint_planting")(world)
require("tests.klint_clothing")
require("tests.klint_arcade")
require("tests.klint_worktops")
require("tests.klint_expressway")
require("tests.klint_local")
require("tests.klint_stores")
require("tests.klint_transit")
require("tests.klint_stop_boards")
require("tests.klint_rental")
require("tests.klint_fuel")(world)
require("tests.klint_landings")(world)
require("tests.klint_waterfront")
require("tests.klint_quayside")
require("tests.klint_vessels")
require("tests.klint_quay_finish")
require("tests.klint_breakers")(world)
require("tests.klint_breakers_elevation")
require("tests.klint_breakers_traces")
require("tests.klint_gardens")(world)
require("tests.klint_lots")(world)
require("tests.klint_garage")
require("tests.klint_lobby")(world)
require("tests.klint_kcpd")
require("tests.klint_crown")
require("tests.klint_flint")(world)
require("tests.klint_hospital")(world)
require("tests.klint_slabs")
require("tests.klint_civic")(world)
require("tests.klint_community")(world)
require("tests.klint_sides")
require("tests.klint_wharf")
require("tests.klint_salons")(world)
require("tests.klint_hospitality")(world)
require("tests.klint_clubs")(world)
require("tests.klint_club_street")(world)
require("tests.klint_club_arrivals")(world)
require("tests.klint_club_voice")(world)
require("tests.klint_club_bars")
require("tests.klint_club_shelves")
require("tests.klint_club_lights")
require("tests.klint_club_leaves")(world)
require("tests.klint_club_halls")(world)
require("tests.klint_ruby_rooms")(world)
require("tests.klint_ruby_loft")(world)
require("tests.klint_curtains")
require("tests.klint_finch_bar")
require("tests.klint_hotels")(world)
require("tests.klint_motors")(world)
require("tests.klint_wet_streets")(world)
require("tests.klint_parking")(world)
require("tests.klint_parking_wear")
require("tests.klint_room_lamps")(world)
require("tests.klint_far_rooms")
require("tests.klint_arrival_detail")
