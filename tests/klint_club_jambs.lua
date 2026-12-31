local Camera = require("engine.client.camera")
local Collision = require("engine.world.collision")
local Game = require("games.linden")
local Doors = require("games.linden.scenery.doors")
local Motion = require("games.linden.doors.motion")
local M = require("games.linden.scenery.materials")

-- Capture the actual panels, glass, rails and handles at rest, halfway and parked.
local function panels(cell,door)
    local api,meshes,frames = Geometry,Doors.new(),{}
    local world,renderer,mesh = {open={[door.id]=true}},{},{}
    function mesh:box(x,y,z,w,h,d,color)
        self[#self+1] = {x=x,y=y-h/2,z=z,w=w,h=h,d=d,color=color}
    end
    function mesh:tube(x,y,z,u,v,w,r,tip,_,color)
        assert(x==u and (y==v or z==w) and r==tip)
        self:box(x,(y+v)/2,(z+w)/2,2*r,y==v and 2*r or math.abs(y-v),z==w and 2*r or math.abs(z-w),color)
    end
    function mesh:upload() end
    function renderer:draw(parts,x,y,z,yaw)
        assert(yaw==0)
        local frame = frames[#frames]
        for _,b in ipairs(parts) do
            frame[#frame+1] = {x=x-cell.x+b.x,y=y+b.y,z=z-cell.z+b.z,w=b.w,h=b.h,d=b.d,color=b.color}
        end
    end
    Geometry = {new=function() return setmetatable({},{__index=mesh}) end}
    for i=1,3 do
        frames[i] = {}
        Motion.advance(world,door,i==1 and 0 or Motion.opening/2,{})
        Doors.draw(renderer,meshes,door,world)
    end
    Geometry = api
    return unpack(frames)
end

local function hit(boxes,a,b)
    local at,color = 1
    for _,box in ipairs(boxes) do
        local t = Collision.trace(box,a,b,0)
        if t<at then at,color=t,box.color end
    end
    return color,at
end

-- Approach the inner lip in centimetre steps. A parked leaf must never become the first stop.
local function contact(world,cell,door,fixed)
    local p = cell.clubHouse.club
    local o,guest = p.origin,Game.spawn(1,"Sam")
    local function face(u,y,v,dz)
        local x,z = o.x+u,o.z+v
        local a = {x=x-cell.x,y=y,z=z-cell.z}
        local b = {x=a.x,y=y,z=a.z+dz}
        local metal,at = hit(fixed,a,b)
        local trace = world:trace({x=x,y=y,z=z},{x=x,y=y,z=z+dz})
        assert(metal and math.abs(trace-at)<0.00001,p.name.." pocket face "..u)
    end
    Game.updateDoors(world,{},3,Game.radius)
    for step=0,2 do
        guest.x,guest.z,guest.move = o.x,o.z+0.65,{x=0,z=-1}
        if step>0 then Game.updateDoors(world,{guest},Motion.opening/2,Game.radius) end
        assert(Motion.state(world,door).phase==step/2,p.name)
        guest.move = nil
        for s=-1,1,2 do
            guest.x,guest.z = o.x+s*1.179,o.z-1.6
            for i=1,100 do world:move(guest,0,0.01,Game.radius) end
            assert(math.abs(guest.z-o.z+0.88)<0.00001,p.name.." pocket stop "..s)
            -- The view behind a guest in the smallest lobby stops at the lip as well.
            local eye = {x=guest.x,y=1.42,z=o.z-2.3}
            local free = world:trace(eye,{x=eye.x,y=eye.y,z=eye.z+3},0.19)
            assert(math.abs(eye.z+3*free-o.z+0.556+0.19)<0.00001,p.name.." camera through lip")
            for _,height in ipairs({0.12,1.05,1.79,2.65}) do
                for _,x in ipairs({1.179,1.277,1.301,1.75,2.219}) do face(s*x,height,-0.6,1) end
                face(s*1.094,height,0.1,-1)
            end
        end
    end
    Game.updateDoors(world,{},3,Game.radius)
end

return function(world,cell,door)
    local p = cell.clubHouse.club
    local x,z = p.origin.x-cell.x,p.origin.z-cell.z
    local shut,half,open = panels(cell,door)
    local fixed,near = {},{}
    -- A slider only translates. Span the two end positions of each part to test the entire sweep.
    local function clear(x0,y0,z0,x1,y1,z1,color)
        if y0>=door.y+door.h or y1<=door.y or x0>x+2.3 or x1<x-2.3 or z0>z or z1<z-0.6 then return end
        if color then
            local lane = 0.77+Game.radius
            assert(y0>=2.67 or x0>x+lane or x1<x-lane,p.name.." reduced passage")
            fixed[#fixed+1] = {x=(x0+x1)/2,y=y0,z=(z0+z1)/2,w=x1-x0,h=y1-y0,d=z1-z0,color=color}
        end
        for i,b in ipairs(shut) do
            assert(y0>b.y+b.h or y1<b.y or z0>b.z+b.d/2 or z1<b.z-b.d/2
                or x0>math.max(b.x,open[i].x)+b.w/2 or x1<math.min(b.x,open[i].x)-b.w/2,p.name.." door track")
        end
    end
    -- Sweep the reported 50.6 degree sightline and two steeper angles past the handle recess.
    local slopes = {2.09/1.715,math.tan(math.rad(62)),math.tan(math.rad(75))}
    local function sight(detail)
        if detail==0 then contact(world,cell,door,fixed) end
        for s=-1,1,2 do
            local camera = Camera.new()
            camera.first,camera.pitch = true,0
            local a,b = {},{z=z-0.76525}
            for n,slope in ipairs(slopes) do
                camera.yaw = s*math.atan(slope)
                -- Move along the steepest ray to stand clear of the column outside Aftercut.
                local distance = slope>3 and 1.15 or 1.55
                a.z = z+distance
                for i=0,15 do
                    local u = 1.09-(distance+0.165+0.008*i)*slope
                    camera:place(world,{x=p.origin.x+s*u,z=p.origin.z+distance})
                    assert(not world:blocked(camera.eye.x,camera.eye.z,Game.radius),p.name.." camera")
                    a.x,a.y = camera.eye.x-cell.x,camera.eye.y
                    b.x,b.y = a.x+s*(a.z-b.z)*slope,a.y
                    local color,at = hit(fixed,a,b)
                    assert(not hit(shut,a,b) and color and color-color%0x1000000==M.iron,
                        p.name.." open jamb "..s.." at LOD "..detail)
                    -- A fade must sample the same metal at the same depth.
                    local key = s*(n*16+i)
                    if detail==0 then near[key]={color,at}
                    else assert(near[key][1]==color and near[key][2]==at,p.name.." moving jamb") end
                end
            end
            -- On the axis of each pane the half-open leaf must expose only the inner lane.
            for _,u in ipairs({0.36,0.84}) do
                a.x,b.x = x+s*u,x+s*u
                assert(not hit(fixed,a,b) and not hit(open,a,b))
                local pane = assert(hit(shut,a,b))
                assert(pane-pane%0x1000000==M.pane and hit(half,a,b)==(u>0.5 and pane or nil))
            end
        end
        fixed = {}
    end
    return clear,sight
end
