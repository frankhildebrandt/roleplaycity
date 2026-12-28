local sin, cos, pi = math.sin, math.cos, math.pi

-- Trace the seam under the crown, then sweep out to a rolled elliptical edge.
local function section(cut, angle)
    local u, arc = sin(angle), cos(angle)
    local x = cut.width*u
    local root = -116*math.sqrt(1-((x-4*u)/93)^2)
    local tip = -116 + 18*u*u - cut.reach*arc*(1+(cut.square or 0.18)*u*u)
    local base, slope = cut.base or 34, cut.slope or 0.095
    local y = base - root*slope
    local lip = base + 116*slope + cut.rise - cut.drop*u*u
    local sign = cut.reverse and -1 or 1
    return function(t, down, rim)
        local width = x + ((rim or 0)-4*(1-t))*u
        local height = y + (lip-y)*t + 7*t*(1-t)
        local depth = (root+6)*(1-t) + tip*t - (rim or 0)*arc
        return {sign*width, height-down, sign*depth}
    end
end

-- The two rows of topstitching share vertices with the fabric, including at the short ends.
return function(mesh, far, cut, cloth, edge, under, stitch)
    local steps = far and 20 or 48
    local lines = {0, 0.5, 1}
    if stitch and not far then lines = {0, 0.36, 0.69, 0.80, 0.817, 0.91, 0.927, 1} end
    local rows, bottom, rim = {}, {}, {}
    for j = 1, #lines do rows[j], bottom[j] = {}, {} end
    for i = 1, steps+1 do
        local at = section(cut, pi*((i-1)/steps - 0.5))
        for j, t in ipairs(lines) do
            rows[j][i], bottom[j][i] = at(t, 0), at(t, 5)
        end
        rim[i] = at(1, 2.5, 1.7)
    end
    for j = 2, #lines do
        local color = (j == 5 or j == 7) and stitch or cloth
        mesh:strip(rows[j], rows[j-1], color)
        mesh:strip(bottom[j-1], bottom[j], under)
    end
    local top, low = rows[#lines], bottom[#lines]
    mesh:strip(rim, top, edge)
    mesh:strip(low, rim, edge)
    for i = 1, steps+1, steps do
        local a, b = {}, {}
        for j = 1, #lines do a[j], b[j] = rows[j][i], bottom[j][i] end
        if i == 1 then a, b = b, a end
        mesh:strip(a, b, edge)
        mesh:triangle(a[#a], b[#b], rim[i], edge)
    end
end
