local Access = require("games.linden.partners.access")
local pi = math.pi
local cardinal = {[0] = "Vor dir", [3] = "Rechts von dir", [6] = "Hinter dir", [9] = "Links von dir"}

-- Keep the order and identity of the snapshot the user saw until the next deliberate search.
-- People who have not exchanged numbers are identified by their position, as on the phone.
return function(session)
    local choices, contacts = {}, {}
    local me = session.players[session.id]
    local world = session.replication and session.replication.world
    if not me or not world then return choices, "Noch keine Verbindung." end
    if session.inbox.partners.current then return choices, "Schließe zuerst die laufende Anfrage ab." end
    if not Access.ready(me) then return choices, "Bleib mit freien Händen stehen." end
    for _, contact in ipairs(session.inbox.order) do
        if contact.slot then contacts[contact.slot] = contact.name end
    end
    for id, p in pairs(session.players) do
        local d = not p.state.partner and Access.ready(p) and Access.distance(world, me, p)
        if d then
            local angle = math.atan2(p.x-me.x, me.z-p.z) + me.yaw
            local hour = math.floor(angle*6/pi + 0.5)%12
            local direction = cardinal[hour] or "Auf " .. hour .. " Uhr"
            local distance = ("%.2f m"):format(d):gsub("%.", ",")
            choices[#choices+1] = {
                name = contacts[id] or direction, id = id, distance = d,
                detail = contacts[id] and direction .. " · " .. distance or distance .. " entfernt",
                offer = ("app partners offer %d %d %s "):format(id, session.tick, p.name),
            }
        end
    end
    table.sort(choices, function(a, b)
        if a.distance == b.distance then return a.id < b.id end
        return a.distance < b.distance
    end)
    return choices, "Stellt euch mit freien Händen höchstens 1,15 m auseinander."
end
