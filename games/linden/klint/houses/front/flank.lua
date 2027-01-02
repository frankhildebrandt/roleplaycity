local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Fittings = require("games.linden.klint.houses.front.fittings")
local Flank = {}

-- The wall towards the cross street as a face that looks along local +Z, with the front corner on the b.flank side.
local function turned(k,b)
    local f = Frame.turn(k)
    return b.flank==1 and f or Frame.turn(Frame.turn(f))
end

-- A shop at the corner continues with one more window, without a second door.
local function corner(u,x,w)
    return setmetatable({x=x,w=w,entry=false,awning=false,state=u.state=="papered" and "papered" or "down"},{__index=u})
end

-- Small things hang between the bays, never the same one twice in a row.
local hung = {Fittings.meters,Fittings.bills,Fittings.conduit,Fittings.vent,Fittings.siamese,Fittings.stickers,Fittings.bills}
local function furnish(f,b,z,count,step)
    if f.detail>1 then return end
    for i=1,count-1 do
        local key = b.seed+i*i*3+i*5
        if key%3~=0 then hung[math.floor(key/3)%#hung+1](f,b.flank*(i-count/2)*step,z-0.12,b.seed+i) end
    end
end

-- Closed bays replace some of the small barred windows of houses/ends.lua, whose numbers and widths they share.
function Flank.draw(k,b,plan,bay)
    if not plan.bays then return end
    local f,z = turned(k,b),b.w/2
    local count = math.floor(b.d/3.2)
    local step = b.d/count
    for i=1,count do
        local u = plan.bays[i]
        if u then
            local x = b.flank*(i-(count+1)/2)*step
            if u.shop then u = corner(u.shop,x,step-0.12)
            else u.x,u.w,u.index = x,step*(plan.grand and 0.82 or 0.64)+(plan.grand and 0.44 or 0.71),i end
            bay(f,b,u,z,plan)
        end
    end
    if not plan.grand then furnish(f,b,z,count,step) end
end

return Flank
