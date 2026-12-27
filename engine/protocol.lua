local Protocol = {events = 0, movement = 1, voice = 2, version = 7}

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

function Protocol.move(x, z, run)
    return ("%d %d %d"):format(round(x), round(z), run and 1 or 0)
end

function Protocol.readMove(data)
    if #data > 15 then return end
    local x, z, run = data:match("^(%-?%d+) (%-?%d+) ([01])$")
    x, z = tonumber(x), tonumber(z)
    if not x or not z or math.abs(x) > 1000 or math.abs(z) > 1000 then return end
    local scale = math.max(1000, math.sqrt(x * x + z * z))
    return {x = x / scale, z = z / scale, run = run == "1"}
end

local function playerLine(p, game)
    local extra = game.state and game.state.encode(p.state) or "-"
    assert(#extra <= 32 and extra:match("^[%w_:%-]+$"), "Invalid game state")
    return ("P %d %s %d %d %d %d %s"):format(p.id, p.name, round(p.x), round(p.z),
        round(p.yaw), round(p.speed), extra)
end

function Protocol.snapshot(sim, player)
    local lines = {("S %d %d"):format(sim.tick, sim.count)}
    sim.interest:near(player, sim.game.visibility, function(p)
        lines[#lines + 1] = playerLine(p, sim.game)
    end)
    sim.world:openDoorsNear(player, sim.game.visibility, function(id)
        lines[#lines + 1] = "D " .. id
    end)
    return table.concat(lines, "\n")
end

local function readPlayer(line, game)
    local id, name, x, z, yaw, speed, extra =
        line:match("^P (%d+) ([%w_%-]+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+) ([%w_:%-]+)$")
    if not id or not Protocol.validName(name) or #extra > 32 then return end
    local edge = game.layout.size * (game.layout.extent + 0.5)
    local p = {id = tonumber(id), name = name, x = x / 1000, z = z / 1000, yaw = yaw / 1000,
        speed = speed / 1000}
    if game.state then
        p.state = game.state.decode(extra)
        if not p.state then return end
    elseif extra ~= "-" then
        return
    end
    if p.id < 1 or p.id > game.capacity then return end
    if math.max(math.abs(p.x), math.abs(p.z)) >= edge or math.abs(p.yaw) > 3.15 then return end
    if p.speed > 100 then return end
    return p
end

function Protocol.readSnapshot(data, game)
    local tick, count = data:match("^S (%d+) (%d+)\n")
    if not tick or #tick > 12 or tonumber(count) > game.capacity then return end
    local snapshot = {tick = tonumber(tick), count = tonumber(count), players = {}, open = {}}
    for line in data:gmatch("\n([^\n]+)") do
        if #line > 90 then return end
        local door = line:match("^D (%d+)$")
        if door then
            snapshot.open[tonumber(door)] = true
        else
            local p = readPlayer(line, game)
            if not p or snapshot.players[p.id] then return end
            snapshot.players[p.id] = p
        end
    end
    return snapshot
end

return Protocol
