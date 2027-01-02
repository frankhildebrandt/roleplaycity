local Stations = require("games.linden.island.stations")
local Power = require("games.linden.vehicles.power")
local Damage = require("games.linden.vehicles.damage")
local Condition = require("games.linden.replication.condition")
local Flows = require("games.linden.treasury.flows")
local Money = require("games.linden.economy.money")
local Assistance = {}
local fuels = {petrol = "Benzin", diesel = "Diesel", electric = "Strom"}
local callout = 8500

local function repair(profile, damage)
    if damage == 0 then return 0 end
    return 1250 + math.floor(profile.mass * 12 * damage / 1000 + 0.5)
end

local function measure(profile, amount)
    local quantity = profile.capacity * amount
    local rate = Stations.prices[profile.kind]
    local units = profile.kind == "electric" and "kWh" or "l"
    local title = ("%.3f %s %s"):format(quantity / 1000, units, fuels[profile.kind]):gsub("%.", ",")
    return math.floor((quantity * rate + 500) / 1000), title, Money.format(rate) .. " / " .. units
end

-- Client and server use the same per-mille reading. The charge is always recomputed at the car.
function Assistance.offer(car, rental)
    if car.speed ~= 0 then return end
    local site, bay = Stations.nearest(car)
    local p = Power.spec(car)
    local charge = p.kind == "electric"
    local energy = Condition.quantize(car.energy or 1)
    local damage = Condition.quantize(car.damage or 0)
    local needs = p.kind ~= "pedal" and energy == 0
    local pump = charge and "electric" or "fuel"
    if damage == 1000 or needs and bay ~= pump then
        local qty = needs and 150 or 0
        local cost = callout + (damage == 1000 and repair(p, damage) or 0)
        local item = damage == 1000 and "Reparatur vor Ort" or ""
        if needs then
            local extra, fuel = measure(p, qty)
            cost = cost + extra
            item = damage == 1000 and item .. " + " .. fuel or fuel
        end
        return {action = "help", title = "Pannenhilfe", price = cost, desc = item,
                detail = "Inkl. Anfahrt " .. Money.format(callout), refill = qty > 0 and qty/1000 or nil}
    end
    if not site then
        local nearest, distance = Stations.closest(car.x, car.z)
        return {title = "Fahrzeugservice", desc = "Nächste Station · " .. nearest.name,
                detail = ("%d m Luftlinie · M öffnet die Karte"):format(math.floor(distance + 0.5))}
    end
    if bay == "service" then
        if damage == 0 then return {title = site.name, desc = "Kein Schaden am Fahrzeug"} end
        return {action = "repair", title = "Reparieren", price = repair(p, damage),
                desc = ("Schaden · %.1f %%"):format(damage / 10):gsub("%.", ","), detail = "Werkstatt · " .. site.name}
    end
    if not fuels[p.kind] then return {title = site.name, desc = "Das Fahrrad braucht keine Energie."} end
    if bay ~= pump then
        return {title = site.name, desc = charge and "Bitte zur Ladesäule fahren." or "Bitte zur Zapfsäule fahren."}
    end
    if energy >= 999 then return {title = site.name, desc = charge and "Akku voll" or "Tank voll"} end
    local price, desc, rate = measure(p, 1000 - energy)
    local card = rental and rental == car.id
    return {action = pump, title = charge and "Aufladen" or "Tanken", card = card,
            price = card and 0 or math.max(1, price), desc = desc, refill = 1,
            detail = site.name .. " · " .. (card and "Conway-Tankkarte" or rate)}
end

function Assistance.prompt(car)
    if not car or car.speed ~= 0 then return end
    if (car.damage or 0) < 1 and car.energy ~= 0 and not Stations.nearest(car) then return end
    local offer = Assistance.offer(car)
    return "E   " .. (offer.action and offer.title or offer.desc)
end

-- The client confirms an exact amount. Change the shared vehicle only after the debit is durable. The state of a private
-- car lives in the database, so nobody pays for it while that cannot remember it.
function Assistance.buy(sim, player, action, draft, commit)
    local id, kind, price, payment = action:match("^service (%d+) (%a+) (%d+) (%a+)$")
    if payment ~= "cash" and payment ~= "bank" and payment ~= "card" then return "invalid" end
    local fleet, state = sim.world.vehicles, player.state
    local car = fleet and fleet.list[state.car]
    if not car or car.driver ~= player.id or tostring(car.id) ~= id or car.speed ~= 0
        or not state.sitting or state.ragdoll or draft.rest > 0 then return "busy" end
    local lease = player.economy.lease
    local covered = lease and lease.kind == car.kind and player.rental == car and car.keeper == player
    local offer = Assistance.offer(car, covered and car.id)
    if kind ~= offer.action or tostring(offer.price) ~= price then return "changed" end
    if payment == "card" then
        if not offer.card then return "changed" end
    else
        if offer.card then return "changed" end
        if draft[payment] < offer.price then return "funds" end
        Flows.change(draft, payment, -offer.price, "service")
    end
    if car.plate and sim.world.deeds:offline() or not commit(sim, player, draft) then return "error" end
    if kind == "repair" or kind == "help" and car.damage == 1 then Damage.repair(car) end
    if offer.refill then car.energy = offer.refill end
    return "serviced"
end

return Assistance
