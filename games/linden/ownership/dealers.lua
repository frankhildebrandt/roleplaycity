-- Who sells which cars, where the customer stands and where the car is handed over. Prices are in cents.
local Sites = require("games.linden.klint.motors.sites")
local targets = require("games.linden.island.atlas").targets
local Actions = require("games.linden.economy.actions")
local Condition = require("games.linden.replication.condition")
local Dealers = {reach = 1.7}

local prices = {
    240000, 290000, 520000, 420000, 790000, 560000, 460000, nil, nil, 890000, 740000, 15000, 29000, 95000, 340000, 2490000,
}
-- What a used car costs of its price, and how the last owner left it.
local worn = {share = 0.6, condition = Condition.sample({energy = 0.25, damage = 0.06, dirt = 0.45})}

local klint = {}
for _, site in ipairs(Sites) do klint[site.kind] = site end

-- Counters and bays are in metres from the threshold of a house, seen from inside.
local function dealer(id, name, place, house, stock, counter, bays)
    local yaw = math.rad(house.turn or house.yaw)
    local c, s = math.cos(yaw), math.sin(yaw)
    local function point(x, z, turn)
        return {x = house.x + c*x + s*z, z = house.z - s*x + c*z, yaw = turn and yaw + math.rad(turn)}
    end
    local self = point(unpack(counter))
    self.id, self.name, self.place, self.stock, self.bays = id, name, place, stock, {}
    for i, bay in ipairs(bays) do self.bays[i] = point(unpack(bay)) end
    Dealers[#Dealers + 1], Dealers[id] = self, self
    return self
end

local new = {1, 2, 4, 7, 3, 5}
dealer("osttor", "Autohaus Lindenholm", "Osttor", targets.autohaus.origin, new, {0, -10.6},
    {{31.5, 6, 180}, {35, 6, 180}, {38.5, 6, 180}})
dealer("blackwater", "Autohaus Lindenholm", "20 Blackwater Boulevard", klint.new, new, {7.64, -24.3},
    {{30, -7.64, 76}, {30, -11.76, 76}, {30, -15.88, 76}})
dealer("chain", "Chain Street Motors", "11 Chain Street", klint.used, {1, 2, 4, 7, 6}, {-7, -18.8},
    {{30, -7.64, 76}, {30, -11.76, 76}, {30, -15.88, 76}}).used = worn
dealer("highside", "Highside Cycles", "5 Ravenmere Drive", klint.cycles, {12, 13, 14, 15}, {5.4, -20.2},
    {{30, -3.52, 76}, {30, -7.64, 76}, {30, -11.76, 76}})
dealer("halcyon", "Halcyon Motors", "17 Ravenmere Drive", klint.classic, {11, 10, 16}, {7.4, -25},
    {{30, -12, 76}, {30, -16.2, 76}, {-30, -16.2, -76}})

-- The price of a model at a dealer, or nothing if it is not on sale there.
function Dealers.price(dealer, kind)
    for _, offered in ipairs(dealer.stock) do
        if offered == kind then return math.floor(prices[kind] * (dealer.used and dealer.used.share or 1) / 1000) * 1000 end
    end
end

function Dealers.condition(dealer)
    return dealer.used and dealer.used.condition or Condition.new
end

-- The dealer at whose counter somebody stands.
function Dealers.at(player)
    local state = player.state
    if player.flight or Actions.busy(player) or state.sitting or state.depth or (state.floor or 0) ~= 0 then return end
    for _, dealer in ipairs(Dealers) do
        if (player.x - dealer.x)^2 + (player.z - dealer.z)^2 <= Dealers.reach^2 then return dealer end
    end
end

return Dealers
