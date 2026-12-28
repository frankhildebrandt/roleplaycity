local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Places = require("games.linden.economy.places")
local Actions = {}

function Actions.busy(player)
    local s = player.state
    return s.car or s.carry or s.bed or s.ragdoll or s.activity or s.climb or s.lift
end

local function buy(e, here, id, payment)
    local site = Places[here]
    if not site then return "far" end
    if payment ~= "cash" and (payment ~= "bank" or here == "gaengeviertel") then return "invalid" end
    for _, article in ipairs(site.stock) do
        if id == article then
            local good = Goods[id]
            local price = (good or Bags[id]).price
            if e[payment] < price then return "funds" end
            if good then
                if not Bags.stow(e, id) then return "full" end
            else
                if e[id] then return "owned" end
                e[id] = {}
            end
            e[payment] = e[payment] - price
            return "bought"
        end
    end
    return "unavailable"
end

-- The client names an article or a service, never a price, quantity, reward or location.
function Actions.apply(e, here, data)
    local id, payment = data:match("^buy (%a+) (%a+)$")
    if id then return buy(e, here, id, payment) end
    local method, bag, item = data:match("^(%a+) (%a+) (%a+)$")
    if method == "use" or method == "risk" then return Needs.consume(e, bag, item, method == "risk") end
    local from, to, article = data:match("^move (%a+) (%a+) (%a+)$")
    if from then
        if (from == "locker" or to == "locker") and here ~= "motel" then return "far" end
        return Bags.move(e, from, to, article)
    end
    local verb, amount = data:match("^(%a+) (%d+)$")
    if verb == "deposit" or verb == "withdraw" then
        if not Places.bank(here) then return "far" end
        if verb == "deposit" then return Money.move(e, "cash", e, "bank", Money.read(amount)) end
        return Money.move(e, "bank", e, "cash", Money.read(amount))
    end
    return "invalid"
end

return Actions
