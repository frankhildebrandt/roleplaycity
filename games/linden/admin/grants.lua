local Cart = require("games.linden.economy.cart")
local Economy = require("games.linden.economy.service")
local Record = require("games.linden.economy.record")
local Money = require("games.linden.economy.money")
local Grants = {limit = 1000000}

local function cash(e, text)
    local cents = Money.read(text)
    if not cents or cents > Grants.limit then return "invalid" end
    if not Money.valid(e.cash + cents) then return "limit" end
    e.cash = e.cash + cents
    return "paid"
end

-- Accept one catalogue article or one bounded credit, with no recipient on the wire.
function Grants.apply(sim, player, action)
    local verb, revision, value = action:match("^(%a+) (%d+) ([%w_]+)$")
    if verb ~= "item" and verb ~= "cash" then return "invalid" end
    if revision ~= tostring(player.economy.revision) then return "changed" end
    local draft = Record.decode(Record.encode(player.economy))
    local status = verb == "item" and Cart.grant(draft, value) or cash(draft, value)
    if status ~= "added" and status ~= "paid" then return status end
    if not Economy.commit(sim, player, draft) then return "error" end
    return status
end

return Grants
