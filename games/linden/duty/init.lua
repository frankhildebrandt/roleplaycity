local Catalog = require("games.linden.jobs.catalog")
local Locks = require("games.linden.jobs.locks")
local Pool = require("games.linden.jobs.pool")
local Roster = require("games.linden.jobs.roster")
local Rooms = require("games.linden.duty.rooms")
local Shift = require("games.linden.jobs.shift")
local KCPD = require("games.linden.duty.kcpd")
local Duty = {}

function Duty.prepare(world)
    local path = os.getenv("RPC_ROSTER")
    local profiles = os.getenv("RPC_PROFILES")
    world.jobs = Catalog.new()
    world.roster = Roster.new(world.jobs, path or (profiles and profiles .. "/fraktionen.txt"))
    world.locks, world.pool = Locks.new(world, world.jobs), Pool.new(world, world.jobs)
end

-- Read everything about the jobs. Only then the first change may follow.
function Duty.load(world, database)
    world.roster:load(database)
    world.locks:load(database)
    world.pool:load(database)
end

-- The rank somebody can begin a shift with at this spot, if need be only in one job. In a locker room its own station
-- comes before a job without one.
local function choose(player, number)
    local room = Rooms.at(player) or 0
    local function fits(base)
        return Shift.find(player, function(rank)
            return rank.job.base == base and rank:may("duty") and (not number or rank.job.id == number)
        end)
    end
    return fits(room) or fits(0)
end

-- Clients supply only the verb and maybe the job. Position, rank and previous clothes belong to the server. A station
-- changes in its locker room, everybody else begins the shift anywhere. A shift ends where it may begin.
function Duty.toggle(world, player, action)
    local state, number = player.state, tonumber(action:match("^duty:(%d+)$"))
    if state.sitting or state.bed or state.carry or state.activity or state.lift or state.ragdoll then return false end
    local rank = state.duty and player.rank or choose(player, number)
    if not rank or not rank:may("duty") or number and rank.job.id ~= number then return false end
    if rank.job.base > 0 and Rooms.at(player) ~= rank.job.base then return false end
    if action == "vest" then
        local kit = KCPD.kit(player)
        if not kit then return false end
        state.vest = kit < #KCPD.vests and kit + 1 or nil
        return true
    end
    state.duty = not state.duty and rank:dress() or nil
    world.roster:shift(Roster.figure(player), state.duty and rank)
    world.roster:check(player)
    return true
end

return Duty
