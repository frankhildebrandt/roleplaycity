local M = require("games.linden.scenery.materials")
local paint, dark = M.iron+0xc0842c, M.iron+0x2b2f30
local track, steel, pane = M.iron+0x3a3835, M.iron+0x6a5d50, M.glass+0x2f4148
local Handler = {w=5.4, d=3.1}

-- Five curved tines close around a bite of scrap.
local function grapple(k,x,y,z)
    k:rod(x,y+1.3,z,x,y+0.45,z,0.2,dark,k.detail == 0 and 9 or 5)
    for i = 1,5 do
        local a = i*math.pi*0.4
        local c,s = math.cos(a),math.sin(a)
        k:rod(x+0.2*c,y+0.5,z+0.2*s,x+0.95*c,y+0.1,z+0.95*s,0.13,dark,5)
        k:rod(x+0.95*c,y+0.1,z+0.95*s,x+0.5*c,y-0.75,z+0.5*s,0.1,dark,5)
    end
    if k.detail > 1 then return end
    for i = 1,7 do
        local a,t = i*2.4,i*0.13
        k:rod(x-t*math.cos(a),y-0.5,z-t*math.sin(a),x+0.9*math.cos(a+1),y+0.1-i%3*0.3,z+0.9*math.sin(a+1),0.06+i%2*0.05,steel,5)
    end
end

local function undercarriage(k)
    for s = -1,1,2 do
        k:box(0,0.52,s*1.2,4.3,0.9,0.66,track)
        for e = -1,1,2 do k:rod(e*2.15,0.52,s*0.87,e*2.15,0.52,s*1.53,0.45,track,k.detail == 0 and 14 or 8) end
        if k.detail == 0 then
            for i = -8,8 do k:box(i*0.27,0.98,s*1.2,0.09,0.06,0.7,dark) end
            for i = -2,2 do k:rod(i*0.8,0.5,s*1.52,i*0.8,0.5,s*1.56,0.24,steel,10) end
        end
    end
    k:box(0,0.85,0,2.2,0.5,1.8,dark)
    k:post(0,1.05,0,0.85,0.3,dark,0.85,k.detail == 0 and 16 or 8)
end

-- The raised cab lets the driver look down into the bunker.
local function house(k)
    k:box(-0.9,1.95,0,3,1.2,2.6,paint,4)
    k:box(-2.25,1.8,0,0.6,1.2,2.5,dark,4)
    k:box(0.9,3.35,0.85,1.5,1.7,1.1,paint,3)
    k:box(0.95,3.5,0.85,1.48,1.1,1.14,pane)
    k:box(0.9,1.95,0.85,0.8,1.2,0.8,dark)
    if k.detail > 1 then return end
    k:post(-1.6,2.5,-0.7,0.09,0.9,dark,0.09,8)
    for i = 0,4 do k:box(-2.56,1.5+i*0.16,0,0.03,0.07,1.9,steel) end
    k:box(0.9,4.25,0.85,0.2,0.14,0.2,0x18ffb14a)
end

-- A scrap handler at work. Local +X is the way its boom reaches, TURN swings the upper carriage.
function Handler.draw(k,turn)
    undercarriage(k)
    local top = k:at(0,0,0,turn)
    house(top)
    top:rod(0.4,2.2,-0.25,3.2,7.1,-0.25,0.27,paint,k.detail == 0 and 8 or 4)
    top:rod(3.2,7.1,-0.25,7.6,6.5,-0.25,0.2,paint,k.detail == 0 and 8 or 4)
    top:rod(1.5,2.1,-0.25,2.5,5.4,-0.25,0.1,steel,6)
    if k.detail < 2 then
        top:rod(2.2,5.9,-0.25,4.6,7,-0.25,0.08,steel,6)
        top:cord(0.03,dark,{0.5,2.6,0, 2,6.2,0, 3.2,7.45,-0.1, 5.4,6.95,-0.1, 7.5,6.1,-0.2})
    end
    grapple(top,7.6,5.15,-0.25)
end

function Handler.populate(cell,x,z)
    cell.solids[#cell.solids+1] = {x=x,z=z,w=Handler.w,d=Handler.d,h=4.3}
end

return Handler
