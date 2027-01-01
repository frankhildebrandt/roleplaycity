-- Bandages and salve from the pharmacy. Like the wounds themselves, a treatment ends with the connection.
local Care = {}

-- Nobody wastes a remedy on healthy skin or on top of another one.
function Care.refuse(player)
    if not player.wounds then return "unhurt" end
    if player.care then return "tending" end
end

function Care.begin(player, remedy)
    player.care = {times = remedy.times, remaining = remedy.seconds}
    return "tended"
end

-- Counts one second of treatment and tells how much faster the wound heals in it.
function Care.times(player)
    local care = player.care
    if not care then return 1 end
    care.remaining = care.remaining - 1
    if care.remaining <= 0 then player.care = nil end
    return care.times
end

return Care
