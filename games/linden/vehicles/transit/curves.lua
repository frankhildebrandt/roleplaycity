local quad = require("games.linden.vehicles.surfaces").quad
local Frames = require("games.linden.vehicles.transit.frames")
local Glass = require("games.linden.vehicles.glass")
local Curves = {}

-- Trace one end from side to side. The two quarter ellipses meet the flat panel tangentially.
local function arc(y, width, flat, z, join, steps)
    local points, sign = {}, z < join and 1 or -1
    for i = 0, steps do
        local a = i*math.pi/(2*steps)
        local x = sign*(flat+(width-flat)*math.sin(a))
        local p = join+(z-join)*math.cos(a)
        points[steps+1-i], points[steps+2+i] = {-x,y,p}, {x,y,p}
    end
    return points
end

local function cap(g, points, color, top)
    for i = 2, #points-1 do
        local a, b, c = points[1], points[i], points[i+1]
        if top then b, c = c, b end
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    end
end

local function band(g, a, b, color, ends)
    for i = 1, #a-1 do
        if not ends or i <= ends or i >= #a-ends then quad(g, a[i], b[i], b[i+1], a[i+1], color) end
    end
end

-- Recess the windscreen halfway around the bend to leave the driver a slim A-pillar.
local function glazing(g, lower, upper, bottom, top, join, width, steps)
    local ends = join < 0 and steps/2 or steps
    local inset = join < 0 and 0.047 or -0.047
    local function inside(row, y)
        return arc(y or row[1], width-0.065, row[2], row[3]+inset, join, steps/2)
    end
    local a, b = inside(bottom), inside(top)
    band(g, lower, upper, top[4], ends)
    band(g, b, a, top[4], ends/2)
    band(g, a, inside(bottom, 0.344), top[4])
    cap(g, lower, top[4], true)
    local low, high = lower[#lower-ends], upper[#upper-ends]
    Glass.across(g, join < 0, {math.abs(low[1]),low[2],low[3]+inset/2}, {math.abs(high[1]),high[2],high[3]+inset/2})
    Frames.window(g, lower[ends+1], upper[ends+1], a[ends/2+1], top[4], top[5], math.min(steps, 6))
end

-- Rows give height, half-width of the flat panel, depth, colour and optional window radius.
function Curves.endPanel(g, join, width, rows, steps, trim)
    local last
    for k, row in ipairs(rows) do
        local y, flat, z, color, window = unpack(row)
        local line = arc(y, width, flat, z, join, steps)
        if not last then
            cap(g, line, trim, false)
        elseif window then
            glazing(g, last, line, rows[k-1], row, join, width, steps)
        else
            band(g, last, line, color)
        end
        last = line
    end
    if not rows[#rows][5] then cap(g, last, trim, true) end
end

-- Roll the roof over fixed corner centres, ending horizontally at the top face.
function Curves.crown(rows, top, radius, count, color)
    local y, width, front, rear, r = unpack(rows[#rows])
    for i = 1, count do
        local a = i*math.pi/(2*count)
        local d = radius*(1-math.cos(a))
        rows[#rows+1] = {y+(top-y)*math.sin(a), width-d, front+d, rear-d, r-d, color}
    end
end

-- Full horizontal rings use the same end curves as the windscreen pillars.
function Curves.shell(g, rows, color, steps)
    local last
    for _, row in ipairs(rows) do
        local y, w, front, rear, r, finish = unpack(row)
        local points = arc(y, w, w-r, front, front+r, steps)
        local back = arc(y, w, w-r, rear, rear-r, steps)
        for _, p in ipairs(back) do points[#points+1] = p end
        if last then
            band(g, last, points, finish)
            quad(g, last[#last], points[#points], points[1], last[1], finish)
        elseif color then
            cap(g, points, color, false)
        end
        last = points
    end
    cap(g, last, rows[#rows][6], true)
end

return Curves
