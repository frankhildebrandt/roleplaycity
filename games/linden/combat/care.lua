local Goods = require("games.linden.economy.goods")
-- Salve from the pharmacy. Bandages belong to first aid. Like the wounds themselves, the effect ends with the connection.
local Care = {}

-- The remedy an inventory action would use up, or nil for every other article.
function Care.remedy(player, action)
    local key = action:match("^quick ([1-8])$")
    local id = key and player.economy.quick[tonumber(key)] or action:match("^use %a+ (%a+)")
    local good = id and Goods[id]
    return good and good.care
end

-- Nobody wastes a remedy where it cannot work: on healthy skin, in an open wound, on top of another one, or when only the
-- clinic can heal the rest, which is as severe as "floor".
function Care.refuse(player, floor)
    local injury = player.injury or {}
    if not player.wounds then return "unhurt" end
    if injury.bleeding then return "bleeding" end
    if injury.lasting and player.wounds <= floor then return "clinic" end
    if player.remedy then return "tending" end
end

function Care.begin(player, remedy)
    player.remedy = {times = remedy.times, remaining = remedy.seconds}
    return "tended"
end

-- Counts one second of treatment and tells how many times the natural pace it adds.
function Care.extra(player)
    local remedy = player.remedy
    if not remedy then return 0 end
    remedy.remaining = remedy.remaining - 1
    if remedy.remaining <= 0 then player.remedy = nil end
    return remedy.times - 1
end

return Care
