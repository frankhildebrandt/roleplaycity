local shaft = require("games.linden.klint.breakers.shaft")
local Glass = require("games.linden.klint.breakers.glazing")
local Site = require("games.linden.klint.breakers.crown.site")
local M = require("games.linden.scenery.materials")
local Stairs = {}
local x,w,front,back,turn = Site.centre,Site.width,Site.first,Site.last,Site.turn
local wood,metal,glass = M.planks+0xb3835c,0x293838,Glass.screen(220)
local length = (front-turn)/Site.count
local rise = Site.pitch/(2*Site.count)

-- Cut each slab on the same perimeter used for the flights and their half-landing.
local function slab(wall,n)
    local a,b,c,d = unpack(Site.levels[n])
    local y = n*Site.pitch
    local function strip(l,r,u,v)
        local part = wall((l+r)/2,y-0.17,(u+v)/2,r-l,0.34,v-u,M.plaster+0xcebba3)
        if n==2 then part.finish = M.concrete+0xd3c6b5 end
        return part
    end
    strip(a,b,c,back)
    -- Feet can touch the landing while the centre of the avatar is still one riser below.
    strip(a,b,front,d).step = rise+0.001
    strip(a,x-w,back,front)
    strip(x+w,b,back,front)
end

function Stairs.build(box,wall)
    local span = front-back
    for n=1,3 do
        slab(wall,n)
        local y = (n-1)*Site.pitch
        local mid = y+Site.pitch/2
        for side=-1,1,2 do
            shaft(box,wall,x+side*w,mid,front,back,Site.pitch,metal,glass)
            for i=1,Site.count do
                local z = front-length*(i-0.5)
                local h = y+(side==1 and i or 2*Site.count-i+1)*rise
                local u = x+side*w/2
                box(u,h-0.087,z,w,0.174,length,wood)
                box(u,h-0.038,z+side*(length/2-0.01),w-0.08,0.017,0.022,0x01ffe0ab)
            end
        end
        wall(x,mid,back,w*2-0.04,Site.pitch-0.018,0.09,metal)
        wall(x,mid,(turn+front)/2,0.1,Site.pitch-0.024,front-turn-0.04,glass)
        box(x,mid-0.09,(turn+back)/2,w*2,0.18,turn-back,wood)
        box(x,mid+1.97,back+0.06,2.4,0.055,0.06,0x01ffe2bc)
    end
    -- A satin interlayer keeps the bedroom private from both flights, right up to the rear window.
    local rear = -6.395
    local centre = (front+rear)/2
    wall(x-w,1.5*Site.pitch,(back+rear)/2,0.075,Site.pitch-0.024,back-rear-0.1,glass)
    box(x-w,1.5*Site.pitch,centre,0.048,Site.pitch-0.04,front-rear-0.04,0xacc4c3)
    for _,h in ipairs({1.24,1.31}) do
        box(x-w,Site.pitch+h,centre,0.056,0.024,front-rear-0.06,0xdbe7e2)
    end
    -- Recess the cabinet under the last tread to clear the return lane at the floor switch.
    wall(x-w/2,1.50,front+0.46,w,3,0.12,wood)
    for _,u in ipairs({x-w,x}) do wall(u,1.50,front+0.23,0.09,3,0.46,metal) end
    box(x-w/2,1.50,front+0.53,0.018,3,0.032,metal)
    for _,u in ipairs({x-w/2-0.09,x-w/2+0.09}) do
        box(u,1.12,front+0.55,0.032,0.54,0.05,0xb1905d)
    end
    local roof = 3*Site.pitch
    for i=0,30 do
        box(0.52,roof+0.009,-5.95+i*0.185,7.42,0.018,0.179,M.planks+0x9a6e4b)
    end
    for side=-1,1,2 do
        shaft(box,wall,x+side*w,roof+1.16,front,back,2.32,metal,Glass.solar(220)).channel = metal
    end
    wall(x,roof+1.16,back,w*2,2.32,0.11,metal)
    wall(x+w/2,roof+1.16,front,w,2.32,0.1,wood)
    wall(x,roof+2.38,(front+back)/2,w*2+0.32,0.14,span+0.34,metal)
    box(x,roof+2.29,front-0.3,2.71,0.04,0.07,0x01ffdda1)
end

function Stairs.rails(k)
    for n=0,2 do
        for side=-1,1,2 do
            local u = x+side*(w-0.095)
            local y = n*Site.pitch+0.94
            k:rod(u,y+(side==1 and rise or Site.pitch),front-length/2,
                u,y+Site.pitch/2,turn+length/2,0.038,metal,20)
        end
    end
end

return Stairs
