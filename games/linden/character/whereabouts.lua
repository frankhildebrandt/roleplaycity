local Ladder = require("games.linden.walkways.ladder")
local Litter = require("games.linden.aid.litter.numbers")
-- Where a saved figure stands again: the floor, the place and, for somebody on a seat, the place to get up at.
local Whereabouts = {}

-- The first field that keeps a point from being saved.
local function fault(point)
    if not point then return "missing" end
    for _, field in ipairs({"x", "z", "yaw"}) do
        if type(point[field]) ~= "number" or not (math.abs(point[field]) < math.huge) then return field end
    end
    return math.abs(point.yaw) > math.pi and "yaw" or nil
end

-- Round-trip doubles exactly, including positions touching a wall or stair rail.
local function line(point)
    return ("%.17g %.17g %.17g"):format(point.x, point.z, point.yaw)
end

function Whereabouts.read(text)
    local x, z, yaw = text:match("^(%S+) (%S+) (%S+)$")
    local point = {x = tonumber(x), z = tonumber(z), yaw = tonumber(yaw)}
    if not fault(point) then return point end
end

-- Cars, beds, ladders, flights and water are no places to come back to. Each of them has left a better one.
local function shelter(player, floor)
    local state = player.state
    if state.climb then return Ladder.exit(state) end
    if player.shore then return player.shore, 0 end
    if player.flight then return player.flight, player.flight.floor end
    if state.car or state.bed then return player.standing, floor end
end

-- Somebody unconscious lies on the ground or on a stretcher and nowhere else.
local function misplaced(player)
    local state = player.state
    return player.economy.rest > 0 and (not state.ragdoll or state.sitting or state.climb
        or state.bed and not Litter.lying(state))
end

-- Return the floor, the place and the way to get up. Without a place to save, return nothing and the field at fault.
function Whereabouts.describe(player)
    local state, standing = player.state, player.standing
    local floor = state.floor
    if (state.car or Litter.lying(state)) and standing and standing.floor then floor = standing.floor end
    if type(floor) ~= "number" or floor % 1 ~= 0 or floor < 0 or floor > 6 then return nil, "place floor" end
    local wrong = fault(player)
    if wrong then return nil, "place " .. wrong end
    wrong = state.sitting and fault(standing)
    if wrong then return nil, "place exit " .. wrong end
    if misplaced(player) then return nil, "place unconscious" end
    local temporary = state.car or state.bed or state.climb or player.flight or player.shore
    if not temporary then return floor, line(player), state.sitting and line(standing) or "-" end
    local spot, level = shelter(player, floor)
    wrong = fault(spot)
    if wrong then return nil, "place shelter " .. wrong end
    return level, line(spot), "-"
end

-- The place in an older record of any version, on both feet.
function Whereabouts.last(record)
    local floor, place, exit = record:match("^[^\n]* ([0-6])\n([^\n]+)\n([^\n]+)\n")
    return tonumber(floor), exit == "-" and place or exit, "-"
end

return Whereabouts
