local Buckets = require("engine.world.buckets")
local Lines = require("games.linden.scenery.runoff.lines")
-- Kerbs lead the rain to the drains. A city hands over pieces of kerb for lines.lua. Each line is cut at its drains into
-- reaches {points =, length =, drains = {first, last}}, whose points count the metres in t.
local Channels = {}
Channels.__index = Channels
local min, max, abs, ceil = math.min, math.max, math.abs, math.ceil

-- lift of the water, half the length of a grate and the longest strip, all in metres. With spacing, lines without a drain
-- of their own get some. Places with cover(x, z) let no rain through.
function Channels.new(look)
    return setmetatable({look = look, tiles = Buckets.new(48), drains = Buckets.new(48)}, Channels)
end

-- The place for a drain closest to the wanted one. Lowered kerbs and sharp turns leave no room for the iron.
local function room(line, grate, wanted)
    local best, at, after = math.huge, nil, nil
    for i = 2, #line do
        local a, b = line[i-1], line[i]
        if b.t - a.t > 2 * grate and not a.low and not b.low then
            local t = max(a.t + grate, min(b.t - grate, wanted))
            if abs(t - wanted) < best then best, at, after = abs(t - wanted), Lines.between(a, b, t), i end
        end
    end
    return at, after
end

-- Spread drains over a line without any. Short remains of a kerb stay dry.
local function furnish(line, look)
    for _, p in ipairs(line) do if p.drain then return end end
    local count, last = ceil(line.length / look.spacing - 0.17), -look.spacing
    for n = 1, count do
        local p, i = room(line, look.grate, (n - 0.5) / count * line.length)
        if p and p.t > last + look.spacing / 4 then
            p.drain, last = true, p.t
            table.insert(line, i, p)
        end
    end
end

function Channels:keep(points)
    local a, b = points[1], points[#points]
    local reach = {points = points, drains = {a.drain or false, b.drain or false}, length = b.t - a.t}
    if not (a.drain or b.drain) then return end
    local left, right, top, bottom = math.huge, -math.huge, math.huge, -math.huge
    for _, p in ipairs(points) do
        left, right, top, bottom = min(left, p.x), max(right, p.x), min(top, p.z), max(bottom, p.z)
    end
    self.tiles:add(reach, left + 24, top + 24, right + 24, bottom + 24)
end

function Channels:cut(line)
    local points = {line[1]}
    for i = 2, #line do
        local p = line[i]
        points[#points + 1] = p
        if p.drain then
            self.drains:add(p, p.x + 24, p.z + 24, p.x + 24, p.z + 24)
            self:keep(points)
            points = {p}
        end
    end
    if #points > 1 then self:keep(points) end
end

function Channels:build(pieces)
    for _, line in ipairs(Lines.build(pieces)) do
        if self.look.spacing then furnish(line, self.look) end
        self:cut(Lines.turn(line))
    end
    return self
end

local function at(reach, metres)
    local points = reach.points
    local t = points[1].t + metres
    for i = 2, #points do
        if t <= points[i].t or i == #points then return Lines.between(points[i-1], points[i], t) end
    end
end

-- Visit the corners of a reach and points in between, at most a step apart, from one place towards another.
function Channels.trace(reach, from, to, step, visit)
    local points, sign = reach.points, to > from and 1 or -1
    local base, last = points[1].t, from
    visit(at(reach, from), from)
    for n = 1, #points do
        local t = points[sign > 0 and n or #points + 1 - n].t - base
        if (to - t) * sign < 0 then t = to end
        local way = (t - last) * sign
        if way > 0.001 then
            local count = ceil(way / step)
            for k = 1, count do
                local metres = last + (t - last) * k / count
                visit(at(reach, metres), metres)
            end
            last = t
        end
    end
end

-- Where the water of a level reach between two drains parts. Around a corner all of it runs to the drain closest to it.
function Channels.crest(reach)
    local points, half = reach.points, reach.length / 2
    local first, last = points[1], points[#points]
    if first.u * last.u + first.v * last.v > 0.7 then return half end
    local least, corner = math.huge, half
    for _, p in ipairs(points) do
        local lean = abs(p.u * (first.u - last.u) + p.v * (first.v - last.v))
        if lean < least then least, corner = lean, p.t - first.t end
    end
    return corner < half and reach.length or 0
end

return Channels
