-- Which recipients hang on the board: stations with somebody on duty come first, then places where people are right now,
-- and among equals whoever waited longest for a parcel. Nobody is sent to a locked door.
local Goals = require("games.linden.errands.goals")
local Shift = require("games.linden.jobs.shift")
local Terms = require("games.linden.errands.terms")
-- How far around a recipient people count, in metres. A station is a large building.
local Offers = {radius = 20, station = 60}

-- The people on duty who are at the recipient right now. The clinic and the police also work on the other island.
function Offers.crew(sim, goal, courier)
    local crew = {}
    if not goal.base then return crew end
    sim.interest:near(goal, Offers.station, function(player)
        if player ~= courier and Shift.base(player) == goal.base then crew[#crew + 1] = player end
    end)
    return crew
end

local function company(sim, goal, courier)
    local found = false
    sim.interest:near(goal, Offers.radius, function(player)
        found = found or player ~= courier and player.created and (player.state.floor or 0) == 0
    end)
    return found
end

-- The names of the best recipients. A "+" marks a station with people on duty, which the hotlines show to everybody
-- anyway. That others are somewhere only moves a place forward.
function Offers.list(exchange, courier, served)
    local entries = {}
    for index, goal in ipairs(Goals) do
        if not Goals.closed(exchange.sim.world, goal) then
            local crew = #Offers.crew(exchange.sim, goal, courier) > 0
            local rank = crew and 2 or company(exchange.sim, goal, courier) and 1 or 0
            entries[#entries + 1] = {goal = goal, crew = crew, index = index, served = served[goal.id] or -1, rank = rank}
        end
    end
    table.sort(entries, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        if a.served ~= b.served then return a.served < b.served end
        return a.index < b.index
    end)
    local rows = {}
    for i = 1, Terms.offers do rows[i] = entries[i].goal.id .. (entries[i].crew and "+" or "") end
    return rows
end

return Offers
