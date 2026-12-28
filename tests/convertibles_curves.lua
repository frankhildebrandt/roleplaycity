local function key(p)
    return ("%.5f/%.5f/%.5f"):format(p[1],p[2],p[3])
end

-- Check the actual edges the renderer can smooth, including the seam with the plate plane.
local function corners(faces, spec, level, paint, z)
    local seen, count = {}, 0
    local threshold = math.cos(math.rad(spec.smooth))
    for _, face in ipairs(faces) do
        if face.color == paint then
            for i = 1, 3 do
                local a, b = face[i], face[i%3+1]
                if a[1] > 0.62 and math.abs(a[3]-z) < 0.12 and a[1] == b[1] and a[3] == b[3]
                   and math.min(a[2],b[2]) == 0.31 and math.max(a[2],b[2]) > 0.5 then
                    local u, v = face.normal, seen[key(b)..key(a)]
                    if v then
                        assert(u[1]*v[1]+u[2]*v[2]+u[3]*v[3] >= threshold, "Sharp corner in the wing")
                        count = count+1
                    else
                        seen[key(a)..key(b)] = u
                    end
                end
            end
        end
    end
    assert(count >= (level == 0 and 7 or 4), "Unmatched edges on the curved body")
end

return function(mesh, spec, level, paint)
    if level == 2 then return end
    for side = -1, 1, 2 do
        corners(mesh.triangles, spec, level, paint, side < 0 and spec.frontZ or spec.rearZ)
        local arc, count = {}, 0
        for _, face in ipairs(mesh.triangles) do
            for _, p in ipairs(face) do
                local y, z = p[2]-spec.radius, p[3]-side*spec.axle
                if p[1] > spec.track and y >= 0 and math.abs(y*y+z*z-(spec.radius+0.045)^2) < 1e-7 then
                    if not arc[key(p)] then count = count+1 end
                    arc[key(p)] = true
                end
            end
        end
        assert(count >= (level == 0 and 21 or 13), "Coarse wheel opening")
    end
end
