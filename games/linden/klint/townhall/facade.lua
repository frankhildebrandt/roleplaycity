-- Brick walls with sash windows. Every wall has a frame of its own: local +Z points outwards from the face of the brick.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Site = require("games.linden.klint.townhall.site")
local Arch = require("games.linden.klint.townhall.arch")
local Facade = {}
local pitch,top = 4.5,9
local sash,frost = 0xece5d4,0xdbe4df
local pane,far = M.pane+0xd0e1e2,{M.glass+0x3d4f56,M.glass+0x465a5f,M.lit+0x40525b}
local wings,sides = {-13.87,-9.6,-5.33,5.33,9.6,13.87},{-7.36,-3.68,0,3.68,7.36}
local ground,upper = {w=1.9,sill=1,head=3.35},{w=1.9,sill=0.95,head=3,arch=true}
local door,balcony = {w=2.8,sill=0,head=2.48,door=true},{w=3.4,sill=0.62,head=3.5}

-- Rooms for private talks and washrooms keep the lower sashes frosted. U and v count from the middle of the house.
local function private(floor,yaw,at)
    local u = yaw==180 and -at or yaw==0 and at
    if u then return u<-13 and floor==0 or yaw==180 and math.abs(u+5.33)<0.1 end
    return yaw==-90 and floor==0
end

local function bays(floor,yaw)
    local list = {}
    local across = yaw==0 or yaw==180
    for _,at in ipairs(across and wings or sides) do
        local form = floor==0 and ground or upper
        list[#list+1] = {at=at,form=form,private=private(floor,yaw,at)}
    end
    if across then
        local form = yaw==180 and (floor==0 and door or balcony) or floor==0 and ground or upper
        table.insert(list,4,{at=0,form=form})
    end
    return list
end

local walls = {}
for _,yaw in ipairs({0,180,90,-90}) do
    local across = yaw==0 or yaw==180
    local length = across and Site.w or Site.d-0.54
    walls[#walls+1] = {yaw=yaw,length=length,reach=across and Site.d/2 or Site.w/2,
        room=across and length/2-0.27 or length/2,
        floors={bays(0,yaw),bays(1,yaw)}}
end

-- A sheet on the room side. It ends at the inner corners, where the next wall begins.
local function lining(k,room,left,right,low,high,z,color)
    left,right = math.max(left,-room),math.min(right,room)
    k:box((left+right)/2,(low+high)/2,z,right-left,high-low,0.02,color)
end

-- Brick outside and plaster inside.
local function masonry(k,s,room,left,right,low,high,inside)
    k:box((left+right)/2,(low+high)/2,-0.135,right-left,high-low,0.27,s.face)
    lining(k,room,left,right,low,high,-0.28,inside or s.finish.wall)
end

local function window(k,s,b)
    local x,f = b.at,b.form
    local w,h,y = f.w,f.head-f.sill,(f.sill+f.head)/2
    k:box(x,y,-0.11,w,h,0.02,pane)
    for side=-1,1,2 do k:box(x+side*(w/2-0.04),y,-0.11,0.08,h,0.13,sash) end
    for i=1,w>3 and 2 or 1 do k:box(x+(w>3 and (i-1.5)*w/3 or 0),y,-0.11,0.09,h,0.11,sash) end
    k:box(x,y+0.1,-0.11,w-0.16,0.06,0.12,sash)
    k:box(x,f.sill-0.07,0.05,w+0.36,0.15,0.38,s.stone)
    if b.private then k:box(x,f.sill+h*0.27,-0.16,w-0.16,h*0.52,0.012,frost) end
    if f.arch then Arch.hood(k:at(x,f.head,0),w/2,s)
    else
        k:box(x,f.head+0.155,-0.05,w+0.44,0.33,0.18,s.stone)
        if k.detail==0 then k:box(x,f.head+0.2,0.06,0.26,0.46,0.07,s.stone) end
    end
    if k.detail>0 then return end
    for _,v in ipairs({f.sill+0.04,f.head-0.04}) do k:box(x,v,-0.11,w-0.16,0.08,0.13,sash) end
    k:box(x,f.sill+0.02,-0.37,w+0.16,0.04,0.2,sash)
    for side=-1,1,2 do k:box(x+side*(w/2+0.02),y,-0.24,0.1,h+0.14,0.16,sash) end
    k:box(x,f.head+0.02,-0.235,w,0.1,0.15,sash)
end

-- Boards line the rooms up to the window sills.
local function storey(k,s,run,list)
    local first = list[1].form
    local half,room = run.length/2,run.room
    local left = -half
    for i=1,#list+1 do
        local b = list[i]
        local right = b and b.at-b.form.w/2 or half
        masonry(k,s,room,left,right,0,pitch)
        lining(k,room,left,right,0,first.sill,-0.3,s.finish.panel)
        if b then
            local f = b.form
            left = b.at+f.w/2
            if f.sill>0 then masonry(k,s,room,right,left,0,f.sill,s.finish.panel) end
            masonry(k,s,room,right,left,f.head,pitch)
            if not f.door then window(k,s,b) end
        end
    end
end

-- A flat window for the distance: its stone surround, the glass and the bars of the sash as long as they are visible.
local function painted(k,s,b,low,color)
    local x,f = b.at,b.form
    local y,h = low+(f.sill+f.head)/2,f.head-f.sill
    Paint.face(k,x,y+0.08,0.03,f.w+0.4,h+0.44,s.stone)
    if f.arch then Arch.fill(k:at(x,low+f.head,0),f.w/2+0.2,0.03,s.stone,6) end
    Paint.face(k,x,y,0.07,f.w,h,color)
    if k.detail>2 then return end
    Paint.face(k,x,y,0.16,0.14,h,sash)
    Paint.face(k,x,y+0.1,0.16,f.w,0.12,sash)
end

-- From afar the same windows are painted on a closed body.
local function distant(k,s)
    k:box(0,(top-Site.drop)/2,0,Site.w,top+Site.drop,Site.d,s.face)
    for _,run in ipairs(walls) do
        local face = Facade.frame(k,run)
        for n,list in ipairs(run.floors) do
            for i,b in ipairs(list) do painted(face,s,b,(n-1)*pitch,far[(i*3+n*5+run.yaw/90)%3+1]) end
        end
    end
end

-- The panes of all windows in the city, for the lights of the house from afar. They lie between the glass and the bars.
function Facade.glass()
    local list = {}
    for _,run in ipairs(walls) do
        local a = math.rad(run.yaw)
        local c,s,out = math.cos(a),math.sin(a),run.reach+0.05
        for n,bays in ipairs(run.floors) do
            for _,b in ipairs(bays) do
                local f = b.form
                list[#list+1] = {x=Site.x+b.at*c+out*s,y=Site.y+(n-1)*pitch+(f.sill+f.head)/2,z=Site.z+out*c-b.at*s,
                    yaw=a,w=f.w,h=f.head-f.sill}
            end
        end
    end
    return list
end

function Facade.frame(k,run)
    local a = math.rad(run.yaw)
    return k:at(run.reach*math.sin(a),0,run.reach*math.cos(a),run.yaw)
end

-- Two thin slabs wrap a corner without reaching into the rooms behind it.
local function quoin(k,sx,sz,y,h,w,d,color)
    k:box(-sx*(w/2-0.05),y,-sz*0.08,w,h,0.26,color)
    k:box(-sx*0.08,y,-sz*(d/2-0.05),0.26,h,d,color)
end

-- Quoins climb all corners. The plinth, the belt and the cornice run around the whole house.
local function dressings(k,s)
    local w,d = Site.w,Site.d
    k:box(0,(0.3-Site.drop)/2-0.1,d/2,w+0.2,0.5+Site.drop,0.2,s.stone)
    for side=-1,1,2 do
        k:box(side*(w+Site.terrace.half*2)/4,(0.3-Site.drop)/2-0.1,-d/2,w/2-Site.terrace.half+0.1,0.5+Site.drop,0.2,s.stone)
        k:box(side*w/2,(0.3-Site.drop)/2-0.1,0,0.2,0.5+Site.drop,d,s.stone)
        k:box(side*w/2,top+0.05,0,0.7,0.5,d+0.7,s.stone)
        k:box(0,top+0.05,side*d/2,w,0.5,0.7,s.stone)
        k:box(side*w/2,pitch,0,0.22,0.3,d,s.stone)
        k:box(0,pitch,side*d/2,w+0.22,0.3,0.22,s.stone)
    end
    for _,sx in ipairs({-1,1}) do
        for _,sz in ipairs({-1,1}) do
            local corner = k:at(sx*w/2,0,sz*d/2)
            if k.detail>0 then quoin(corner,sx,sz,4.6,8.5,0.75,0.75,s.stone)
            else
                for i=0,11 do quoin(corner,sx,sz,0.68+i*0.71,0.66,0.95-i%2*0.35,0.6+i%2*0.35,s.stone) end
            end
        end
    end
    if k.detail>0 then return end
    for _,run in ipairs(walls) do
        local face = Facade.frame(k,run)
        local n = math.floor(run.length/0.8)
        for i=1,n do face:box((i-(n+1)/2)*0.8,top-0.3,0.12,0.26,0.24,0.24,s.stone) end
    end
end

function Facade.draw(k,s)
    if k.detail>1 then distant(k,s)
    else
        for _,run in ipairs(walls) do
            local face = Facade.frame(k,run)
            for n,list in ipairs(run.floors) do storey(face:at(0,(n-1)*pitch,0),s,run,list) end
        end
    end
    dressings(k,s)
end

-- Closed colliders behind the windows. Only the entrance stays open for its own leaves.
function Facade.build(b)
    for _,run in ipairs(walls) do
        local a = math.rad(run.yaw)
        local u,v = (run.reach-0.14)*math.sin(a),(run.reach-0.14)*math.cos(a)
        local across = run.yaw==0 or run.yaw==180
        if run.yaw==180 and b.floor==0 then
            local w = (run.length-door.w)/2
            for s=-1,1,2 do b:solid(s*(door.w+w)/2,pitch/2,v,w,pitch,0.28) end
            b:solid(0,(door.head+pitch)/2,v,door.w,pitch-door.head,0.28)
        else
            b:solid(u,pitch/2,v,across and run.length or 0.28,pitch,across and 0.28 or run.length)
        end
    end
    if b.floor==0 then b:door(0,-Site.d/2,door.w,180,"entry") end
end

return Facade
