local Panels = require("games.linden.vehicles.utility.panels")
local Inserts = {}

-- A rounded rectangle in the XY plane, ordered counter-clockwise from the right edge.
function Inserts.outline(w, h, r, segments)
    local points = {}
    local a,b = w/2-r, h/2-r
    for corner = 0, 3 do
        local x = (corner == 0 or corner == 3) and a or -a
        local y = corner < 2 and b or -b
        for i = 0, segments do
            local angle = (corner+i/segments)*math.pi/2
            points[#points+1] = {x+r*math.cos(angle), y+r*math.sin(angle)}
        end
    end
    return points
end

function Inserts.cap(g, side, ring, color, front)
    local a = ring[1]
    for i = 2, #ring-1 do
        local b,c = ring[i], ring[i+1]
        if (side > 0) == front then b,c = c,b end
        g:triangle(side*a[1],a[2],a[3], side*b[1],b[2],b[3], side*c[1],c[2],c[3], color)
    end
end

-- Extrude a seat cushion or mirror housing and preserve the pitch of both end caps.
function Inserts.pad(g, x,y,z, w,h,d, color, pitch, radius, segments)
    local c,s = math.cos(pitch), math.sin(pitch)
    local function vertex(p, depth)
        return {x+p[1],y+p[2]*c-depth*s,z+p[2]*s+depth*c}
    end
    local front, back = {}, {}
    for i, p in ipairs(Inserts.outline(w,h,radius,segments)) do
        front[i],back[i] = vertex(p,-d/2), vertex(p,d/2)
    end
    for i = 1, #front do
        local j = i%#front+1
        Panels.side(g, 1, front[i],front[j],back[j],back[i], color)
    end
    Inserts.cap(g, 1, front, color, true)
    Inserts.cap(g, 1, back, color, false)
end

function Inserts.plate(g, side, color, x,y,z, w,h, radius, front)
    local ring = Inserts.outline(w, h, radius, 3)
    for _, p in ipairs(ring) do p[1],p[2],p[3] = p[1]+x,p[2]+y,z end
    Inserts.cap(g, side, ring, color, front)
end

function Inserts.lens(g, side, level, color, x,y,z, w,h, radius)
    if level ~= 0 then return Panels.bar(g, side, z, color, x-w/2,y-h/2, x+w/2,y+h/2) end
    Inserts.plate(g, side, color, x,y,z, w,h, radius, z < 0)
end

return Inserts
