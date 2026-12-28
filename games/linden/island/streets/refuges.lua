-- Both crossings are on straight north-south roads. Flare only the east kerb.
local Refuges = {
    stations = {["Stadtring West"] = -143, ["Am Fährkai"] = 3500},
    offset = 2.15, half = 0.77, gap = 1.95, tip = 5.9,
    profile = {{6, 2.25}, {10, 2}, {18, 0.25}, {22, 0}},
}

-- The kerb and the signed road distance use the same piecewise linear widening.
function Refuges.flare(distance)
    local d, points = math.abs(distance), Refuges.profile
    if d >= points[#points][1] then return 0 end
    for i = 2, #points do
        local a, b = points[i-1], points[i]
        if d <= b[1] then
            local t = math.max(0, d - a[1]) / (b[1] - a[1])
            return a[2] + t * (b[2] - a[2])
        end
    end
end

return Refuges
