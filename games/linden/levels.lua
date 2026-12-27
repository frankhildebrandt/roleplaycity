-- Storeys 0..2 are connected by return staircases 3 and 4.
local Grid = require("engine.world.grid")
local Floors = require("games.linden.placements.polizei.etagen")
local Levels = {}

function Levels.same(a, b)
    return (a.state.floor or 0) == (b.state.floor or 0)
end

function Levels.rise(objects, level, x, z)
    if not level or level == 0 then return 0 end
    if level <= 2 then return level * Floors.pitch end
    local u, depth = Floors.locate(objects, x, z)
    if not u then return (level - 3) * Floors.pitch end
    local t = math.max(0, math.min(1, (depth - Floors.start) / (Floors.finish - Floors.start)))
    local fraction = u < Floors.centre and 1 - t/2 or t/2
    return (level - 3 + fraction) * Floors.pitch
end

-- Share vertical collision boxes and open doors. Only the seats and walking height change.
function Levels.view(world, level)
    if not level or level == 0 then return world.base or world end
    if world.level == level then return world end
    world = world.base or world
    world.views = world.views or {}
    if world.views[level] then return world.views[level] end
    local layer = world.objects.polizeiFloors[level]
    local view = setmetatable({base = world, level = level}, {__index = world})
    if layer then
        view.grid = Grid.new(world.grid.size, world.grid.extent, function(cell)
            cell.seats, cell.shops = {}, {}
            layer:populate(cell)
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
    if not world.objects or not world.objects.polizeiSites then return end
    local u, depth = Floors.locate(world.objects, player.x, player.z)
    if not u or u >= -4.32 or depth > 5.93 then return end
    local left, level = u < Floors.centre, player.state.floor or 0
    if level > 2 then
        if depth <= Floors.start then level = level - (left and 2 or 3) end
    elseif depth > Floors.start then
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

function Levels.onBreak(world, player)
    if not player.state.sitting or player.state.floor ~= 1 then return false end
    for _, wc in ipairs(world.objects.polizeiFloors[1].breaks) do
        if (wc.x-player.x)^2 + (wc.z-player.z)^2 < 0.25^2 then return true end
    end
    return false
end

return Levels
