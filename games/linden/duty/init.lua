local Ranks = require("games.linden.duty.ranks")
local Roster = require("games.linden.duty.roster")
local KCPD = require("games.linden.duty.kcpd")
local Duty = {}

function Duty.prepare(world)
    local path = os.getenv("RPC_ROSTER")
    local profiles = os.getenv("RPC_PROFILES")
    world.roster = Roster.new(path or (profiles and profiles .. "/fraktionen.txt"))
end

function Duty.refresh(world, players)
    if world.roster:reload() then
        for _, player in pairs(players) do world.roster:check(player) end
    end
end

-- Clients supply only the verb. Position, department, rank and previous clothes belong to the server.
function Duty.toggle(world, player, players, action)
    local state = player.state
    if not world.roster or state.sitting or state.bed or state.carry or state.activity or state.lift or state.ragdoll then return false end
    local room = require("games.linden.duty.rooms").at(player)
    if not room then return false end
    Duty.refresh(world, players)
    local rank = world.roster:rank(player)
    if Ranks.department(rank) ~= room then return false end
    if action == "vest" then
        local kit = KCPD.kit(player)
        if not kit or state.duty ~= rank then return false end
        state.vest = kit < #KCPD.vests and kit + 1 or nil
    elseif state.duty then
        state.duty, state.vest = nil, nil
    else
        state.duty = rank
    end
    return true
end

return Duty
