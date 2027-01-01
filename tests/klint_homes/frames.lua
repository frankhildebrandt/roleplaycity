-- Every door but those of lifts hangs in a frame: lining, casing on each face that shows in a room and no gap above
-- the leaf. Walls across leave the casing in sight. Towards the street nothing changes.
-- Storey-high glass and doors between panes have slim profiles on both faces instead.
-- The way through stays as wide as the door, and no leaf or handle turns into a casing.
local Leaf = require("games.linden.doors.leaf")
local Level = require("games.linden.klint.homes.level")
local Stock = require("games.linden.klint.homes.stock")
local probe,reach,body,grip,strip = 0.002,0.08,0.032,0.096,0.014

local function framed(level,d)
    return (d.wide or 0)-d.width<=0.1 and level.y+(d.height or Level.Doors.height)+reach<level.y+level.clear
end

-- The faces that somebody in a room can see, and the way from the wall towards each of them.
local function faces(d)
    local list = {}
    for _,face in ipairs({d.near,d.far}) do
        if face~=0 then list[#list+1] = {at=face,out=face<0 and -1 or 1} end
    end
    return list
end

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

-- Another part in the same place hides this one.
local function buried(parts,color,...)
    for _,p in ipairs(parts) do
        if p[7]~=color and covers(p,...) then return true end
    end
end

-- The lining above the leaf names the paint.
local function finished(parts,d,y,high,name)
    local half = (d.wide or d.width)/2
    local inside = faces(d)[1]
    local lining,middle = inside.at-inside.out*0.02,(d.near+d.far)/2
    local color = drawn(parts,nil,at(d,y,0,high+0.02,lining))
    for _,side in ipairs(faces(d)) do
        local face = side.at+side.out*0.016
        assert(drawn(parts,color,at(d,y,0,high+0.06,face)),name.." has no casing above")
        for _,side in ipairs({-1,1}) do
            assert(drawn(parts,color,at(d,y,side*(half+0.06),1.5,face)),name.." has no casing")
            assert(not buried(parts,color,at(d,y,side*(half+0.05),1.5,face)),name.." has its casing within a wall")
            assert(drawn(parts,color,at(d,y,side*(half+0.02),1.5,lining)),name.." has no lining")
            assert(not drawn(parts,color,at(d,y,side*(half+reach+probe),1.5,face)),name.." has a casing that is too wide")
        end
    end
    assert(drawn(parts,color,at(d,y,0,high-0.004,middle+0.05))
        or drawn(parts,color,at(d,y,0,high-0.004,middle-0.05)),name.." is open above the leaf")
    local street = middle*2-inside.at
    assert(not d.outer or not drawn(parts,color,at(d,y,half+0.02,1.5,street+inside.out*0.02))
        and not drawn(parts,color,at(d,y,half+0.06,1.5,street-inside.out*0.016)),name.." shows its frame to the street")
end

local function passable(parts,d,y,high,name)
    local inside = faces(d)[1]
    local color = drawn(parts,nil,at(d,y,0,high+0.02,inside.at-inside.out*0.02))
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
    local middle = (d.near+d.far)/2
    local door = {x=d.x+(d.upright and middle or 0),z=d.z+(d.upright and 0 or middle),w=d.width,yaw=d.upright and math.pi/2 or 0,cos=d.upright and 0 or 1,
        sin=d.upright and 1 or 0,swing=d.swing,single=true,leaves={},y=0,h=2,d=0.07}
    Leaf.add(door,side)
    return door.leaves[1]
end

local function strikes(leaf,o)
    for step=0,18 do
        local pose = Leaf.pose(leaf,step/18,{})
        for _,side in ipairs({-1,1}) do
            for _,far in ipairs({0.036,reach}) do
                for _,face in ipairs(faces(o)) do
                    local x,_,z = at(o,0,side*((o.wide or o.width)/2+far),0,face.at+face.out*0.018)
                    local u = (x-pose.x)*pose.cos-(z-pose.z)*pose.sin
                    local v = (x-pose.x)*pose.sin+(z-pose.z)*pose.cos
                    local near = math.abs(math.abs(u)-pose.w/2+0.09)<0.13
                    if math.abs(u)<pose.w/2 and math.abs(v)<(near and grip or body) then return true end
                end
            end
        end
    end
end

local function free(level,doors,index,name)
    local d = doors[index]
    local leaf = d.swing~=0 and hinge(d)
    for i,o in ipairs(doors) do
        if i~=index and o.style~="lift" and framed(level,o) then
            if o.upright==d.upright and (o.upright and o.x==d.x or not o.upright and o.z==d.z) then
                local gap = math.abs(o.x-d.x)+math.abs(o.z-d.z)-((o.wide or o.width)+(d.wide or d.width))/2
                assert(gap>2*reach,name.." touches the next casing")
            end
            assert(not leaf or not strikes(leaf,o),name.." opens into the next casing")
        end
    end
end

-- The rail above the leaf names the paint. Only a wall across may hide a jamb, a post always shows beside the leaf.
local function glazed(level,parts,d,high,name)
    local y,half,wide = level.y,d.width/2,(d.wide or d.width)/2
    local rail,low = math.min(high-strip,level.clear-0.05)+0.007,high/2
    local color = drawn(parts,nil,at(d,y,0,rail,d.near-0.006))
    for _,face in ipairs({d.near-0.006,d.far+0.006}) do
        assert(color and drawn(parts,color,at(d,y,0,rail,face)),name.." has no rail above its glass")
        for _,side in ipairs({-1,1}) do
            local function shows(along) return drawn(parts,color,at(d,y,side*along,low,face)) end
            assert(shows(wide+0.02) or buried(parts,color,at(d,y,side*(wide+0.02),low,face)),name.." has no jamb beside its glass")
            assert(wide-half<0.005 or shows(half+0.02),name.." has no post beside its leaf")
            assert(not shows(half-0.005),name.." is narrower than its glass")
        end
    end
end

local inner,outer,glass = 0,0,0
for _,b in ipairs(Stock.all()) do
    for number=0,b.top do
        local parts,doors = Level.shape(b,number),b.plans[number].doors
        local level = {y=b.heights[number],clear=b:ceiling(number)}
        for i,d in ipairs(doors) do
            local name,high = ("%s storey %d door %d"):format(b.id,number,i),d.height or Level.Doors.height
            if d.style~="lift" and not framed(level,d) then
                glazed(level,parts,d,high,name)
                glass = glass+1
            elseif d.style~="lift" then
                finished(parts,d,level.y,high,name)
                passable(parts,d,level.y,high,name)
                free(level,doors,i,name)
                inner,outer = inner+(d.outer and 0 or 1),outer+(d.outer and 1 or 0)
            end
        end
    end
end
assert(inner>4000 and outer>400 and glass>150)
print(("Klint housing · %d inner, %d outer and %d glass doors in their frames"):format(inner,outer,glass))
