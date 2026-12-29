local Goods = require("games.linden.economy.goods")
local Needs = require("games.linden.economy.needs")
local Conditions = {}

local function severity(percent)
    if percent >= Needs.critical then return 2 end
    if percent >= Needs.warning then return 1 end
end

-- Keep only active conditions. A receipt can clear one warning while leaving the others intact.
function Conditions.sync(inbox, e)
    local hunger = severity(Needs.percent(e, "hunger"))
    local thirst = severity(Needs.percent(e, "thirst"))
    if not hunger and not thirst and not e.effect then
        inbox.conditions = nil
        return
    end
    inbox.conditions = {hunger = hunger, thirst = thirst, effect = e.effect,
        expires = e.effect and clock.now() + e.remaining,
        frozen = e.effect and inbox.admin and inbox.admin.immortal and e.remaining or nil}
end

-- A reconnect may land between two threshold events. Send a private snapshot only when needed.
function Conditions.resume(exchange, player)
    local e = player.economy
    if e.effect or severity(Needs.percent(e, "hunger")) or severity(Needs.percent(e, "thirst")) then
        exchange.send(player.id, ("econ conditions %d %d %s %d"):format(e.hunger, e.thirst, e.effect or "-", e.remaining))
    end
end

function Conditions.read(inbox, data)
    local hunger, thirst, effect, remaining = data:match("^conditions (%d+) (%d+) ([%a%-]+) (%d+)$")
    if not hunger then return end
    hunger, thirst, remaining = tonumber(hunger), tonumber(thirst), tonumber(remaining)
    if hunger > Needs.hunger or thirst > Needs.thirst then return end
    if effect == "-" and remaining == 0 then
        effect = nil
    else
        local good = Goods[effect]
        if not good or not good.seconds or remaining < 1 or remaining > good.seconds then return end
    end
    Conditions.sync(inbox, {hunger = hunger, thirst = thirst, effect = effect, remaining = remaining})
end

-- Thresholds and recovery already travel over the reliable, owner-only channel.
function Conditions.note(inbox, key)
    local c = inbox.conditions or {}
    if key == "hunger" or key == "thirst" then
        c[key] = 1
    elseif key == "criticalhunger" or key == "criticalthirst" then
        c[key:sub(9)] = 2
    elseif key == "sober" then
        c.effect, c.expires, c.frozen = nil, nil, nil
    else
        return
    end
    inbox.conditions = next(c) and c or nil
end

return Conditions
