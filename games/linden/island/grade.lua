local min, max = math.min, math.max

-- Fit a gentle vertical profile to the natural surface. Junctions keep their exact elevations.
return function(road, height)
    local steps = math.ceil(road.meters / 20)
    local span = road.meters / steps
    local rise = span * (road.kind == "main" and 0.095 or 0.125)
    local points, levels = road.points, {}
    local i, sum = 2, 0
    for k = 0, steps do
        local a, b = points[i - 1], points[i]
        local length = math.sqrt((b.x - a.x)^2 + (b.z - a.z)^2)
        while sum + length < k * span and i < #points do
            sum, i = sum + length, i + 1
            a, b = points[i - 1], points[i]
            length = math.sqrt((b.x - a.x)^2 + (b.z - a.z)^2)
        end
        local t = (k * span - sum) / length
        levels[k] = height(a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t)
    end
    levels[1], levels[steps - 1] = levels[0], levels[steps]
    for k = 2, steps - 2 do
        local y = levels[k - 1]
        levels[k] = max(y - rise, min(y + rise, levels[k]))
    end
    for k = steps - 2, 2, -1 do
        local y = levels[k + 1]
        levels[k] = max(y - rise, min(y + rise, levels[k]))
    end
    local smooth = {[0] = levels[0], [steps] = levels[steps]}
    for k = 1, steps - 1 do
        smooth[k] = (levels[k - 1] + 2 * levels[k] + levels[k + 1]) * 0.25
    end
    return function(distance)
        local f = distance / span
        local index = min(steps - 1, math.floor(f))
        return smooth[index] + (smooth[index + 1] - smooth[index]) * (f - index)
    end
end
