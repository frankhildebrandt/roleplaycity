local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Needs = {hunger = 6000, thirst = 4000, warning = 75, critical = 95, delay = 10, recovery = 120, rescue = 600}

-- Hunger and thirst count online seconds. The displayed percentages grow as the need increases.
function Needs.percent(e, key)
    return math.floor(e[key] * 100 / Needs[key])
end

function Needs.speed(e)
    local level = math.max(e.hunger / Needs.hunger, e.thirst / Needs.thirst)
    local limit = level >= Needs.critical/100 and 1.55 or level >= Needs.warning/100 and 3.25 or 7.6
    if e.effect then return math.min(limit, Goods[e.effect].speed) end
    return limit
end

-- Whether using an article does anything. Those of the project leadership do nothing until the code gives them an effect.
function Needs.usable(good)
    return not good.created or good.meal or good.seconds ~= nil or good.care ~= nil
end

-- Use up one unit. Returns the result, and the article with its bag and slot as well once it is used.
function Needs.consume(e, bag, slot, confirmed)
    local thing = bag.slots[slot]
    if not thing then return "missing" end
    if thing.slots then return "invalid" end
    local good = Goods[thing.id]
    if good.paper then return "redeem" end
    if good.tie then return "tie" end
    if not Needs.usable(good) then return "inert" end
    if confirmed and (not good.seconds or not e.effect) then return "changed" end
    if good.seconds then
        if e.risk > 0 or e.effect and not confirmed then return "active" end
        if confirmed then e.risk = Needs.delay end
        e.effect, e.remaining = thing.id, good.seconds
    elseif good.food or good.drink then
        local hunger = math.max(0, e.hunger - (good.food or 0) * Needs.hunger / 100)
        local thirst = math.max(0, e.thirst - (good.drink or 0) * Needs.thirst / 100)
        if hunger == e.hunger and thirst == e.thirst then return "satisfied" end
        e.hunger, e.thirst = hunger, thirst
    end
    Bags.take(bag, slot, true)
    return confirmed and "danger" or "used", good, bag, slot
end

-- Nobody wakes up starving.
function Needs.refresh(e)
    e.hunger = math.min(e.hunger, Needs.hunger * 0.65)
    e.thirst = math.min(e.thirst, Needs.thirst * 0.65)
end

-- Only threshold crossings deserve a private event. No changing counters enter the public pose.
local function advance(e, key, notify)
    local before = Needs.percent(e, key)
    e[key] = math.min(Needs[key], e[key] + 1)
    local after = Needs.percent(e, key)
    if before == after then return end
    if after == Needs.warning then notify(key) end
    if after == Needs.critical then notify("critical" .. key) end
end

-- Falling asleep also names the cause.
function Needs.second(e, notify)
    if e.rest > 0 then
        e.rest = e.rest - 1
        if e.rest > 0 then return end
        Needs.refresh(e)
        return "awake"
    end
    advance(e, "hunger", notify)
    advance(e, "thirst", notify)
    if e.hunger >= Needs.hunger or e.thirst >= Needs.thirst or e.risk == 1 then
        local cause = e.risk == 1 and "overdose" or "hunger"
        e.effect, e.remaining, e.risk, e.rest = nil, 0, 0, Needs.recovery
        return "asleep", cause
    end
    if e.risk > 0 then e.risk = e.risk - 1 end
    if e.remaining > 0 then
        e.remaining = e.remaining - 1
        if e.remaining == 0 then
            e.effect = nil
            notify("sober")
        end
    end
end

return Needs
