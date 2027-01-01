local Handle = require("games.linden.handle")
local Panel = require("games.linden.ui.panel")

-- What F does at a car or in one, unless it does something else here. The driver of an upright car reads the instruments instead.
local function guidance(view)
    local me, fleet = view.me, view.world and view.world.vehicles
    if not me or not me.state or not fleet or Handle.at(view) ~= "ride" then return end
    local car = me.state.car and fleet.list[me.state.car]
    if car then
        local idle = car.speed == 0 and (car.driver ~= me.id or car.tumbling)
        return idle and "F   ·   Aussteigen"
    end
    local seat, jams
    car, seat, jams = fleet:nearest(me)
    if not car or view.inbox and view.inbox.rental == car.id and seat then return end
    if jams == "locked" then return "Abgeschlossen   ·   Mit Schlüssel L" end
    if jams then return "Die Tür klemmt" end
    if not seat then return "F   ·   Wieder auf die Räder stellen" end
    return (seat == 1 and "F   ·   Einsteigen   /   " or "F   ·   Mitfahren   /   ") .. car.spec.name
end

return function(view, fonts)
    local text = guidance(view)
    if not text then return end
    local w, h = window.size()
    local width = math.min(w - 24, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect((w - width)/2, h - 112, width, 38, 10, 0xee142127)
    Panel.label(fonts.bold, text, w/2, h - 93, 15, 0xffc16a, width - 16, "center")
    return true
end
