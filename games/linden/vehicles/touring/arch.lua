local dark, liner = 0x243037, 0x141d23

-- The wheel lip turns in behind the tyre. The outer panel stops at the opening.
return function(p, z)
    local s, count = p.spec, p.near and 24 or 9
    local x, r, back = s.width, s.radius, s.track-s.radius
    local center = {back,r,z}
    local last, top, lip, fold, inside
    for i = 0, count do
        local a = i*math.pi/count
        local dy, dz = math.sin(a), -math.cos(a)
        local edge = {x, r+s.arch*dy, z+s.arch*dz}
        local crest = {x, s.ridge, edge[3]}
        local rim = {x+0.029, r+(r+0.042)*dy, z+(r+0.042)*dz}
        local roll = {x+0.008, r+(r+0.061)*dy, z+(r+0.061)*dz}
        local inner = {back, rim[2], rim[3]}
        if last then
            p:quad(last, top, crest, edge, p.paint)
            if p.near and not s.estate then
                p:quad(fold, last, edge, roll, p.paint)
                p:quad(lip, fold, roll, rim, p.paint)
            else
                p:quad(lip, last, edge, rim, s.estate and dark or p.paint)
            end
            p:quad(inside, lip, rim, inner, liner)
            p:triangle(center, inside, inner, liner)
        end
        last, top, lip, fold, inside = edge, crest, rim, roll, inner
    end
    local y = s.seatY+0.16
    for sign = -1, 1, 2 do
        local u, v = z+sign*s.arch, z+sign*(r+0.042)
        local a = {{x-0.042,y,u}, {x+0.005,y+0.045,u}, {x,r,u}}
        local b = {{x-0.011,y,v}, {x+0.028,y+0.045,v}, {x+0.029,r,v}}
        local c = {{back,y,v}, {back,y+0.045,v}, {back,r,v}}
        local function join(left, right, color)
            if sign < 0 then p:join(left,right,color) else p:join(right,left,color) end
        end
        if p.near and not s.estate then
            local seam = {a[1],a[2],{x+0.008,r,z+sign*(r+0.061)}}
            if sign < 0 then p:triangle(a[2],a[3],seam[3],p.paint)
            else p:triangle(a[2],seam[3],a[3],p.paint) end
            join(seam,b,p.paint)
        else
            join(a,b,s.estate and dark or p.paint)
        end
        join(b,c,liner)
    end
    p:quad({back,y,z-r-0.042}, {back,r,z-r-0.042}, {back,r,z+r+0.042}, {back,y,z+r+0.042}, liner)
end
