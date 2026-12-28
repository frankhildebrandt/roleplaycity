local Protocol = {events = 0, movement = 1, voice = 2, version = 10}

-- Reserve room for later features of a figure, in its replicated state and in the request that creates it.
Protocol.stateLimit, Protocol.requestLimit = 140, 262

-- A line tag travels with each frame, independently of reliable call events.
function Protocol.audio(packet, line)
    if line then return "\0" .. line .. " " .. packet end
    return "\1" .. packet
end

function Protocol.readAudio(data)
    if data:byte(1) == 1 then return data:sub(2) end
    if data:byte(1) ~= 0 then return end
    local line, start = data:match("^%z(%d+) ()")
    if line and #line <= 12 then return data:sub(start), line end
end

function Protocol.validName(name)
    return name and #name <= 16 and name:match("^[%w_%-]+$") ~= nil
end

function Protocol.join(game, name)
    assert(Protocol.validName(name), "Name must be 1-16 letters (A-Z), digits, underscores or hyphens")
    return ("join %d %s %s"):format(Protocol.version, game.id, name)
end

function Protocol.readJoin(game, data)
    local version, package, name = data:match("^join (%d+) ([%w_]+) ([%w_%-]+)$")
    if tonumber(version) == Protocol.version and package == game.id and Protocol.validName(name) then
        return name
    end
end

local function round(value)
    return math.floor(value * 1000 + 0.5)
end

function Protocol.move(x, z, run, control)
    return ("%d %d %d"):format(round(x), round(z), (run and 1 or 0) + (control and 2 or 0))
end

function Protocol.readMove(data)
    if #data > 15 then return end
    local x, z, run = data:match("^(%-?%d+) (%-?%d+) ([0-3])$")
    x, z = tonumber(x), tonumber(z)
    if not x or not z or math.abs(x) > 1000 or math.abs(z) > 1000 then return end
    local scale = math.max(1000, math.sqrt(x * x + z * z))
    return {x = x / scale, z = z / scale, run = tonumber(run) % 2 == 1, control = tonumber(run) >= 2}
end

local function playerRow(p, game)
    local extra = game.state and game.state.encode(p.state) or "-"
    assert(#extra <= Protocol.stateLimit and extra:match("^[%w_:%-]+$"), "Invalid game state")
    local pose = ("%d %d %d %d"):format(round(p.x), round(p.z), round(p.yaw), round(p.speed))
    return {
        name = p.name, extra = extra, motion = ("M %d %s"):format(p.id, pose),
        full = ("P %d %s %s %s"):format(p.id, p.name, pose, extra),
    }
end

-- Encode each player once per tick, even when everyone shares a room.
function Protocol.rows(sim)
    local rows = {}
    for id, p in pairs(sim.players) do rows[id] = playerRow(p, sim.game) end
    return rows
end

-- Only player rows depend on the acknowledged view. Doors always form a complete set.
function Protocol.snapshot(sim, player, rows, base)
    local players, lines = {}, {}
    local header = ("S %d %d"):format(sim.tick, sim.count)
    if base then header = header .. " " .. base.tick end
    sim.interest:near(player, sim.game.visibility, function(p)
        local row = rows and rows[p.id] or playerRow(p, sim.game)
        local previous = base and base.players[p.id]
        players[p.id] = row
        if not previous or row.name ~= previous.name or row.extra ~= previous.extra then
            lines[#lines + 1] = row.full
        elseif row.motion ~= previous.motion then
            lines[#lines + 1] = row.motion
        end
    end)
    if base then
        for id in pairs(base.players) do
            if not players[id] then lines[#lines + 1] = "R " .. id end
        end
    end
    sim.world:openDoorsNear(player, sim.game.visibility, function(id)
        lines[#lines + 1] = "D " .. id
    end)
    return header .. "\n" .. table.concat(lines, "\n"), {tick = sim.tick, players = players}
end

-- A removal returns just the slot. Motion inherits identity and game state from the reference.
local function readChange(line, game, base)
    local removed = tonumber(line:match("^R (%d+)$"))
    if removed then
        if base and base.players[removed] then return removed end
        return
    end
    local id, name, x, z, yaw, speed, extra =
        line:match("^P (%d+) ([%w_%-]+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+) ([%w_:%-]+)$")
    local state
    if not id then
        id, x, z, yaw, speed = line:match("^M (%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+)$")
        local previous = base and base.players[tonumber(id)]
        if not previous then return end
        name, state = previous.name, previous.state
    elseif not Protocol.validName(name) or #extra > Protocol.stateLimit then
        return
    elseif game.state then
        state = game.state.decode(extra)
        if not state then return end
    elseif extra ~= "-" then
        return
    end
    local edge = game.layout.size * (game.layout.extent + 0.5)
    local p = {id = tonumber(id), name = name, x = x / 1000, z = z / 1000, yaw = yaw / 1000,
        speed = speed / 1000, state = state}
    if p.id < 1 or p.id > game.capacity then return end
    if math.max(math.abs(p.x), math.abs(p.z)) >= edge or math.abs(p.yaw) > 3.15 then return end
    if p.speed > 100 then return end
    return p.id, p
end

-- Rebuild a fresh view so a lost delta cannot mutate the displayed or acknowledged state.
function Protocol.readSnapshot(data, game, history)
    local tick, count, ref = data:match("^S (%d+) (%d+) (%d+)\n")
    if not tick then tick, count = data:match("^S (%d+) (%d+)\n") end
    if not tick or #tick > 12 then return end
    tick, count = tonumber(tick), tonumber(count)
    if count < 1 or count > game.capacity then return end
    local base = ref and history and history[tonumber(ref)]
    if ref and (not base or base.tick >= tick) then return end
    local players, open, changed = {}, {}, {}
    local visible = 0
    for line in data:gmatch("\n([^\n]+)") do
        if #line > 54 + Protocol.stateLimit then return end
        local door = line:match("^D (%d+)$")
        if door then
            open[tonumber(door)] = true
        else
            local id, p = readChange(line, game, base)
            if not id or changed[id] then return end
            changed[id] = true
            if p then players[id], visible = p, visible + 1 end
        end
    end
    if base then
        for id, p in pairs(base.players) do
            if not changed[id] then players[id], visible = p, visible + 1 end
        end
    end
    if visible == 0 or visible > count then return end
    return {tick = tick, count = count, players = players, open = open}
end

return Protocol
