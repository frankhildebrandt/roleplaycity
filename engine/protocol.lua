local Protocol = {events = 0, movement = 1, voice = 2, version = 1}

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

function Protocol.player(p)
    return ("P %d %s %d %d %d %d %d %d"):format(p.id, p.name, round(p.x), round(p.z),
        round(p.yaw), round(p.speed), p.mode, round(p.wave))
end

function Protocol.snapshot(sim, player)
    local lines = {("S %d %d"):format(sim.tick, sim.count)}
    sim.interest:near(player, sim.game.visibility, function(p)
        lines[#lines + 1] = Protocol.player(p)
    end)
    for id, door in pairs(sim.world.open) do
        if (door.x - player.x)^2 + (door.z - player.z)^2 < sim.game.visibility^2 then
            lines[#lines + 1] = "D " .. id
        end
    end
    return table.concat(lines, "\n")
end

local function readPlayer(line, game)
    local id, name, x, z, yaw, speed, mode, wave =
        line:match("^P (%d+) ([%w_%-]+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%d+)$")
    if not id or not Protocol.validName(name) then return end
    local edge = game.layout.size * (game.layout.extent + 0.5)
    local p = {id = tonumber(id), name = name, x = x / 1000, z = z / 1000, yaw = yaw / 1000,
        speed = speed / 1000, mode = tonumber(mode), wave = wave / 1000}
    if p.id < 1 or p.id > game.capacity or not game.voices[p.mode] then return end
    if math.max(math.abs(p.x), math.abs(p.z)) >= edge or math.abs(p.yaw) > 3.15 then return end
    if p.speed > 100 or p.wave > 60 then return end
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
