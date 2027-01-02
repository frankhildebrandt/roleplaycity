local Delta = require("engine.delta")
local Views = {}

-- The profile key of a figure is nobody's business. It would tell which figures belong to the team or to a guest role.
-- Clients only need to notice that another figure took over a slot, so the number of its arrival is enough.
local function label(p)
    return p.managed and "Figur-" .. p.arrival or p.name
end

-- One figure as the audience takes it: slot, place, the numbers of the pose, name, state and the full line.
local function describe(sim, p, extra)
    local state, x, z, yaw, speed = extra(p, sim.game)
    local name = label(p)
    return {p.id, p.x, p.z, x, z, yaw, speed, name, state, ("P %d %s %d %d %d %d %s"):format(p.id, name, x, z, yaw, speed, state)}
end

local function frame(rows, own)
    local poses = net and net.Audience and net.Audience.new()
    local lines = not poses and {}
    local function add(row)
        if poses then poses:add(unpack(row)) else lines[row[1]] = row[10] end
    end
    for _, row in ipairs(rows) do add(row) end
    if own then add(own) end
    return {poses = poses, lines = lines, batches = {}}
end

-- Build once per tick. The history only retains poses and the observer's visible slots. Each hidden player gets a frame of
-- its own in "behind" with everybody in sight and that player, so two of them do not see each other either.
function Views.rows(sim, extra)
    local rows = {}
    for _, player in pairs(sim.present) do rows[#rows + 1] = describe(sim, player, extra) end
    local open = frame(rows)
    open.behind = {}
    for _, player in pairs(sim.players) do
        if player.hidden then open.behind[player] = frame(rows, describe(sim, player, extra)) end
    end
    return open
end

-- Map scripts can still inspect an uncompressed snapshot under standalone LuaJIT.
local function fullView(sim, frame, player)
    local lines = {}
    sim.interest:near(player, sim.game.visibility, function(p) lines[#lines + 1] = frame.lines[p.id] end)
    if player.hidden then lines[#lines + 1] = frame.lines[player.id] end
    return {rows = table.concat(lines, "\n"), tail = ""}
end

-- Sharing requires both sets and the same confirmed tick. Slots start at 1, so zero separates the keys.
local function encode(sim, frame, player, base)
    local poses = frame.poses
    if not poses then return fullView(sim, frame, player) end
    local slots = poses:at(player.x, player.z, sim.game.visibility)
    local tick, previous = base and base.tick or -1, base and base.slots or ""
    local cache = frame.batches[tick] or {}
    frame.batches[tick] = cache
    local key = slots .. "\0" .. previous
    if not cache[key] then
        local rows, tail = poses:encode(slots, base and base.poses, previous)
        cache[key] = {rows = rows, tail = tail, slots = slots}
    end
    return cache[key]
end

-- Door distances are independent of player visibility, even for observers at the same table.
function Views.packet(sim, player, frame, base)
    frame = player.hidden and frame.behind[player] or frame
    if not frame.poses then base = nil end
    local packet = encode(sim, frame, player, base)
    local doorList = {}
    sim.world:openDoorsNear(player, sim.game.visibility, function(id)
        doorList[#doorList + 1] = "D " .. id
    end)
    local doors = table.concat(doorList, "\n")
    local view = {tick = sim.tick, poses = frame.poses, slots = packet.slots, count = sim.count, doors = doors}
    if base and packet.rows == "" and sim.count == base.count and doors == base.doors and
       sim.tick > base.tick and sim.tick - base.tick <= 255 then
        return Delta.motion(sim.tick, sim.tick - base.tick, packet.tail), view, packet.tail == ""
    end
    local kind = packet.tail == "" and "S" or "B"
    local header = ("%s %d %d"):format(kind, sim.tick, sim.count)
    if base then header = header .. " " .. base.tick end
    local between = doors ~= "" and packet.rows ~= "" and "\n" or ""
    local data = header .. "\n" .. doors .. between .. packet.rows .. packet.tail
    return data, view
end

return Views
