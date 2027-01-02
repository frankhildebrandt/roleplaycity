local Cart = require("games.linden.economy.cart")
local Economy = require("games.linden.economy.service")
local Flows = require("games.linden.treasury.flows")
local Record = require("games.linden.economy.record")
local Money = require("games.linden.economy.money")
local Numbers = require("games.linden.creations.numbers")
local Grants = {limit = 1000000}

local function cash(e, text)
    local cents = Money.read(text)
    if not cents or cents > Grants.limit then return "invalid" end
    if not Money.valid(e.cash + cents) then return "limit" end
    Flows.change(e, "cash", cents, "admin")
    return "paid"
end

-- Why this article cannot be issued right now, or nothing. The laboratory has no service and no articles of its own.
local function refuse(sim, id)
    if not Numbers.index(id) then return end
    if not sim.service then return "offline" end
    return sim.service.creations:refuse(id)
end

-- Accept one catalogue article or one bounded credit, with no recipient on the wire.
function Grants.apply(sim, player, action)
    local verb, revision, value = action:match("^(%a+) (%d+) ([%w_]+)$")
    if verb ~= "item" and verb ~= "cash" then return "invalid" end
    if revision ~= tostring(player.economy.revision) then return "changed" end
    local refusal = refuse(sim, value)
    if refusal then return refusal end
    local draft = Record.copy(player.economy)
    local status = verb == "item" and Cart.grant(draft, value) or cash(draft, value)
    if status ~= "added" and status ~= "paid" then return status end
    if not Economy.commit(sim, player, draft) then return "error" end
    if Numbers.index(value) then sim.service.creations:issued(player, value) end
    return status
end

return Grants
