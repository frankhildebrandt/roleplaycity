-- Return stairs use layers 3 and 4. Each harbour walk stays on layer 3 from the first tread.
local Grid = require("engine.world.grid")
local Floors = require("games.linden.placements.polizei.etagen")
local Lookout = require("games.linden.island.lookout")
local Walkways = require("games.linden.walkways.plan")
local Levels = {}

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
    if level == Walkways.level then
        local site, _, v = Walkways.locate(x, z)
        if site then return Walkways.rise(site, v) end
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
    local layer = world.objects.polizeiFloors and world.objects.polizeiFloors[level]
    local view = setmetatable({base = world, level = level}, {__index = world})
    if layer then
        view.grid = Grid.new(world.grid.size, world.grid.extent, function(cell)
            cell.seats, cell.shops = {}, {}
            layer:populate(cell)
            Lookout.populate(cell)
        end)
    end
    function view:height(x, z)
        return world:height(x, z) + Levels.rise(world.objects, level, x, z)
    end
    world.views[level] = view
    return view
end

-- At either end of the ramp the next storey depends on the side of the central rail.
function Levels.advance(world, player)
    local site, u, v = Walkways.locate(player.x, player.z)
    if site then return Walkways.advance(player, site, u, v) end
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
        if Levels.same(player, other) then result[id] = other end
    end
    return result
end

return Levels
