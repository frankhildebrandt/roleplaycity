local quad = require("games.linden.vehicles.surfaces").quad
local Frames = require("games.linden.vehicles.transit.frames")
local Body = {}
local trim, liner = 0x202e34, 0x121c22

-- A painted face on the end or flank. Positive width always runs to the viewer's right.
function Body.face(g, x, y, z, width, height, color, side)
    local dx = side and 0 or (z < 0 and -width or width)*0.5
    local dz = side and -side*width*0.5 or 0
    local low, high = y-height*0.5, y+height*0.5
    quad(g, {x-dx,low,z-dz}, {x+dx,low,z+dz}, {x+dx,high,z+dz}, {x-dx,high,z-dz}, color)
end

function Body.disc(g, side, x, y, z, radius, count, color)
    local dx, dz = side and 0 or radius, side and -side*radius or 0
    local u, v, w = x+dx, y, z+dz
    for i = 1, count do
        local a = i*math.pi*2/count
        local p, q, r = x+dx*math.cos(a), y+radius*math.sin(a), z+dz*math.cos(a)
        g:triangle(x,y,z, u,v,w, p,q,r, color)
        u, v, w = p, q, r
    end
end

-- The wheel opening reaches the sill. Only the lip projects beyond the painted side.
function Body.arch(g, spec, side, z, width, sill, top, paint, level)
    local r, count = spec.radius, ({24, 10, 5})[level+1]
    local inner = side*(spec.track-r*1.04)
    local last, lip, inside, high, shoulder, roll
    for i = -1, count+1 do
        local a = math.min(count, math.max(i, 0))*math.pi/count
        local dy, dz = math.sin(a), -side*math.cos(a)
        local foot = i < 0 or i > count
        local function point(offset, rise)
            return {side*(width+rise), foot and sill or r+(r+offset)*dy, z+(r+offset)*dz}
        end
        local edge = point(0.1, 0)
        local rim = point(0.057, level == 0 and 0.005 or 0.014)
        local outer = level == 0 and point(0.079, 0.013)
        local innerLip = level == 0 and point(0.066, 0.012)
        local back = {inner, rim[2], rim[3]}
        local cap = {edge[1], top, edge[3]}
        if last then
            if i >= 1 and i <= count then quad(g, last, high, cap, edge, paint) end
            if level == 0 then
                quad(g, shoulder, last, edge, outer, trim)
                quad(g, roll, shoulder, outer, innerLip, trim)
                quad(g, lip, roll, innerLip, rim, trim)
            else
                quad(g, lip, last, edge, rim, trim)
            end
            if level < 2 then quad(g, inside, lip, rim, back, liner) end
        end
        last, lip, inside, high = edge, rim, back, cap
        shoulder, roll = outer, innerLip
    end
end

function Body.mirror(g, side, x, y, z, anchorX, anchorZ, color, near)
    local u = side*x
    g:tube(side*anchorX,y-0.21,anchorZ, u,y-0.145,z, 0.026,0.021,near and 6 or 5,trim)
    if not near then return g:box(u,y,z, 0.182,0.404,0.095,trim, -side*0.24) end
    g:tube(side*anchorX,y+0.26,anchorZ+0.087, u,y+0.165,z, 0.019,0.017,6,trim)
    Frames.mirror(g, u,y,z,-side*0.24,color,trim)
end

return Body
