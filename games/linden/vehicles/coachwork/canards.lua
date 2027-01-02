local carbon = 0x3d1b2227

-- Small blades on the corners of the nose that press the front down. Each runs along the plan from one place
-- {way, height} to another and stands "out" from the metal at its rear end.
return function(body)
    local hull = body.hull
    for _, blade in ipairs(body.shape.canards) do
        local upper, lower = {}, {}
        for i = 0, 5 do
            local t = i/5
            local u, y = blade.from[1] + (blade.to[1]-blade.from[1])*t, blade.from[2] + (blade.to[2]-blade.from[2])*t^1.5
            local out = blade.out * math.sin(math.pi/2 * math.min(1, 1.6*t))
            local root, tip = hull:at("wall", u, y, 0.01), hull:at("wall", u, y + 0.1*out, -out)
            upper[i+1], lower[i+1] = {root, tip}, {{root[1], root[2]-0.008, root[3]}, {tip[1], tip[2]-0.004, tip[3]}}
        end
        body:grid(upper, carbon, true)
        body:grid(lower, carbon)
        local edge = {}
        for i, row in ipairs(upper) do edge[i] = {lower[i][2], row[2]} end
        body:grid(edge, blade.accent and body.accent or carbon)
        body:quad(lower[6][1], lower[6][2], upper[6][2], upper[6][1], carbon)
    end
end
