-- Revolve a profile around Y, leaving the underside against the support open.
-- Each row gives radius, height and strip colour. End on the axis to cap a vessel.
return function(k, profile, segments, pattern)
    local s, c = 0, 1
    for i = 1, segments do
        local a = i*2*math.pi/segments
        local u, v = math.sin(a), math.cos(a)
        for j = 1, #profile-1 do
            local p, q = profile[j], profile[j+1]
            local r, y, t, h = p[1], p[2], q[1], q[2]
            local color = pattern and pattern(i,j) or p[3]
            k:tri(r*s,y,r*c, r*u,y,r*v, t*u,h,t*v, color)
            if t > 0 then k:tri(r*s,y,r*c, t*u,h,t*v, t*s,h,t*c, color) end
        end
        s, c = u, v
    end
end
