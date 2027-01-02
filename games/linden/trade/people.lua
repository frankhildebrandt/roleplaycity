-- Whom somebody can turn to, without telling the name of a stranger. Saved contacts have the name from the phone, everybody
-- else is called by the direction they stand in.
local People = {}
local quarters = {[0] = "Vor dir", [3] = "Rechts von dir", [6] = "Hinter dir", [9] = "Links von dir"}

local function direction(me, other)
    local angle = math.atan2(other.x - me.x, me.z - other.z) + me.yaw
    local hour = math.floor(angle * 6 / math.pi + 0.5) % 12
    return quarters[hour] or "Auf " .. hour .. " Uhr"
end

-- The name of a contact, or nothing, and the direction.
function People.call(inbox, me, other)
    for _, contact in pairs(inbox.contacts) do
        if contact.slot == other.id and not contact.stranger then return contact.name, direction(me, other) end
    end
    return nil, direction(me, other)
end

-- Everybody whom "reach" from handover/reach.lua finds, the closest first. "who" tells them apart from the next one with
-- their number and never appears on the screen.
function People.near(session, reach)
    local me, list = session.players[session.id], {}
    for id, other in pairs(me and session.players or {}) do
        local distance = id ~= session.id and reach(session.world, me, other)
        if distance then
            local name, where = People.call(session.inbox, me, other)
            local metres = ("%.1f m"):format(distance):gsub("%.", ",")
            name = (name and name .. " · " or "") .. where .. " · " .. metres
            list[#list + 1] = {id = id, who = other.name, distance = distance, name = name}
        end
    end
    table.sort(list, function(a, b)
        if a.distance ~= b.distance then return a.distance < b.distance end
        return a.id < b.id
    end)
    return list
end

-- How a sentence or a heading speaks of them: "Ida Nord" or "Person vor dir".
function People.title(name, where)
    return name or "Person " .. where:gsub("^%u", string.lower)
end

return People
