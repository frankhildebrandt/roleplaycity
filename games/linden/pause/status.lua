local Weather = require("games.linden.devices.weather")
-- What the menu tells about the figure and the town, all of it from what the client knows anyway.
local Status = {}

function Status.name(client)
    local session = client.session
    return session.profile and session.profile.name or session.players[session.id].name
end

function Status.clock(client)
    local climate = client.world.environment
    return climate and climate.stamp and os.date("!%H:%M", math.floor(climate.stamp)) or ""
end

-- At most three, since the menu has no room for more.
local function jobs(inbox)
    if not inbox or not inbox.job then return {} end
    return {inbox.job, unpack(inbox.others or {}, 1, 2)}
end

-- Rows of a title and a value.
function Status.rows(client)
    local session, world = client.session, client.world
    local me, climate = session.players[session.id], world.environment
    local rows = {{"Ort", client.game.location(world, me)}}
    if climate and climate.base then rows[#rows + 1] = {"Wetter", (Weather.look(climate, me.x, me.z, 0))} end
    for _, job in ipairs(jobs(session.inbox)) do rows[#rows + 1] = {"Beruf", job.name .. " · " .. job.title} end
    if session.count then rows[#rows + 1] = {"Spieler online", tostring(session.count)} end
    return rows
end

return Status
