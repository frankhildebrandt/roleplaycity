local Block = require("games.linden.klint.homes.block")
local Slot = require("games.linden.klint.homes.slot")
local Units = require("games.linden.klint.homes.units")
local strip,wardrobe = 3,2.1
local foyer,guest,passage = 2.5,3.95,1.7
local corner = 4.6

-- The lines of one storey from the left to the right and from the garden to the terrace.
local function measure(b)
    local gap,left = b.gap,-b.w/2
    local core = left+b.spec.suite*gap
    local landing = b.d/2-b.front
    return {left=left,core=core,wing=core+2*gap,right=b.w/2,kitchen=b.w/2-2*gap,
        rear=-b.d/2,shaft=landing-b.corridor,landing=landing,front=b.d/2}
end

-- Stair and lift arrive on a landing of their own with a single door.
local function core(b,plan,at,upper)
    Block.stairwell(b,plan,Slot.new(plan,at.core,at.core+b.gap,at.rear,at.shaft),upper)
    Block.cabin(b,plan,Slot.new(plan,at.core+b.gap,at.wing,at.rear,at.shaft))
    plan:space("corridor",at.core,at.wing,at.shaft,at.landing,nil,"hall")
    return plan:door(at.wing,(at.shaft+at.landing)/2,true,1,"flat",0.94)
end

-- The owners reach their bedroom and their bathroom through the dressing room.
local function owners(plan,at,room)
    local low,edge = at.landing-strip,at.core-wardrobe
    room("bed",at.left,at.core,at.rear,low)
    room("dressing",edge,at.core,low,at.landing)
    room("bath",at.left,edge,low,at.landing)
    plan:door(edge+0.7,at.landing,false,-1,"room")
    plan:door(edge+0.7,low,false,-1,"room")
    plan:door(edge,(low+at.landing)/2,true,-1,"room")
end

-- Behind the foyer lies a guest suite. In the narrowest house a cloakroom leads to a large bathroom instead.
local function visitors(plan,at,room)
    local high = at.landing-foyer
    local low = at.rear+guest
    room("hall",at.wing,at.right,high,at.landing,"day").blind = "right"
    plan:door(at.wing+0.65,high,false,-1,"room")
    plan:door(at.wing+0.65,low,false,-1,"room")
    if at.right-at.wing<4 then
        room("dressing",at.wing,at.right,low,high)
        room("bath",at.wing,at.right,at.rear,low)
        return
    end
    room("hall",at.wing,at.wing+passage,low,high)
    room("bath",at.wing+passage,at.right,low,high)
    room("bed",at.wing,at.right,at.rear,low)
    plan:door(at.wing+passage,(low+high)/2,true,1,"room")
end

-- Living room, kitchen and foyer are one open space behind the terrace. Deep houses add a corner room with a view.
local function day(b,plan,at,room)
    local deep = b.front>9
    local edge = deep and at.front-corner or at.front
    room("living",at.left,at.kitchen,at.landing,at.front,"day")
    room("kitchen",at.kitchen,at.right,at.landing,edge,"day").blind = "right"
    if not deep then return end
    room(plan.level%2==1 and "study" or "bed",at.kitchen,at.right,edge,at.front)
    plan:door(at.kitchen,edge+0.75,true,1,"room")
end

-- Every second bay of the living room slides open onto the terrace.
local function terrace(b,plan,at,room,unit)
    local x1,x2 = b.terraces(plan.level)
    room("balcony",x1,x2,at.front,at.front+b.terrace)
    for x=at.left+b.gap/2,at.kitchen,2*b.gap do
        if x-b.gap/2>x1-0.3 and x+b.gap/2<x2+0.3 then
            plan:door(x,at.front,false,1,"terrace",0.9).unit = unit
        end
    end
end

-- One residence fills the whole storey around the stair and the lift.
return function(b,plan,_,upper)
    local at = measure(b)
    local door,unit = core(b,plan,at,upper),Units.open(b,plan.level)
    unit.form,unit.furnished,door.unit = "Residenz",true,unit
    local function room(kind,x1,x2,z1,z2,open)
        return plan:space(kind,x1,x2,z1,z2,unit,open and unit.id..open)
    end
    owners(plan,at,room)
    visitors(plan,at,room)
    day(b,plan,at,room)
    terrace(b,plan,at,room,unit)
end
