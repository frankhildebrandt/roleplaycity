local Goods = require("games.linden.economy.goods")
local Holdings = require("games.linden.accounts.holdings")
local Places = require("games.linden.economy.places")
local Luggage = require("games.linden.economy.luggage")
local Record = require("games.linden.accounts.record")
local Text = require("games.linden.social.text")
-- The counter of a shop that a business runs. It sells what lies in the store, as long as somebody is on duty.
local Till = {}
Till.__index = Till

-- Nothing for a place without a business, where everything stays as it was.
function Till.at(exchange, player, id)
    if not exchange.companies or not id then return end
    local job, account, shop = exchange.companies:at(id)
    if not job then return end
    return setmetatable({companies = exchange.companies, job = job, account = account, shop = shop,
                         seller = exchange.companies:seller(job, player)}, Till)
end

-- Why this basket cannot be sold right now.
function Till:refuse(cart)
    if not self.seller then return "closed" end
    for id, count in pairs(cart) do
        if (self.account.stock[id] or 0) < count then return "soldout" end
    end
end

local function receipt(shop, cart)
    local parts = {}
    for _, id in ipairs(shop.stock) do
        if cart[id] then parts[#parts + 1] = cart[id] .. " × " .. Goods[id].name end
    end
    return Text.short("Verkauf: " .. table.concat(parts, ", "), Record.text - 1)
end

-- Remember what the draft of a customer has bought.
function Till:note(cart, total)
    self.cart, self.total = cart, total
end

-- Save that purchase. The draft, the pieces and the money reach the disk together. Returns whether that worked.
function Till:sell(player, draft)
    local cart = self.cart
    local sale = {cents = self.total, by = self.companies.person(self.seller.phone), purpose = receipt(self.shop, cart)}
    return not self.companies:sell(self.job, sale, function(account)
        for id, count in pairs(cart) do
            local reason = Holdings.move(account, id, -count)
            if reason then return reason end
        end
    end, player, draft)
end

-- What a customer sees: whether somebody sells, and for each offer how many pieces fit into a basket.
local function describe(till, id)
    local digits = {}
    for i, good in ipairs(till.shop.stock) do digits[i] = math.min(Luggage.stack, till.account.stock[good] or 0) end
    return ("econ till %s %d %s"):format(id, till.seller and 1 or 0, table.concat(digits))
end

-- Keep a customer informed about the counter in front. `tills` is what the own client last heard about each of them.
function Till.tell(exchange, player, id)
    player.counter, player.tills = id, player.tills or {}
    if not id then return end
    local till, last = Till.at(exchange, player, id), player.tills[id]
    local message = till and describe(till, id)
    if message ~= last then exchange.send(player.id, message or "econ till " .. id .. " -") end
    player.tills[id] = message
end

-- Whoever walks away learns no more about a counter.
function Till.update(exchange)
    for _, player in pairs(exchange.sim.players) do
        if player.counter then
            Till.tell(exchange, player, Places.at(exchange.sim.world, player, {Places[player.counter]}))
        end
    end
end

return Till
