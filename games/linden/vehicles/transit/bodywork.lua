local quad = require("games.linden.vehicles.surfaces").quad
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

-- Sweep the flat nose into the side panels. Rows give height, width to the corner, depth and finish.
function Body.nose(g, join, width, rows, level)
    local count = level == 0 and 4 or 2
    local previous
    for k, row in ipairs(rows) do
        local y, flat, z, color = unpack(row)
        local line = {}
        for i = 0, count do
            local a = i*math.pi/(2*count)
            local x = flat + (width-flat)*math.sin(a)
            local v = join + (z-join)*math.cos(a)
            line[count+1-i], line[count+2+i] = {-x,y,v}, {x,y,v}
        end
        if previous then
            for i = 1, #line-1 do
                quad(g, previous[i], line[i], line[i+1], previous[i+1], color)
            end
        end
        if k == 1 or k == #rows then
            for i = 2, #line-1 do
                local a, b, c = line[1], line[i], line[i+1]
                if k > 1 then b, c = c, b end
                g:triangle(a[1],y,a[3], b[1],y,b[3], c[1],y,c[3], trim)
            end
        end
        previous = line
    end
end

-- The wheel opening reaches the sill. Only the lip projects beyond the painted side.
function Body.arch(g, spec, side, z, width, sill, top, paint, level)
    local r, count = spec.radius, ({12, 6, 5})[level+1]
    local inner = side*(spec.track-r*1.04)
    local last, lip, inside, high
    for i = -1, count+1 do
        local a = math.min(count, math.max(i, 0))*math.pi/count
        local dy, dz = math.sin(a), -side*math.cos(a)
        local foot = i < 0 or i > count
        local edge = {side*width, foot and sill or r+(r+0.1)*dy, z+(r+0.1)*dz}
        local rim = {side*(width+0.014), foot and sill or r+(r+0.057)*dy, z+(r+0.057)*dz}
        local back = {inner, rim[2], rim[3]}
        local cap = {edge[1], top, edge[3]}
        if last then
            if i >= 1 and i <= count then quad(g, last, high, cap, edge, paint) end
            quad(g, lip, last, edge, rim, trim)
            if level < 2 then quad(g, inside, lip, rim, back, liner) end
        end
        last, lip, inside, high = edge, rim, back, cap
    end
end

function Body.mirror(g, side, x, y, z, anchorX, anchorZ, color, near)
    local u = side*x
    g:tube(side*anchorX,y-0.21,anchorZ, u,y-0.145,z, 0.026,0.021,5,trim)
    g:box(u,y,z, 0.182,0.404,0.095,trim, -side*0.24)
    if not near then return end
    g:tube(side*anchorX,y+0.26,anchorZ+0.087, u,y+0.165,z, 0.019,0.017,5,trim)
    g:box(u+side*0.011,y+0.012,z-0.037, 0.162,0.359,0.057,color, -side*0.24)
    g:box(u-side*0.012,y+0.05,z+0.049, 0.156,0.264,0.012,0x93afba, -side*0.24)
    g:box(u-side*0.011,y-0.137,z+0.047, 0.15,0.077,0.016,0x728a92, -side*0.24,-0.19)
end

return Body
