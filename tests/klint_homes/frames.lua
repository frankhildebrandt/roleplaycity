-- Every door between two rooms hangs in a frame: lining, casing on both faces and no gap above the leaf.
-- The way through stays as wide as the door, and no leaf or handle turns into a casing.
local Leaf = require("games.linden.doors.leaf")
local Level = require("games.linden.klint.homes.level")
local Stock = require("games.linden.klint.homes.stock")
local probe,reach,body,grip,strip = 0.002,0.08,0.032,0.096,0.014

local function inner(d) return not d.outer and d.style~="lift" end

-- Places are given along the wall from the middle of the door, upwards from the floor and across the wall.
local function at(d,y,along,up,across)
    if d.upright then return d.x+across,y+up,d.z+along end
    return d.x+along,y+up,d.z+across
end

local function covers(p,x,y,z)
    return math.abs(x-p[1])<p[4]/2 and math.abs(y-p[2])<p[5]/2 and math.abs(z-p[3])<p[6]/2
end

local function drawn(parts,color,...)
    for _,p in ipairs(parts) do
        if (not color or p[7]==color) and covers(p,...) then return p[7] end
    end
end

-- The lining above the leaf names the paint. Beside a wall that stands across, part of the casing lies within it.
local function framed(parts,d,y,high,name)
    local half = d.width/2
    local color = drawn(parts,nil,at(d,y,0,high+0.02,0))
    for _,face in ipairs({d.near-0.016,d.far+0.016}) do
        assert(drawn(parts,color,at(d,y,0,high+0.06,face)),name.." has no casing above")
        for _,side in ipairs({-1,1}) do
            assert(drawn(parts,color,at(d,y,side*(half+0.06),1.5,face)),name.." has no casing")
            assert(drawn(parts,color,at(d,y,side*(half+0.02),1.5,0)),name.." has no lining")
            assert(not drawn(parts,color,at(d,y,side*(half+reach+probe),1.5,face)),name.." has a casing that is too wide")
        end
    end
    assert(drawn(parts,color,at(d,y,0,high-0.004,0.05)) or drawn(parts,color,at(d,y,0,high-0.004,-0.05)),
        name.." is open above the leaf")
end

local function passable(parts,d,y,high,name)
    local color = drawn(parts,nil,at(d,y,0,high+0.02,0))
    for across=d.near-0.01,d.far+0.01,0.01 do
        for _,along in ipairs({-d.width/2+strip+probe,0,d.width/2-strip-probe}) do
            assert(not drawn(parts,color,at(d,y,along,1,across)),name.." is narrower than its door")
        end
        assert(not drawn(parts,color,at(d,y,0,high-strip-probe,across)),name.." is lower than its door")
    end
end

-- The same hinge as in the game, in the frame of the house.
local function hinge(d)
    local side = d.upright and -d.corner or d.corner
    local door = {x=d.x,z=d.z,w=d.width,yaw=d.upright and math.pi/2 or 0,cos=d.upright and 0 or 1,
        sin=d.upright and 1 or 0,swing=d.swing,single=true,leaves={},y=0,h=2,d=0.07}
    Leaf.add(door,side)
    return door.leaves[1]
end

local function strikes(leaf,o)
    for step=0,18 do
        local pose = Leaf.pose(leaf,step/18,{})
        for _,side in ipairs({-1,1}) do
            for _,far in ipairs({0.036,reach}) do
                for _,face in ipairs({o.near-0.018,o.far+0.018}) do
                    local x,_,z = at(o,0,side*(o.width/2+far),0,face)
                    local u = (x-pose.x)*pose.cos-(z-pose.z)*pose.sin
                    local v = (x-pose.x)*pose.sin+(z-pose.z)*pose.cos
                    local near = math.abs(math.abs(u)-pose.w/2+0.09)<0.13
                    if math.abs(u)<pose.w/2 and math.abs(v)<(near and grip or body) then return true end
                end
            end
        end
    end
end

local function free(doors,index,name)
    local d = doors[index]
    local leaf = d.swing~=0 and hinge(d)
    for i,o in ipairs(doors) do
        if i~=index and inner(o) then
            if o.upright==d.upright and (o.upright and o.x==d.x or not o.upright and o.z==d.z) then
                local gap = math.abs(o.x-d.x)+math.abs(o.z-d.z)-(o.width+d.width)/2
                assert(gap>2*reach,name.." touches the next casing")
            end
            assert(not leaf or not strikes(leaf,o),name.." opens into the next casing")
        end
    end
end

local count = 0
for _,b in ipairs(Stock.all()) do
    for number=0,b.top do
        local parts,y,doors = Level.shape(b,number),b.heights[number],b.plans[number].doors
        for i,d in ipairs(doors) do
            if inner(d) then
                local name,high = ("%s storey %d door %d"):format(b.id,number,i),d.height or Level.Doors.height
                framed(parts,d,y,high,name)
                passable(parts,d,y,high,name)
                free(doors,i,name)
                count = count+1
            end
        end
    end
end
assert(count>4000)
print(("Klint housing · %d inner doors in their frames"):format(count))
