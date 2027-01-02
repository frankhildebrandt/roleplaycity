local M = require("games.linden.scenery.materials")
local Hall = {depth=0.62, width=1.6, head=2.86}
local brass,iron = M.iron+0x9a7b48,M.iron+0x2a2e2f
local glass,tile,plate = M.glass+0x33403f,M.pavers+0xa8a294,0xbfb69e

-- The opening in the wall, or nothing where only a painted door stands.
function Hall.recess(u) return u.x-Hall.width/2,u.x+Hall.width/2 end

-- Nine names and a speaker on the jamb.
local function bells(k,x,z)
    k:panel(x,1.42,z,0.2,0.44,brass)
    for i=0,7 do k:panel(x+(i%2-0.5)*0.09,1.33+math.floor(i/2)*0.055,z+0.006,0.07,0.032,plate) end
    k:panel(x,1.57,z+0.006,0.12,0.06,iron)
end

-- A second front door of a long house: two steps up in a shallow porch, panelled leaves, a fanlight and the bells.
function Hall.draw(k,u,z,trim,grand)
    local x,w,head,back = u.x,Hall.width,Hall.head,z-Hall.depth
    if k.detail>1 then
        k:panel(x,head/2+0.1,z+0.04,w+0.5,head+0.3,trim)
        return k:panel(x,head/2,z+0.06,w,head,u.paint)
    end
    for s=-1,1,2 do
        k:box(x+s*(w/2+0.14),head/2,z-0.02,0.28,head+0.1,0.34,trim)
        k:panel(x+s*w/2,head/2,z-Hall.depth/2,Hall.depth,head,trim,true)
    end
    k:box(x,head+0.17,z,w+0.72,0.34,0.44,trim)
    k:box(x,0.02,z-0.16,w,0.24,0.34,tile)
    k:box(x,0.1,z-0.47,w,0.42,0.32,tile)
    local floor = 0.31
    k:tri(x-w/2,head,z,x-w/2,head,back,x+w/2,head,back,trim)
    k:tri(x-w/2,head,z,x+w/2,head,back,x+w/2,head,z,trim)
    k:panel(x,(floor+head)/2,back,w,head-floor,iron)
    k:panel(x,2.63,back+0.02,w-0.16,0.36,glass)
    for s=-1,1,2 do
        local u_ = x+s*(w/4-0.02)
        k:panel(u_,(floor+2.38)/2,back+0.02,w/2-0.1,2.38-floor,u.paint)
        k:panel(u_,1.72,back+0.035,w/2-0.36,0.98,glass)
        if k.detail==0 then
            k:panel(u_,0.78,back+0.035,w/2-0.36,0.5,u.paint-0x0a0a0a)
            k:box(x+s*0.08,1.25,back+0.06,0.035,0.3,0.06,brass)
        end
    end
    if k.detail>0 then return end
    if not grand then bells(k,x+w/2+0.14,z+0.155) end
    k:box(x,head-0.09,z-0.3,0.3,0.1,0.3,grand and brass or iron)
end

return Hall
