-- Salve, painkillers and antibiotics from the pharmacy. Bandages belong to first aid. Like the wounds themselves, every
-- effect is part of the profile and waits while its owner is away.
local Care = {}

-- Nobody wastes a remedy where it cannot work: on healthy skin, on top of another one, as salve in an open wound or where
-- only the clinic can heal the rest, which is as severe as "floor". A drug works on everybody.
function Care.refuse(player, remedy, floor)
    if remedy.drug then return end
    local injury = player.injury or {}
    if not player.wounds then return "unhurt" end
    if remedy.clears then return not injury.lasting and "needless" or nil end
    if remedy.relief then return player.relief and "tending" or nil end
    if injury.bleeding then return "bleeding" end
    if injury.lasting and player.wounds <= floor then return "clinic" end
    if player.remedy then return "tending" end
end

function Care.begin(player, remedy)
    if remedy.clears then
        player.injury.lasting = nil
        return "cleared"
    elseif remedy.relief then
        if not player.wounds then return "used" end
        local relief = player.relief or {levels = 0, remaining = 0}
        player.relief = {levels = math.max(relief.levels, remedy.levels), remaining = math.max(relief.remaining, remedy.relief)}
        return "eased"
    end
    player.remedy = {times = remedy.times, remaining = remedy.seconds}
    return "tended"
end

-- Counts one second of a painkiller.
function Care.ease(player)
    local relief = player.relief
    if not relief then return end
    relief.remaining = relief.remaining - 1
    if relief.remaining <= 0 then player.relief = nil end
end

-- Counts one second of salve and tells how many times the natural pace it adds.
function Care.extra(player)
    local remedy = player.remedy
    if not remedy then return 0 end
    remedy.remaining = remedy.remaining - 1
    if remedy.remaining <= 0 then player.remedy = nil end
    return remedy.times - 1
end

return Care
