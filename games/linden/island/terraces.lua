local Buckets = require("engine.world.buckets")
local Lanes = require("games.linden.island.lanes")
local houses = require("games.linden.island.neighbours")
local abs, min, max = math.abs, math.min, math.max

-- Give contiguous shops one level base. Follow the road height with a short sloping path.
return function(natural, fade)
    local pads, shops, groups = Buckets.new(32), Buckets.new(32), {}
    for _, site in ipairs(houses) do
        local group = site.adjoins and groups[site.adjoins] or {sum = 0, count = 0}
        local y = natural(site.x, site.z)
        local _, segment, t = Lanes.nearest(site.x, site.z, true)
        if segment then
            local level = segment.road.grade(segment.start + t)
            y = level + min(0.65, max(-0.65, (y - level) * 0.18))
        end
        group.sum, group.count = group.sum + y, group.count + 1
        groups[site] = group
    end
    for _, site in ipairs(houses) do
        local group = groups[site]
        site.y = group.sum / group.count
        if site.name then
            local w, d = site.w / 2 + 3, site.d / 2 + 3
            if site.yaw == 0 then d = d + 6 else w = w + 6 end
            shops:add({x = site.x, z = site.z, w = w, d = d}, site.x-w, site.z-d, site.x+w, site.z+d)
        end
        if site.y ~= 0 then
            local x, z = site.x, site.z
            local w, d = site.w / 2 + 11, site.d / 2 + 11
            pads:add(site, x-w, z-d, x+w, z+d)
        end
    end

    -- Blend outside the foundation only. Asphalt and its immediate verge keep their grade.
    local function grade(x, z, y, roadGap)
        if roadGap <= 4.5 then return y end
        local list = pads:at(x, z)
        if not list then return y end
        local weight, total, amount = 0, 0, 0
        for i = 1, #list do
            local p = list[i]
            local gap = max(abs(x - p.x) - p.w/2, abs(z - p.z) - p.d/2)
            if gap <= 2 then
                return y + (p.y - y) * fade((roadGap - 4.5) / 2.5)
            elseif gap < 11 then
                local influence = fade((11 - gap) / 9)
                local factor = influence / (gap - 2)^2
                weight, total = weight + factor, total + p.y * factor
                amount = max(amount, influence)
            end
        end
        if weight == 0 then return y end
        return y + (total / weight - y) * amount * fade((roadGap - 4.5) / 2.5)
    end

    -- Continue the pavement under the shopfronts without paving residential gardens.
    local function paved(x, z)
        local list = shops:at(x, z)
        if not list then return false end
        for i = 1, #list do
            local p = list[i]
            if abs(x - p.x) <= p.w and abs(z - p.z) <= p.d then return true end
        end
        return false
    end
    return grade, paved
end
