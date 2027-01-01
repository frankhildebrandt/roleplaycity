-- The colliders of a piece are the boxes and posts that it draws. Cloth and wires give way, and nothing above the head
-- of a person counts.
local dice = require("games.linden.scenery.rooftops.dice")
local Spot = require("games.linden.scenery.rooftops.spot")
local head,sheet,wire = 1.9,0.03,0.03
local white = 0xffffff

local function ignore() return 0 end
local silent = setmetatable({},{__index=function() return ignore end})

local function put(list,x1,x2,y1,y2,z1,z2)
    if y1>=head or y2<0.08 or math.min(x2-x1,z2-z1)<sheet then return end
    list[#list+1] = {x=(x1+x2)/2,y=y1,z=(z1+z2)/2,w=x2-x1,h=y2-y1,d=z2-z1}
end

-- Draws like a kit, but only keeps the measures. Slanted sheets share one hull per piece.
local function recorder(list)
    local k = {detail=1,g=silent,b={x=0,y=0,z=0,facing=1},joint=ignore}
    function k:box(x,y,z,w,h,d)
        put(list,x-w/2,x+w/2,y-h/2,y+h/2,z-d/2,z+d/2)
    end
    function k:tube(x,y,z,u,v,w,r,tip)
        local upright = math.abs(x-u)+math.abs(z-w)<0.01
        local level = math.abs(y-v)<0.01 and (math.abs(x-u)<0.01 or math.abs(z-w)<0.01)
        local side = math.max(r,tip)
        if side<wire or not (upright or level) then return end
        local high = upright and 0 or side
        put(list,math.min(x,u)-side,math.max(x,u)+side,math.min(y,v)-high,math.max(y,v)+high,math.min(z,w)-side,math.max(z,w)+side)
    end
    function k:tri(x,y,z,u,v,w,a,b,c)
        local low,high = math.min(y,v,b),math.max(y,v,b)
        if high-low<0.2 or low>=head then return end
        local h = k.hull or {math.huge,-math.huge,math.huge,-math.huge,math.huge,-math.huge}
        k.hull = {math.min(h[1],x,u,a),math.max(h[2],x,u,a),math.min(h[3],low),math.max(h[4],high),math.min(h[5],z,w,c),math.max(h[6],z,w,c)}
    end
    return k
end

-- A place from the plan of the roof becomes boxes above the height of that roof.
return function(place)
    local list = {}
    local k = recorder(list)
    place.piece.draw(Spot.new(k,place.x,0.03,place.z,place.quarter),{wall=white,trim=white},dice(place.seed))
    if k.hull then put(list,unpack(k.hull)) end
    return list
end
