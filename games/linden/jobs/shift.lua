-- What somebody may do for the jobs. The server keeps the ranks of a figure with the player: `rank` is the one somebody works
-- with, off duty that of the first job, and `others` belong to all further jobs.
local Shift = {}

-- The first rank that passes a test. Doors and cars of every job count, whether somebody is on duty or not.
function Shift.find(player, test)
    if player.rank and test(player.rank) then return player.rank end
    for _, rank in ipairs(player.others or {}) do if test(rank) then return rank end end
end

-- The rank in one job.
function Shift.rank(player, job)
    return Shift.find(player, function(rank) return rank.job == job end)
end

-- Whether a job of this station gives somebody a right, also off duty.
function Shift.staff(player, base, right)
    return Shift.find(player, function(rank) return rank.job.base == base and rank:may(right) end) ~= nil
end

-- The rank somebody works with right now. A figure without a connection, see Simulation:part, does not work.
local function working(player)
    return player.state.duty and not player.absent and player.rank or nil
end

function Shift.may(player, right)
    local rank = working(player)
    return rank ~= nil and rank:may(right)
end

-- The station somebody works for right now, or 0 for a job without one.
function Shift.base(player)
    local rank = working(player)
    return rank and rank.job.base
end

function Shift.desk(player)
    local rank = working(player)
    return rank and rank:desk()
end

-- Whether somebody works in this job right now.
function Shift.works(player, job)
    return player.state.duty ~= nil and player.rank ~= nil and player.rank.job == job
end

-- Whether a job lets somebody take the wheel. Cars of a pool belong to one job, the ambulances to every clinic.
function Shift.drives(car, player)
    if car.station then return Shift.staff(player, car.station, "cars") end
    return not car.job or Shift.find(player, function(rank) return rank.job.id == car.job and rank:may("cars") end) ~= nil
end

return Shift
