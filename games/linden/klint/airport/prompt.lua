local Airfield = require("games.linden.klint.airport.airfield")
local Panel = require("games.linden.ui.panel")

-- The role stays on the server. Tell both sides who operates a checkpoint.
return function(view, fonts)
    local p = view.me
    if not p or not view.world or p.z < 13053 or p.z > 13107 or p.x < 48 or p.x > 120 then return end
    if p.state.sitting or p.state.lift or p.state.ragdoll then return end
    local door = view.world:nearDoor(p, 2.5)
    local text
    if door and door.teamOnly then
        local action = view.world.open[door.id] and "Schließen" or "Öffnen"
        text = "Nur Team   ·   E zum " .. action
    elseif Airfield.contains(p.x,p.z) and p.x > 68 and p.x < 100 and p.z > 13073 and p.z < 13104 then
        text = "Einreise   ·   Warte bei Security auf das Team"
    else
        return
    end
    local w,h = window.size()
    local width = math.min(w-24, fonts.bold:width(text,15,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xe0122028)
    Panel.label(fonts.bold,text,w/2,h-49,15,0xf5c777,width-16,"center")
end
