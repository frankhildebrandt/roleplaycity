-- A figure still walks through the least width without catching on the lining.
local Clearance = {reach=0.08,least=0.78}

-- The stretch of wall around a door that is free on both faces, between the walls that stand across.
function Clearance.around(plan,d)
    local line,along = d.upright and d.x or d.z,d.upright and d.z or d.x
    local low,high = -math.huge,math.huge
    for _,e in ipairs(plan.walls) do
        if e.kind=="wall" and e.upright~=d.upright and e.from<=line and e.to>=line then
            if e.at<along then low = math.max(low,e.at+e.far) else high = math.min(high,e.at+e.near) end
        end
    end
    return low,high
end

-- Floor plans place doors between the lines of the walls. Here each one moves aside until its casing fits beside the
-- wall, and becomes narrower where there is not enough room for both. Below the least width the casing gives way.
-- The leaf keeps its hinges beside the wall it moved away from. Terrace doors belong to a bay of the facade.
function Clearance.fit(plan)
    for _,d in ipairs(plan.doors) do
        if d.style~="lift" and d.style~="terrace" then
            local low,high = Clearance.around(plan,d)
            local key,before = d.upright and "z" or "x",d.upright and d.z or d.x
            d.width = math.min(d.width,math.max(Clearance.least,high-low-2*Clearance.reach))
            local half = d.width/2+math.min(Clearance.reach,(high-low-d.width)/2)
            d[key] = math.max(low+half,math.min(high-half,before))
            if d[key]~=before then d.hinge = d.hinge or d[key]>before and -1 or 1 end
        end
    end
end

return Clearance
