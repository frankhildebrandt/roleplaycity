-- Values 0..2 are storeys. Values 3 and 4 identify the two return staircases.
local Grid = require("engine.world.grid")
local Floors = require("games.linden.placements.polizei.etagen")
local Linden = require("games.linden")
local Levels = {state = {}, voice = setmetatable({}, {__index = Linden.voice})}

-- A single extra character keeps even a waving caller inside the 32-byte state budget.
function Levels.state.encode(state)
    return tostring(state.floor or 0) .. Linden.state.encode(state)
end

function Levels.state.decode(code)
    if not code:match("^[0-4]") then return end
    local state = Linden.state.decode(code:sub(2))
    if state then state.floor = tonumber(code:sub(1, 1)) end
    return state
end

function Levels.rise(objects, level, x, z)
    if level <= 2 then return level * Floors.pitch end
    local u, depth = Floors.locate(objects, x, z)
    if not u then return (level - 3) * Floors.pitch end
    local t = math.max(0, math.min(1, (depth - Floors.start)/(Floors.finish - Floors.start)))
    local fraction = u < Floors.centre and 1 - t/2 or t/2
    return (level - 3 + fraction) * Floors.pitch
end

-- Each upper floor shares every vertical collision box, but exposes only its own seats.
function Levels.view(world, level)
    if not level or level == 0 then return world end
    world.polizeiViews = world.polizeiViews or {}
    if world.polizeiViews[level] then return world.polizeiViews[level] end
    local layer = world.objects.polizeiFloors[level]
    local view = setmetatable({}, {__index = world})
    if layer then
        view.grid = Grid.new(world.grid.size, world.grid.extent, function(cell)
            cell.seats, cell.shops = {}, {}
            layer:populate(cell)
        end)
    end
    function view:height(x, z)
        return world:height(x, z) + Levels.rise(world.objects, level, x, z)
    end
    world.polizeiViews[level] = view
    return view
end

local function nextFloor(level, u, depth)
    if not u or u >= -4.32 or depth > 5.93 then return level end
    local left = u < Floors.centre
    if level > 2 then
        if depth <= Floors.start then return level - (left and 2 or 3) end
    elseif depth > Floors.start then
        if left and level > 0 then return level + 2 end
        if not left and level < 2 then return level + 3 end
    end
    return level
end

function Levels.step(world, player, move, dt)
    local level = player.state.floor or 0
    Linden.step(Levels.view(world, level), player, move, dt)
    if player.speed > 0 then
        player.state.floor = nextFloor(level, Floors.locate(world.objects, player.x, player.z))
    end
end

function Levels.peers(player, players)
    local result = {}
    for id, other in pairs(players) do
        if (other.state.floor or 0) == (player.state.floor or 0) then result[id] = other end
    end
    return result
end

-- Bind the pause to an occupied WC, even in a rotated or duplicated station.
function Levels.onBreak(world, player)
    if not player.state.sitting or player.state.floor ~= 1 then return false end
    for _, wc in ipairs(world.objects.polizeiFloors[1].breaks) do
        if (wc.x-player.x)^2 + (wc.z-player.z)^2 < .25^2 then return true end
    end
    return false
end

function Levels.voice.gain(world, a, b)
    if (a.state.floor or 0) ~= (b.state.floor or 0) then return 0 end
    if Levels.onBreak(world, a) or Levels.onBreak(world, b) then return 0 end
    return Linden.voice.gain(Levels.view(world, a.state.floor), a, b)
end

return Levels
