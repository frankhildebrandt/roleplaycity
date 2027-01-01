local Leaf = require("games.linden.doors.leaf")
local Leaves = require("games.linden.klint.homes.leaves")
local Doors = {height=2.12,first=20000000}
local automatic = {lift=true,lobby=true}
local paired = {lift=true,lobby=true}

local function reachable(d,p)
    local x,z = p.x-d.x,p.z-d.z
    return (p.state.floor or 0)==d.floor and math.abs(x*d.cos-z*d.sin)<d.w/2+0.45
        and math.abs(x*d.sin+z*d.cos)<1.9
end

-- The number names house, storey and door. The upper half of each storey is reserved for its locks.
function Doors.id(building,level,index)
    assert(index<500)
    return Doors.first+building.number*10000+level*1000+index
end

-- The number plate hangs on the wall beside the latch, on the side of the visitor. Gives its middle and that side.
function Doors.plate(spec)
    if spec.style~="flat" or spec.upright then return end
    local out = spec.swing>0 and -1 or 1
    return spec.x-spec.corner*(spec.width/2+0.23),spec.z+(out<0 and spec.near or spec.far)+out*0.016,out
end

-- Flats and front doors close by themselves. A lock is replicated as a further bit beside the door.
function Doors.new(level,spec,index)
    local b = level.building
    local shift = ((spec.near or 0)+(spec.far or 0))/2
    local u = spec.x+(spec.upright and shift or 0)
    local v = spec.z+(spec.upright and 0 or shift)
    local x,z = b:point(u,v)
    local yaw = b.yaw+(spec.upright and math.pi/2 or 0)
    local sliding = spec.style=="terrace" or paired[spec.style] or spec.swing==0
    local id = Doors.id(b,level.number,index)
    local d = {id=id,floor=level.number,x=x,y=b.y+level.y+0.012,z=z,w=spec.width,h=(spec.height or Doors.height)-0.02,
        d=0.07,yaw=yaw,cos=math.cos(yaw),sin=math.sin(yaw),style=spec.style,single=not paired[spec.style],
        swing=sliding and 0 or spec.swing,depth=sliding and 0 or spec.width,leaves={},framed=true,
        reachable=reachable,automatic=automatic[spec.style],building=b,unit=spec.unit,street=spec.street,outer=spec.outer,
        closer=spec.style=="flat" or spec.style=="street" or spec.style=="house" or spec.style=="service"}
    if d.closer then d.lockId = id+500 end
    d.tint = Leaves.tint(b,spec)
    local side = spec.corner or 1
    if spec.upright~=sliding then side=-side end
    for _,hand in ipairs(d.single and {side} or {-1,1}) do
        local box = Leaf.add(d,hand)
        Leaf.pose(d.leaves[#d.leaves],0,box)
    end
    return d
end

return Doors
