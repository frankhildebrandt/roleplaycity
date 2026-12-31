local Catalog = require("games.linden.jobs.catalog")
local Locks = require("games.linden.jobs.locks")
local Pool = require("games.linden.jobs.pool")
local Roster = require("games.linden.jobs.roster")
local Ranks = require("games.linden.duty.ranks")
local Rooms = require("games.linden.duty.rooms")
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

-- Clients supply only the verb. Position, job, rank and previous clothes belong to the server. A station changes in its
-- locker room, everybody else begins the shift anywhere.
function Duty.toggle(world, player, action)
    local state, rank = player.state, player.rank
    if state.sitting or state.bed or state.carry or state.activity or state.lift or state.ragdoll then return false end
    if not rank or not rank:may("duty") then return false end
    if rank.job.base > 0 and Rooms.at(player) ~= rank.job.base then return false end
    if action == "vest" then
        local kit = KCPD.kit(player)
        if not kit then return false end
        state.vest = kit < #KCPD.vests and kit + 1 or nil
    elseif state.duty then
        state.duty, state.vest = nil, nil
    else
        state.duty = rank:dress()
    end
    world.roster:shift(Roster.figure(player), state.duty == Ranks.plain and rank:desk() or nil)
    return true
end

return Duty
