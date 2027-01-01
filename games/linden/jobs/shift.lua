-- What somebody on duty may do. The server keeps the rank of a figure as `player.rank`, also while it is off duty.
local Shift = {}

function Shift.may(player, right)
    return player.state.duty ~= nil and player.rank ~= nil and player.rank:may(right)
end

-- The station somebody works for right now, or 0 for a job without one.
function Shift.base(player)
    return player.state.duty and player.rank and player.rank.job.base or nil
end

function Shift.desk(player)
    return player.state.duty and player.rank and player.rank:desk() or nil
end

-- Whether the job lets somebody take the wheel. Cars of a pool belong to one job, the ambulances to every clinic.
function Shift.drives(car, player)
    local rank = player.rank
    if car.base then return rank ~= nil and rank.job.base == car.base and rank:may("cars") end
    return not car.job or rank ~= nil and rank.job.id == car.job and rank:may("cars")
end

return Shift
