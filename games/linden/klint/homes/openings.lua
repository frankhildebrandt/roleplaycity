local Kinds = require("games.linden.klint.homes.kinds")
local Openings = {}

-- The four outer faces in the frame of the house. A face runs along X or, for the two sides, along Z.
function Openings.faces(b,level)
    if b.outline then return b.outline(level) end
    if b.faces then return b.faces(level) end
    return {
        {name="front",at=b.d/2+(level==0 and b.porch or 0),span=b.w,key="z2",low="x1",high="x2"},
        {name="rear",at=-b.d/2,span=b.w,key="z1",low="x1",high="x2"},
        {name="left",at=-b.w/2,span=b.d,key="x1",low="z1",high="z2",upright=true},
        {name="right",at=b.w/2,span=b.d,key="x2",low="z1",high="z2",upright=true},
    }
end

-- A window keeps clear of doors. A sliding door fills exactly one bay, so the next pane may follow at once.
local function blocked(plan,face,at,width)
    for _,d in ipairs(plan.doors) do
        local on,along = d.upright and d.x or d.z,d.upright and d.z or d.x
        if d.upright==(face.upright or false) and math.abs(on-face.at)<0.01
            and math.abs(along-at)<(width+(d.wide or d.width+0.2))/2 then return true end
    end
end

local function add(plan,face,space,at,width,low,high)
    if blocked(plan,face,at,width) then return end
    plan.openings[#plan.openings+1] = {face=face.name,line=face.at,upright=face.upright,at=at,
        width=width,low=low,high=high,space=space}
end

-- Rooms take the windows that the street wall already shows at their place.
local function regular(b,plan,face,space,bays,low,high)
    for i=1,bays.count do
        local at = (i-(bays.count+1)/2)*bays.gap
        if at-bays.width/2>space[face.low]+0.04 and at+bays.width/2<space[face.high]-0.04 then
            add(plan,face,space,at,bays.width,low,high)
        end
    end
end

local function lit(plan,space)
    for _,o in ipairs(plan.openings) do
        if o.space==space then return true end
    end
end

-- One window is enough for a bathroom. In a narrow one it moves aside and leaves a corner for the shower.
-- A house of its own derives its windows from the rooms behind them.
local function individual(b,plan,face,space,y)
    local span = space[face.high]-space[face.low]
    if span<1.1 or space.kind=="bath" and lit(plan,space) then return end
    local small = space.kind=="bath" or space.kind=="hall"
    local count = small and 1 or math.max(1,math.floor(span/2.7))
    local width = small and 0.62 or math.min(1.5,span/count-0.75)
    for i=1,count do
        local at = space[face.low]+(space.kind=="bath" and span<2.2 and 0.41 or (i-0.5)*span/count)
        add(plan,face,space,at,width,y+(small and 1.35 or 0.86),y+2.24)
    end
end

-- A sliding terrace door takes the whole bay, so the street wall leaves that pane out.
local function cut(b,plan,d,floor,bays,high)
    local front = d.z>0
    d.wide,d.height = bays.width,high-b.heights[plan.level]
    d.width = math.min(1.6,d.wide)
    b.cuts = b.cuts or {front={},rear={}}
    local list = front and b.cuts.front or b.cuts.rear
    list[floor] = list[floor] or {}
    list[floor][math.floor(d.x/bays.gap+(bays.count+1)/2+0.5)] = true
end

-- A room may be blind on one face where cupboards cover the glass.
function Openings.fit(b,plan)
    plan.openings = {}
    if b.glazing then return b.glazing(b,plan) end
    local y,window = b.heights[plan.level],b.window and b.window(plan.level)
    for _,d in ipairs(plan.doors) do
        if window and d.style=="terrace" and not d.street then
            cut(b,plan,d,window.floor,b.bays,window.high)
        end
    end
    for _,face in ipairs(Openings.faces(b,plan.level)) do
        if not (b.shared and b.shared[face.name]) then
            for _,space in ipairs(plan.spaces) do
                if Kinds[space.kind].glazed and space.blind~=face.name and math.abs(space[face.key]-face.at)<0.01 then
                    if window then
                        regular(b,plan,face,space,face.upright and b.sides or b.bays,window.low,window.high)
                    elseif window==nil then individual(b,plan,face,space,y) end
                end
            end
        end
    end
end

return Openings
