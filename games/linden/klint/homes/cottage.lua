local Slot = require("games.linden.klint.homes.slot")
local Units = require("games.linden.klint.homes.units")
local Cottage = {}
local strip,shaft,passage = 1.3,2.3,1.31

local function ground(plan,s,low,b)
    local w,d = s.width,s.depth
    local hall = 1.7
    s:space("hall",0,hall,0,low,"hall")
    s:space("living",hall,w,0,low)
    s:along(hall,low-0.75,1)
    s:space("hall",0,w,low,low+strip,"hall")
    s:space("stair",0,shaft,low+strip,d,"hall")
    local left = shaft
    if w-shaft>5.2 then
        s:space("bath",shaft,shaft+1.75,low+strip,d)
        s:across(shaft+0.875,low+strip,1)
        left = shaft+1.75
    end
    s:space("kitchen",left,w,low+strip,d)
    s:across(left+0.8,low+strip,1)
    local door = s:across(hall/2,0,1,"house",0.98)
    door.unit,door.street = s.unit,true
    if b.spec.garden then
        local out = s:across((left+w)/2,d,-1,"terrace",0.94)
        out.unit,out.street = s.unit,true
        s:space("garden",0.1,w-0.1,d,d+b.spec.garden)
    end
end

local function upstairs(plan,s,low,seed)
    local w,d = s.width,s.depth
    s:space("hall",0,w,low,low+strip,"hall")
    s:space("stair",0,shaft,low+strip,d,"hall")
    local split = w>=6.8 and w*(seed%2==0 and 0.5 or 0.56) or w
    s:space("bed",0,split,0,low)
    s:across(split/2,low,-1)
    if split<w then
        s:space("bed",split,w,0,low)
        s:across((split+w)/2,low,-1)
    end
    local bath = w-shaft>5 and 2.3 or w-shaft
    s:space("bath",shaft,shaft+bath,low+strip,d)
    s:across(shaft+bath/2,low+strip,1)
    if shaft+bath<w then
        s:space("bed",shaft+bath,w,low+strip,d)
        s:across((shaft+bath+w)/2,low+strip,1)
    end
end

-- A house keeps its own stair. Semi-detached halves mirror each other at the party wall.
function Cottage.storey(b,plan,_,upper)
    local halves = b.spec.halves or 1
    for i=1,halves do
        local x = -b.w/2+(i-1)*b.w/halves
        local s = Slot.new(plan,x,x+b.w/halves,b.d/2,-b.d/2,i==2 or halves==1 and b.spec.flip)
        if plan.level==0 then
            s.unit = Units.open(b,0,nil,halves==1 and "1" or string.char(64+i))
            s.unit.form = b.spec.form
        else s.unit = b.units[i] end
        local low = s.depth*0.44
        if plan.level==0 then ground(plan,s,low,b) else upstairs(plan,s,low,b.seed+plan.level) end
        if upper then
            plan:flight(s:x(shaft/2),s:z(low+strip),-s.side,shaft/2-0.14,s.depth-low-strip,upper,s.unit)
        end
    end
end

-- A mobile home is one long row: bedroom, bathroom with passage, kitchen and living room.
function Cottage.trailer(b,plan)
    local s = Slot.new(plan,-b.w/2,b.w/2,b.d/2,-b.d/2,b.spec.flip)
    s.unit = Units.open(b,0,nil,"1")
    s.unit.form = "Wohnwagen"
    local w,d = s.width,s.depth
    local bed,wet = w*0.27,w*0.27+2.1
    s:space("bed",0,bed,0,d)
    s:space("hall",bed,wet,0,passage,"day")
    s:space("bath",bed,wet,passage,d)
    s:across((bed+wet)/2,passage,1)
    s:along(bed,passage/2,-1).hinge = 1
    s:space("kitchen",wet,wet+2.5,0,d,"day")
    s:space("living",wet+2.5,w,0,d,"day")
    local door = s:across(wet+1.2,0,1,"house",0.94)
    door.unit,door.street,door.hinge = s.unit,true,s.flip and -1 or 1
end

return Cottage
