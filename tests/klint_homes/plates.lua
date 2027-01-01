-- Every number beside a door can be read: it hangs on a wall, and no wall, frame or window gets in its way.
local City = require("games.linden.klint.city")
local Facade = require("games.linden.klint.homes.facade")
local Level = require("games.linden.klint.homes.level")
local Plates = require("games.linden.klint.homes.plates")
local Stock = require("games.linden.klint.homes.stock")
local Surface = require("tests.drawn_surface")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(require("games.linden").layout)
local thick,stray = 0.009,0.02

-- Look across the wall at nine spots of the plate. Gives the nearest part in front of it and the one behind it.
local function around(parts,own,x,y,z,out)
    local front,back = false,true
    for i=-1,1 do
        for j=-1,1 do
            local u,v,wall = x+i*(Plates.width/2-0.002),y+j*(Plates.height/2-0.002),false
            for _,p in ipairs(parts) do
                if p~=own and math.abs(u-p[1])<p[4]/2 and math.abs(v-p[2])<p[5]/2 then
                    local face = (p[3]-z)*out+p[6]/2
                    if face>thick and face-p[6]<0.4 then front = true end
                    if face<=thick and face>-stray-thick then wall = true end
                end
            end
            back = back and wall
        end
    end
    return front,back
end

local flats = 0
for _,b in ipairs(Stock.all()) do
    for number=0,b.top do
        local parts,plan = Level.shape(b,number),b.plans[number]
        for _,d in ipairs(plan.doors) do
            local x,z,out = Plates.place(plan,d)
            if x then
                local y,own = b.heights[number]+Plates.above
                for _,p in ipairs(parts) do
                    if p[1]==x and p[3]==z and p[4]==Plates.width and p[5]==Plates.height then own = p end
                end
                local name = b.address.." "..d.unit.label
                assert(own,name.." has no number plate")
                local front,back = around(parts,own,x,y,z,out)
                assert(not front,name.." hides its number plate")
                assert(back,name.." has a number plate that overhangs its wall")
                flats = flats+1
            end
        end
    end
end
assert(flats>800)

-- Distance along a level ray to a triangle, negative behind its start.
local function distance(t,x,y,z,dx,dz)
    local ax,ay,az,bx,by,bz = t[4]-t[1],t[5]-t[2],t[6]-t[3],t[7]-t[1],t[8]-t[2],t[9]-t[3]
    local px,py,pz = -dz*by,dz*bx-dx*bz,dx*by
    local det = ax*px+ay*py+az*pz
    if math.abs(det)<1e-12 then return end
    local ox,oy,oz = x-t[1],y-t[2],z-t[3]
    local u = (ox*px+oy*py+oz*pz)/det
    local qx,qy,qz = oy*az-oz*ay,oz*ax-ox*az,ox*ay-oy*ax
    local v = (dx*qx+dz*qz)/det
    if u>=0 and v>=0 and u+v<=1 then return (bx*qx+by*qy+bz*qz)/det end
end

local function numbers(cell)
    local list = {}
    local font = {width=function() return 1 end,sign=function(_,text,x,y,z,size,yaw)
        if text:match("^%d+%l?$") then
            list[#list+1] = {text=text,x=x,y=y,z=z,size=size,dx=math.sin(yaw),dz=math.cos(yaw),
                drawn=Surface.new(x,z,0.5,cell)}
        end
    end}
    Facade.label(setmetatable({},{__index=function() return font end}),cell)
    return list
end

-- One mesh that hands the solid primitives on to the spots around all numbers.
local function spread(list)
    return setmetatable({},{__index=function(_,name)
        local draw = Surface[name]
        return function(_,...)
            if draw then for _,n in ipairs(list) do draw(n.drawn,...) end end
            return 0
        end
    end})
end

local function legible(n)
    for side=-1,1 do
        local along = side*#n.text*n.size*0.25
        local x,z,back = n.x+n.dz*along,n.z-n.dx*along,-math.huge
        for _,t in ipairs(n.drawn.all) do
            local r = distance(t,x,n.y,z,n.dx,n.dz)
            assert(not r or r<=0 or r>0.5,n.text.." is covered")
            if r then back = math.max(back,r<=0 and r or back) end
        end
        assert(back>-stray,("%s floats in front of its wall at %.1f,%.1f"):format(n.text,n.x,n.z))
    end
end

local streets = 0
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    local list = numbers(cell)
    if #list==0 then return end
    City.draw(spread(list),cell,0)
    for _,n in ipairs(list) do legible(n) end
    streets = streets+#list
end)
assert(streets>90)
