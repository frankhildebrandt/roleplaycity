-- The outer walls of the villas that stay closed. Near the street masonry stands in front of the glass and gives every
-- window a reveal. Far away one body carries the merged panes of each side.
local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.window_rooms")
local Cladding = require("games.linden.klint.breakers.cladding")
local Walls = {}
local middle,height,proud = 1.56,2.95,0.12

-- What stands in each bay: glass from floor to ceiling, a window, a wall or a timber field.
local function bays(b,n,seed,front)
    local p,list = b.palette,{}
    local first = seed%3
    for i=1,n do
        local kind = p.window and "window" or (seed+17*i)%23==8 and "timber" or "glass"
        if p.mixed and (front and i==(seed%2==0 and 1 or n) or not front and (i+first)%n<n*0.45) then kind = "wall"
        elseif p.window and not front and n>3 and (i*2+first)%5==0 then kind = "wall" end
        list[i] = kind
    end
    return list
end

-- The garden front as its openings between two corner piers, as {middle, width}.
local function openings(b,w)
    local count,corner,pier = math.min(b.palette.garden or 1,w<8 and 2 or 3),0.42,0.5
    local wide,list = (w-2*corner-(count-1)*pier)/count,{}
    for i=1,count do list[i] = {(i-(count+1)/2)*(wide+pier),wide} end
    return list,corner,pier
end

-- Wide sliding doors in deep reveals, upstairs as on the terrace. The masonry begins at the line of the glass.
local function garden(k,b,w,z,seed)
    local p,low,high = b.palette,0.085,2.68
    local list,corner,pier = openings(b,w)
    local middle,rooms,number = (low+high)/2,{},0
    local function masonry(x,wide,from,to) k:box(x,(from+to)/2,z+proud/2,wide,to-from,proud,p.stone) end
    masonry(0,w,high,3.035)
    for s=-1,1,2 do masonry(s*(w-corner)/2,corner,0.06,high) end
    for i,o in ipairs(list) do
        local x,wide = o[1],o[2]
        if i>1 then masonry(x-(wide+pier)/2,pier,0.06,high) end
        local count = math.max(2,math.floor(wide/2.5+0.5))
        for j=1,count do
            number = number+1
            k:panel(x+(j-(count+1)/2)*wide/count,middle,z,wide/count,high-low,Rooms.tint(Rooms.plan(b),seed+number,rooms))
        end
        for j=0,count do k:box(x+(j/count-0.5)*wide,middle,z+0.02,(j==0 or j==count) and 0.11 or 0.06,high-low,0.1,p.metal) end
        k:box(x,high-0.03,z+0.02,wide,0.07,0.11,p.metal)
    end
end

-- Visit neighbouring bays of one kind together.
local function runs(list,emit)
    local from = 1
    for i=1,#list do
        if list[i+1]~=list[i] then
            emit(list[from],from,i)
            from = i+1
        end
    end
end

-- The side walls close the corners.
local function near(k,b,list,z,step,seed,corner)
    local p,n,rooms = b.palette,#list,{}
    local function edge(i) return (i-n/2)*step end
    local function solid(i) return edge(i)+(i==0 and -corner or i==n and corner or 0) end
    local function masonry(x,y,w,h) k:box(x,y,z+proud/2,w,h,proud,p.stone) end
    runs(list,function(kind,from,to)
        local left,right = solid(from-1),solid(to)
        local x,w = (left+right)/2,right-left
        if kind=="wall" or kind=="timber" then
            rooms = {}
            if kind=="wall" then
                masonry(x,middle,w,height)
                if p.bond then Cladding.bond(k,x,middle,z+proud+0.004,w,height,p.bond) end
                if p.slats then Cladding.slats(k,x,middle,z+proud+0.004,w,height,p.slats) end
            else
                k:panel(x,middle,z,w,height,p.wood)
                Cladding.battens(k,x,middle,z,w,height,p.wood)
            end
            return
        end
        local window = kind=="window" and p.window
        local low,high = window and window.sill+0.085 or middle-height/2,window and window.head+0.085 or middle+height/2
        local wide = window and step*window.share or step
        for i=from,to do
            local at = edge(i)-step/2
            k:panel(at,(low+high)/2,z,wide,high-low,Rooms.tint(Rooms.plan(b),seed+i,rooms))
            if window and p.shutter then
                for s=-1,1,2 do k:panel(at+s*(wide/2+step*0.1),(low+high)/2,z+proud+0.02,step*0.17,high-low+0.06,p.shutter) end
            end
            if not window then k:box(at-step/2,middle,z,0.082,height+0.01,0.125,p.metal) end
        end
        if not window then return end
        if low>0.3 then masonry(x,(middle-height/2+low)/2,w,low-middle+height/2) end
        masonry(x,(high+middle+height/2)/2,w,middle+height/2-high)
        for i=from-1,to do
            local half = (step-wide)/2
            local a,c = i>=from and edge(i)-half or solid(i),i<to and edge(i)+half or solid(i)
            masonry((a+c)/2,(low+high)/2,c-a,high-low)
        end
    end)
end

local function plain(k,x,w,low,high,at,color)
    k:tri(x-w/2,low,at, x+w/2,low,at, x+w/2,high,at, color)
    k:tri(x-w/2,low,at, x+w/2,high,at, x-w/2,high,at, color)
end

-- Collect the glass of one side and give it at most this many plain panes of the same total width.
local function far(k,b,list,z,step,most)
    local p,n,spans = b.palette,#list,{}
    runs(list,function(kind,from,to)
        if kind=="window" or kind=="glass" then
            local share = kind=="window" and p.window.share or 1
            spans[#spans+1] = {at=((from+to-1)/2-n/2)*step,w=(to-from+1)*step*share}
        end
    end)
    if #spans==1 and most>1 and p.window then
        local s = spans[1]
        spans = {{at=s.at-s.w/p.window.share/4,w=s.w/2},{at=s.at+s.w/p.window.share/4,w=s.w/2}}
    end
    local low,high = p.window and p.window.sill+0.085 or 0.09,p.window and p.window.head+0.085 or 3.02
    for i=1,math.min(most,#spans) do
        local s = spans[i]
        plain(k,s.at,s.w,low,high,z+0.03,p.glass)
    end
end

-- One storey around the origin of the frame. Its side walls may already stand behind the solid frame of the house.
function Walls.draw(k,b,w,d,seed,flanked)
    local p = b.palette
    local glazed = not (p.window or p.mixed)
    local close = k.detail<2
    if close then k:box(0,0.04,0,w,0.09,d,p.metal)
    elseif glazed then
        k:box(0,0.065,0,w,0.14,d,p.metal)
        return k:box(0,1.5925,0,w,2.915,d,p.glass)
    else k:box(0,1.525,0,w+(flanked and 0 or 2*proud),3.05,d+2*proud,p.stone) end
    for i=0,3,flanked and 2 or 1 do
        local own,side = k:at(0,0,0,90*i),i%2==1
        own.b,own.panel = b,Kit.panel
        local span,z = side and d or w,(side and w or d)/2
        local n = math.max(2,math.floor(span/2.1+0.5))
        local list = bays(b,n,seed+i*3,i==0)
        if i==2 and p.garden then
            if close then garden(own,b,span,z,seed+i*3)
            else
                for _,o in ipairs(openings(b,span)) do plain(own,o[1],o[2],0.1,2.68,z+proud+0.03,p.glass) end
            end
        elseif close then near(own,b,list,z,span/n,seed+i*3,side and proud or 0)
        else far(own,b,list,z+proud,span/n,(side or #openings(b,w)==3) and 1 or 2) end
    end
end

return Walls
