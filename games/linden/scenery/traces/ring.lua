-- Revolve a closed profile around Y, going up the outside and down the inside.
-- Each row gives radius, height and strip colour. A pattern can override individual panels.
return function(k, profile, segments, pattern)
    local s, c = 0, 1
    for i = 1, segments do
        local a = i*2*math.pi/segments
        local u, v = math.sin(a), math.cos(a)
        for j, p in ipairs(profile) do
            local q = profile[j%#profile+1]
            local r, y, t, h = p[1], p[2], q[1], q[2]
            local color = pattern and pattern(i,j) or p[3]
            k:tri(r*s,y,r*c, r*u,y,r*v, t*u,h,t*v, color)
            k:tri(r*s,y,r*c, t*u,h,t*v, t*s,h,t*c, color)
        end
        s, c = u, v
    end
end
