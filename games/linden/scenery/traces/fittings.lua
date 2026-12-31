local Fittings = {}

-- A plain colour keeps the same mesh usable with older geometry and placement probes.
function Fittings.shade(k, base, a, b, c)
    if k.g and k.g.vertexColors then return k.g:vertexColors(a,b,c) end
    return base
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
