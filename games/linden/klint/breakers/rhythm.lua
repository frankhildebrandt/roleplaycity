-- Which bays of an apartment house are masonry. The same bays close on every floor between the lobby and the roof
-- storey, so the piers run through and the slabs no longer wrap the house in bands.
local Rhythm = {}
local faces = {"right","rear","left"}

-- Real rooms decide for themselves: every window of their plan stays, only walls may close.
local function planned(b,side,count,step,floor)
    local home,solid = b.residents,{}
    for i=1,count do
        local at = (i-(count+1)/2)*step
        if side<3 then at = -at end
        solid[i] = true
        for _,o in ipairs(home.plans[floor-1].openings) do
            if o.face==faces[side] and math.abs(o.at-at)<step/2 then solid[i] = false end
        end
    end
    return solid
end

local function composed(seed,count)
    local solid,i = {},1
    local turn = seed%4
    while i<=count do
        local wall = (turn==0 or turn==3) and 2 or 1
        for _=1,wall do solid[i],i = true,i+1 end
        i,turn = i+1+(turn+seed)%2,(turn+1)%4
    end
    for j=count+1,#solid do solid[j] = nil end
    return solid
end

local function merged(list,count)
    local runs,i = {},1
    while i<=count do
        local from = i
        while i<=count and list[i] do i = i+1 end
        if i>from then runs[#runs+1] = {from=from,to=i-1}
        else i = i+1 end
    end
    return runs
end

-- Piers of one wall as runs of bays, once for the floors above the lobby and once for the lobby itself.
function Rhythm.of(b,side,count,step)
    b.rhythm = b.rhythm or {}
    local known = b.rhythm[side]
    if known then return known end
    local upper,ground
    if b.residents then
        ground,upper = planned(b,side,count,step,1),{}
        for i=1,count do upper[i] = true end
        for floor=2,b.residents.top+1 do
            for i,wall in ipairs(planned(b,side,count,step,floor)) do upper[i] = upper[i] and wall end
        end
    else
        upper = composed(math.floor(b.seed/3)+side*5,count)
        ground = upper
    end
    known = {upper=upper,ground=ground,piers=merged(upper,count),foot=merged(ground,count),through=upper==ground}
    b.rhythm[side] = known
    return known
end

return Rhythm
