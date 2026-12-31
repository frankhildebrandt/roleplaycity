local Clearance = require("games.linden.klint.airport.clearance")
local Own = require("games.linden.jobs.own")
local Places = require("games.linden.economy.places")
local Panel = require("games.linden.ui.panel")

-- Only the team receives the list of missing whitelists. Officers check the guest on the footprints against it.
local function verdict(view)
    for id, guest in pairs(view.players or {}) do
        if Clearance.waiting(guest) then
            return view.inbox.marks[id] and "Keine Whitelist   ·   E zum Vergeben"
                or "Whitelist vorhanden   ·   Einreise frei"
        end
    end
end

-- Players get no explanation at the checkpoints. The lane, its alarm and the team speak for themselves.
-- Door hints only reach those who operate them.
return function(view, fonts)
    local p = view.me
    if not p or not view.world or p.z < 13053 or p.z > 13107 or p.x < 48 or p.x > 120 then return end
    local team = view.inbox and view.inbox.marks
    local reply = view.inbox and view.inbox.arrival
    reply = reply and clock.now() < reply.untilTime and reply.text
    if not reply and (p.state.sitting and not Clearance.operator(p) or p.state.lift or p.state.ragdoll) then return end
    local door = view.world:nearDoor(p, 2.5)
    local text
    local site = Places[Places.at(view.world, p)]
    if reply then
        text = reply
    elseif site and site.cabinet then
        text = "I  ·  dann B   ·   Zigarettenautomat"
    elseif Clearance.operator(p) then
        text = team and verdict(view)
            or "E   ·   "..(p.state.sitting and "Aufstehen" or "Setzen")
    elseif door and door.custody and (team or Own.base(view) == 1 and Own.may(view, "doors")) then
        text = "Polizei und Team   ·   E zum "..(view.world.open[door.id] and "Schließen" or "Öffnen")
    elseif door and door.teamOnly and team then
        local action = view.world.open[door.id] and "Schließen" or "Öffnen"
        text = "Nur Team   ·   E zum " .. action
    else
        return
    end
    local w,h = window.size()
    local width = math.min(w-24, fonts.bold:width(text,15,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xe0122028)
    Panel.label(fonts.bold,text,w/2,h-49,15,0xf5c777,width-16,"center")
end
