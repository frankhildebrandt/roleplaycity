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
    local function masonry(x,y,w,h) k:box(x,y,z+proud/2-0.03,w,h,proud+0.06,p.stone) end
    runs(list,function(kind,from,to)
        local left,right = solid(from-1),solid(to)
        local x,w = (left+right)/2,right-left
        if kind=="wall" or kind=="timber" then
            rooms = {}
            if kind=="wall" then masonry(x,middle,w,height)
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
        local x1,x2,at = s.at-s.w/2,s.at+s.w/2,z+0.03
        k:tri(x1,low,at, x2,low,at, x2,high,at, p.glass)
        k:tri(x1,low,at, x2,high,at, x1,high,at, p.glass)
    end
end

-- One storey around the origin of the frame. Its side walls may already stand behind the solid frame of the house.
function Walls.draw(k,b,w,d,seed,flanked)
    local p = b.palette
    local plain = not (p.window or p.mixed)
    local close = k.detail<2
    if close then k:box(0,0.065,0,w,0.14,d,p.metal)
    elseif plain then
        k:box(0,0.065,0,w,0.14,d,p.metal)
        return k:box(0,1.5925,0,w,2.915,d,p.glass)
    else k:box(0,1.525,0,w+(flanked and 0 or 2*proud),3.05,d+2*proud,p.stone) end
    for i=0,3,flanked and 2 or 1 do
        local own,side = k:at(0,0,0,90*i),i%2==1
        own.b,own.panel = b,Kit.panel
        local span,z = side and d or w,(side and w or d)/2
        local n = math.max(2,math.floor(span/2.1+0.5))
        local list = bays(b,n,seed+i*3,i==0)
        if close then near(own,b,list,z,span/n,seed+i*3,side and proud or 0)
        else far(own,b,list,z+proud,span/n,side and 1 or 2) end
    end
end

return Walls
