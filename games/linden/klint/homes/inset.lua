local gap = 0.005

-- Outer walls stand entirely on the indoor side, so one of their two faces lies on the line of the facade.
local function outer(walls)
    local list = {}
    for _,e in ipairs(walls) do
        if e.kind=="wall" and (e.near==0 or e.far==0) then list[#list+1] = e end
    end
    return list
end

local function trim(p,e)
    local across,along = e.upright and 1 or 3,e.upright and 3 or 1
    local out = e.far==0 and 1 or -1
    local half = p[along+3]/2
    if math.abs(p[across]+out*p[across+3]/2-e.at)>1e-6 or p[along]+half<=e.from or p[along]-half>=e.to then return end
    p[across],p[across+3] = p[across]-out*gap/2,p[across+3]-gap
end

-- The facade already draws the outer face. Rooms end just behind it, or both would fight for the same depth.
return function(parts,walls)
    for _,e in ipairs(outer(walls)) do
        for _,p in ipairs(parts) do trim(p,e) end
    end
end
