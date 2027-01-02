local shapes = require("games.linden.vehicles.doors.shapes")
local Mesh = {}
local plain, handle = {cloth = 0x2a3338, leather = 0x3c474c}, 0xaab2b0
-- Shares of the height at which cloth changes to leather, to wood and back.
local bands = {0, 0.5, 0.78, 0.86, 1}

-- Doors wear the colours of the seats next to them.
local function fabrics(spec)
    local coach = spec.coach or {}
    local seats, trim = coach.seats or plain, coach.trim or {}
    return {seats.cloth, trim.leather or seats.cloth, trim.wood or seats.cloth, seats.cloth}, seats.leather
end

-- A card closes the panel towards the cabin, with an armrest and a handle on it.
local function card(g, door, spec)
    local cut, side = door.cuts[1], door.side
    local x, colors, leather = side * (cut.low + 0.002), fabrics(spec)
    local front, rear = {cut[1], cut[2]}, {cut[4], cut[3]}
    if side > 0 then front, rear = rear, front end
    local function at(post, share)
        local foot, head = post[1], post[2]
        return x, foot[2] + (math.min(head[2], cut.top or 0.98*head[2]) - foot[2])*share, foot[1] + (head[1]-foot[1])*share
    end
    for i, color in ipairs(colors) do
        local ax,ay,az = at(front, bands[i])
        local bx,by,bz = at(front, bands[i+1])
        local cx,cy,cz = at(rear, bands[i+1])
        local dx,dy,dz = at(rear, bands[i])
        g:triangle(ax,ay,az, bx,by,bz, cx,cy,cz, color)
        g:triangle(ax,ay,az, cx,cy,cz, dx,dy,dz, color)
    end
    if door.way == "leaf" then return end
    local length, middle = door.rear - door.front, (door.rear + door.front) / 2
    local belt, bottom = cut.top or cut[2][2], cut[1][2]
    local y = bottom + 0.62 * (belt - bottom)
    g:box(x, y, middle + 0.06 * length, 0.05, 0.05, 0.55 * length, leather)
    g:box(x, y + 0.11, door.front + 0.3 * length, 0.026, 0.024, 0.11, handle)
end

-- Take all doors out of a finished body. "parts" receives one geometry per door.
function Mesh.split(g, spec, parts, bare)
    for i, door in ipairs(shapes[spec]) do
        local part = Geometry.new()
        for _, cut in ipairs(door.cuts) do
            local corners = {}
            for _, corner in ipairs(cut) do
                for _, value in ipairs(corner) do corners[#corners+1] = value end
            end
            g:cut(part, door.side, cut.low, cut.high, corners)
        end
        if not bare then card(part, door, spec) end
        parts[i] = part
    end
end

return Mesh
