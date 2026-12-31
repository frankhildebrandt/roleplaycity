local ring = require("games.linden.scenery.traces.ring")
local Fittings = {}

-- A plain colour keeps the same mesh usable with older geometry and placement probes.
function Fittings.shade(k, base, a, b, c)
    if k.g and k.g.vertexColors then return k.g:vertexColors(a,b,c) end
    return base
end

-- Turn the profile on its side. A horizontal roll exposes its first end as well.
function Fittings.roll(k, height, profile, segments)
    local axis = {}
    function axis:tri(x,y,z, u,v,w, a,b,c,color)
        k:tri(y,height+z,x, v,height+w,u, b,height+c,a,color)
    end
    ring(axis,profile,segments)
    local radius,x,color = unpack(profile[1])
    local y,z = height+radius,0
    for i = 1, segments do
        local a = i*2*math.pi/segments
        local u,v = height+radius*math.cos(a),radius*math.sin(a)
        k:tri(x,height,0, x,u,v, x,y,z,color)
        y,z = u,v
    end
end

-- Join two closed cross sections without burying end caps at each bend.
function Fittings.join(k, first, last, color)
    for i, a in ipairs(first) do
        local j = i%#first+1
        local b,c,d = first[j],last[j],last[i]
        k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3],color)
        k:tri(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3],color)
    end
end

-- The stock of the eye has a rounded outer edge and a clear bore.
function Fittings.eye(k, x,y,z, radius, gauge, color, flat)
    local last
    for i = 0, 8 do
        local angle = i*math.pi/4
        local s,c = math.sin(angle),math.cos(angle)
        local function point(r, h)
            if flat then return {x+r*s,y+h,z+r*c} end
            return {x+r*s,y-r*c,z+h}
        end
        local section = {
            point(radius,0), point(radius-gauge,-gauge),
            point(radius-2*gauge,0), point(radius-gauge,gauge),
        }
        if last then Fittings.join(k,last,section,color) end
        last = section
    end
end

return Fittings
