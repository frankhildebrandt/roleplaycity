local Site = require("games.linden.klint.kcpd.site")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Loudspeaker = {desks = {}}

local function inside(room, p)
    return p.x >= room.left and p.x < room.right and p.z >= room.front and p.z < room.back
end

-- Each box hangs on the wall with the mirror and stands for the mouth of whoever its microphone picks up. Whether
-- it is on belongs to the world and travels with the open doors nearby, so everybody in the room hears the same.
local function box(b, room, x, z, side)
    b:box(x, 2.36, z + side * 0.2, 0.4, 0.56, 0.2, F.navy)
    b:box(x, 2.41, z + side * 0.305, 0.32, 0.38, 0.012, 0x171f24)
    for i = -3, 3 do b:box(x, 2.41 + i * 0.05, z + side * 0.313, 0.3, 0.012, 0.01, F.steel) end
    b:box(x + 0.12, 2.145, z + side * 0.306, 0.045, 0.045, 0.02, 0x2c3a33)
    room.door.switchId = room.door.id + 900000
    return {id = room.door.switchId, x = Site.x + x, z = Site.z + z + side * 0.4, head = Site.heights[0] + 2.36,
            lampX = Site.x + x + 0.12, lampZ = Site.z + z + side * 0.32, yaw = side == 1 and 0 or math.pi,
            tone = "speaker", state = {floor = 0}}
end

-- One desk serves one interview: listen plays the interview next door, talk plays the desk in the interview.
function Loudspeaker.fit(b, interview, monitor, x, z, side)
    Loudspeaker.desks[#Loudspeaker.desks + 1] = {
        interview = interview, monitor = monitor, x = Site.x + x, z = Site.z + z, side = side,
        listen = box(b, monitor, x, z, side), talk = box(b, interview, x, z, -side),
    }
end

-- Both chairs are within reach of the switches and the microphone. The back of the room is not.
local function seated(desk, p)
    return inside(desk.monitor, p) and desk.side * (p.z - desk.z) < 2.7 and p.x - desk.x < 5
end

local function downstairs(p)
    return p and p.state and (p.state.floor or 0) == 0 and Site.inside(p.x, p.z)
end

function Loudspeaker.near(p)
    if not downstairs(p) then return end
    local s = p.state
    if p.flight or s.car or s.carry or s.lift or s.ragdoll or s.bed then return end
    for _, desk in ipairs(Loudspeaker.desks) do
        if seated(desk, p) then return desk end
    end
end

function Loudspeaker.toggle(world, p, name)
    local desk = Loudspeaker.near(p)
    if not desk then return false end
    local id = desk[name].id
    world.open[id] = not world.open[id] or nil
    return true
end

-- Nobody should be overheard because the last operator walked away with the microphone on.
function Loudspeaker.step(world, players)
    for _, desk in ipairs(Loudspeaker.desks) do
        if world.open[desk.talk.id] then
            local manned
            for _, p in pairs(players) do manned = manned or downstairs(p) and seated(desk, p) end
            if not manned then world.open[desk.talk.id] = nil end
        end
    end
end

-- A whisper stays below what the microphones pick up.
function Loudspeaker.carrying(world, speaker, range)
    if range < 5 or not next(world.open) or not downstairs(speaker) then return end
    for _, desk in ipairs(Loudspeaker.desks) do
        if world.open[desk.listen.id] and inside(desk.interview, speaker) then return desk.listen end
        if world.open[desk.talk.id] and seated(desk, speaker) then return desk.talk end
    end
end

function Loudspeaker.label(fonts, cell, open)
    for _, desk in ipairs(Loudspeaker.desks) do
        for _, name in ipairs({"listen", "talk"}) do
            local at = desk[name]
            if open[at.id] and math.abs(at.x - cell.x) <= 24 and math.abs(at.z - cell.z) <= 24 then
                fonts.bold:sign("·", at.lampX, at.head - 0.215, at.lampZ, 0.3, at.yaw, 0x7dffa0, 0.036)
            end
        end
    end
end

return Loudspeaker
