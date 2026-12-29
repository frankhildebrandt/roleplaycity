local Clearance = require("games.linden.klint.airport.clearance")
local Airfield = require("games.linden.klint.airport.airfield")
local Places = require("games.linden.economy.places")
local Panel = require("games.linden.ui.panel")

-- The role stays on the server. Tell both sides who operates a checkpoint.
return function(view, fonts)
    local p = view.me
    if not p or not view.world or p.z < 13053 or p.z > 13107 or p.x < 48 or p.x > 120 then return end
    if p.state.sitting and not Clearance.operator(p) or p.state.lift or p.state.ragdoll then return end
    local door = view.world:nearDoor(p, 2.5)
    local text
    local site = Places[Places.at(view.world, p)]
    local reply = view.inbox and view.inbox.arrival
    if reply and clock.now() < reply.untilTime then
        text = reply.text
    elseif site and site.cabinet then
        text = "I  ·  dann B   ·   Zigarettenautomat"
    elseif Clearance.operator(p) then
        text = "E   ·   Einreise freigeben, sonst setzen oder aufstehen"
    elseif Clearance.waiting(p) then
        text = "Einreise   ·   Bleib allein auf dem Feld, bis das Team dich freigibt"
    elseif door and door.access=="station" then
        text = "Airport Police   ·   Nur Polizei und Team"
    elseif door and door.access=="staff" then
        text = "Airport Police   ·   Nur Polizei im Dienst und Team"
    elseif door and door.custody then
        text = "Polizei und Team   ·   E zum "..(view.world.open[door.id] and "Schließen" or "Öffnen")
    elseif door and (door.access=="street" or door.access=="apron" and p.z<door.z) then
        text = "Ausgang   ·   Nur mit Einreisefreigabe"
    elseif door and door.checkpoint then
        text = "Security   ·   Durchgang nur mit Einreisefreigabe"
    elseif door and door.teamOnly then
        local action = view.world.open[door.id] and "Schließen" or "Öffnen"
        text = "Nur Team   ·   E zum " .. action
    elseif Airfield.contains(p.x,p.z) and p.x > 57 and p.x < 100 and p.z > 13073 and p.z < 13083 then
        text = "Einreise   ·   Folge den Anweisungen des Teams"
    else
        return
    end
    local w,h = window.size()
    local width = math.min(w-24, fonts.bold:width(text,15,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xe0122028)
    Panel.label(fonts.bold,text,w/2,h-49,15,0xf5c777,width-16,"center")
end
