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
            y = level + min(0.28, max(-0.28, (y - level) * 0.18))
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
            -- Extend the level foundation 2.5 m past the entrance for stalls and bike racks.
            local u = site.yaw == 90 and 1.25 or 0
            local v = 1.25 - u
            local x, z = site.x + u * site.facing, site.z + v * site.facing
            local w, d = site.w / 2 + u, site.d / 2 + v
            local pad = {x = x, z = z, y = site.y, w = w, d = d}
            pads:add(pad, x-w-11, z-d-11, x+w+11, z+d+11)
        end
    end

    -- Blend outside the foundation only. Asphalt and its immediate verge keep their grade.
    local function grade(x, z, y, roadGap)
        if roadGap <= 2.25 then return y end
        local list = pads:at(x, z)
        if not list then return y end
        local verge = fade((roadGap - 2.25) / 2.5)
        local weight, total, amount = 0, 0, 0
        for i = 1, #list do
            local p = list[i]
            local gap = max(abs(x - p.x) - p.w, abs(z - p.z) - p.d)
            if gap <= 0.25 then
                return y + (p.y - y) * verge
            elseif gap < 11 then
                local influence = fade((11 - gap) / 10.75)
                local factor = influence / (gap - 0.25)
                weight, total = weight + factor, total + p.y * factor
                amount = max(amount, influence)
            end
        end
        if weight == 0 then return y end
        return y + (total / weight - y) * amount * verge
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
