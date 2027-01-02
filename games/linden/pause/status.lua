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

-- The job on duty or the first one, and how many there are beside it.
local function jobs(inbox)
    local job, others = inbox and inbox.job, inbox and inbox.others or {}
    return job and job.name .. " · " .. job.title .. (#others > 0 and "  + " .. #others or "")
end

-- Rows of a title and a value.
function Status.rows(client)
    local session, world = client.session, client.world
    local me, climate = session.players[session.id], world.environment
    local rows = {{"Ort", client.game.location(world, me)}}
    if climate and climate.base then rows[#rows + 1] = {"Wetter", (Weather.look(climate, me.x, me.z, 0))} end
    local job = jobs(session.inbox)
    if job then rows[#rows + 1] = {"Beruf", job} end
    if session.inbox and session.inbox.permadeath then rows[#rows + 1] = {"Permadeath-Flag", "Gesetzt"} end
    if session.count then rows[#rows + 1] = {"Spieler online", tostring(session.count)} end
    return rows
end

return Status
