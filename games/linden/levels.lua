local Parking = require("games.linden.klint.parking.decks")
local Projects = require("games.linden.klint.projects")
-- Klint shares layers 3 and 4 with the return stairs and harbour walks on Lindenholm.
local Buckets = require("engine.world.buckets")
local Grid = require("engine.world.grid")
local Floors = require("games.linden.placements.polizei.etagen")
local Lookout = require("games.linden.island.lookout")
local Walkways = require("games.linden.walkways.plan")
local Route = require("games.linden.klint.expressway.route")
local Station = require("games.linden.klint.kcpd.site")
local Crown = require("games.linden.klint.breakers.crown.site")
local Levels = {}

-- Straight flights share a seat layer. The signed rise belongs to the individual deck.
local function deckAt(objects, x, z)
    if not objects or not objects.upperFloor then return end
    for _, deck in ipairs(objects.upperFloor.decks) do
        local origin = deck.group
        local dx, dz = x - origin.x, z - origin.z
        local u, v = dx*origin.c - dz*origin.s, dx*origin.s + dz*origin.c
        if u >= deck.left and u <= deck.right and v >= deck.back and v <= deck.front then return deck end
    end
end

local function deckPitch(objects, x, z)
    local deck = deckAt(objects, x, z)
    return deck and deck.pitch or Floors.pitch
end

function Levels.storey(objects)
    if not objects.upperFloor then
        local layer = {floor = 1, seats = Buckets.new(objects.size), decks = {}}
        function layer.height(x, z)
            return objects.height(x, z) + deckPitch(objects, x, z)
        end
        objects.upperFloor = setmetatable(layer, {__index = objects})
    end
    return objects.upperFloor
end

-- The floor spans rooms and walks but never the open courtyard between them.
function Levels.deck(group, left, right, back, front, pitch)
    local decks = group.world.decks
    decks[#decks+1] = {group = group, left = left, right = right, back = back, front = front,
                      pitch = pitch or Floors.pitch}
end

-- The pivot is on the other storey. Local +Z points back to the ground floor.
function Levels.flight(objects, item, halfWidth, landing, run)
    objects.flights = objects.flights or {}
    table.insert(objects.flights, {item = item, halfWidth = halfWidth, landing = landing, run = run,
                                   pitch = deckPitch(objects, item.x, item.z)})
end

local function progress(objects, x, z)
    if not objects or not objects.flights then return end
    for _, flight in ipairs(objects.flights) do
        local item = flight.item
        local dx, dz = x - item.x, z - item.z
        local width = (dx*item.c - dz*item.s) / item.scale^2
        local down = (dx*item.s + dz*item.c) / item.scale^2 - flight.landing
        if math.abs(width) < flight.halfWidth and down > -1 and down < flight.run + 1 then
            return math.max(0, math.min(1, 1 - down/flight.run)), flight.pitch
        end
    end
end

-- At a flyover the same coordinates can support two different road surfaces.
function Levels.road(level, x, z)
    local y = Parking.height(level,x,z)
    if y then return y end
    if level == Route.level or level == Route.lower then return Route.deck(x, z, level) end
end

local function klintHeight(level,x,z)
    if level>0 then return Crown.height(level,x,z) or Station.height(level,x,z) or Projects.height(level,x,z) or Levels.road(level,x,z) end
end

-- The storey in Klint whose floor lies next below this height, or the ground.
function Levels.below(x, z, y)
    local found, level = -math.huge, 0
    for n = 1, 6 do
        local floor = klintHeight(n, x, z)
        if floor and floor <= y + 0.05 and floor > found then found, level = floor, n end
    end
    return level
end

-- The walking surface of one storey in Klint, for lines of sight from the storey below.
function Levels.surface(level, x, z)
    if z > 10000 then return klintHeight(level, x, z) end
end

-- Validate props and saved positions against the same rotated layout.
function Levels.supports(objects, level, x, z)
    if z > 10000 then return klintHeight(level,x,z) ~= nil end
    if not objects or not objects.upperFloor then return false end
    local rise = progress(objects, x, z)
    if rise then return (level == 3 and rise > 0 and rise < 1) or (level == 1 and rise == 1) end
    return level == 1 and deckAt(objects, x, z) ~= nil
end

function Levels.same(a, b)
    return (a.state.floor or 0) == (b.state.floor or 0)
end

-- Switch on the flat approach, inside the rail ends. Walking under a flight must never start a climb.
local function stairs(objects, x, z)
    local site, u, depth = Lookout.locate(x, z)
    if site then
        local distance = depth + Lookout.half
        local entering
        if math.abs(u) < Lookout.lane and depth < 0 then entering = distance > -0.25 end
        return Lookout.pitch(site), u < 0, distance / (2 * Lookout.half), entering
    end
    if not objects or not objects.polizeiSites then return Floors.pitch end
    u, depth = Floors.locate(objects, x, z)
    if not u then return Floors.pitch end
    local entering
    if u < -4.32 and depth <= 5.93 then entering = depth > Floors.start end
    return Floors.pitch, u < Floors.centre, (depth - Floors.start) / (Floors.finish - Floors.start), entering
end

function Levels.rise(objects, level, x, z)
    if not level or level == 0 then return 0 end
    if z > 10000 then
        local deck = klintHeight(level,x,z)
        return deck and deck - objects.height(x, z) or 0
    end
    if level == Walkways.level then
        local site, _, v = Walkways.locate(x, z)
        if site then return Walkways.rise(site, v) end
    end
    if level == 1 then
        local deck = deckAt(objects, x, z)
        if deck then return deck.pitch end
    elseif level == 3 then
        local rise, pitch = progress(objects, x, z)
        if rise then return rise * pitch end
    end
    local pitch, left, t = stairs(objects, x, z)
    if level <= 2 then return level * pitch end
    if not t then return (level - 3) * pitch end
    t = math.max(0, math.min(1, t))
    return (level - 3 + (left and 1 - t/2 or t/2)) * pitch
end

-- Share vertical collision boxes and open doors. Only the seats and walking height change.
function Levels.view(world, level)
    if not level or level == 0 then return world.base or world end
    if world.level == level then return world end
    world = world.base or world
    world.views = world.views or {}
    if world.views[level] then return world.views[level] end
    local station = world.objects.polizeiFloors and world.objects.polizeiFloors[level]
    local upper = level == 1 and world.objects.upperFloor
    local layer = station or upper
    local view = setmetatable({base = world, level = level}, {__index = world})
    if layer then
        view.grid = Grid.new(world.grid.size, world.grid.extent, function(cell)
            -- The harbour walks on layer three use the original street grid with its guard rails.
            if level == Walkways.level and cell.z < 10000 then return world.grid.generate(cell) end
            cell.seats, cell.shops = {}, {}
            layer:populate(cell)
            if station and upper then
                for _, seat in ipairs(upper.seats:at(cell.x, cell.z) or {}) do
                    cell.seats[#cell.seats + 1] = seat
                end
            end
            Lookout.populate(cell)
            if cell.z > 10000 then Projects.storey(cell, level) end
        end)
    end
    if level == Route.level or level == Route.lower then
        Route.attach(view, world)
        local drive = view.blocked
        function view:blocked(x,z,radius,player)
            if Crown.inside(x,z) or Station.inside(x,z) or Projects.height(level,x,z) then return world.blocked(self,x,z,radius,player) end
            return drive(self,x,z,radius,player)
        end
    end
    function view:height(x, z)
        if z > 10000 then return klintHeight(level,x,z) or world:height(x, z) end
        return world:height(x, z) + Levels.rise(world.objects, level, x, z)
    end
    world.views[level] = view
    return view
end

-- Straight flights use landing height. Return stairs use the side of the central rail.
function Levels.advance(world, player, previousZ, previousX)
    if player.z > 10000 then
        if Crown.inside(player.x,player.z) then return Crown.advance(player,previousZ,previousX) end
        if Station.inside(player.x,player.z) then return Station.advance(player,previousZ) end
        if Projects.advance(player,previousZ,previousX) then return end
        return Route.advance(player)
    end
    local site, u, v = Walkways.locate(player.x, player.z)
    if site then return Walkways.advance(player, site, u, v) end
    local rise = progress(world.objects, player.x, player.z)
    if rise then
        if rise > 0 and rise < 1 then
            player.state.floor = 3
        elseif player.state.floor == 3 then
            player.state.floor = rise
        end
        return
    end
    local _, left, _, entering = stairs(world.objects, player.x, player.z)
    if entering == nil then return end
    local level = player.state.floor or 0
    if level > 2 then
        if not entering then level = level - (left and 2 or 3) end
    elseif entering then
        if left and level > 0 then level = level + 2 end
        if not left and level < 2 then level = level + 3 end
    end
    player.state.floor = level
end

function Levels.peers(player, players)
    local result = {}
    for id, other in pairs(players) do
        if Levels.same(player, other) and not other.flight then result[id] = other end
    end
    return result
end

return Levels
