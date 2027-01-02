local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Lettering = require("games.linden.klint.clubs.lettering")
local Leaves = {}
local still = {x=0,y=0,z=0,yaw=0}
local letter = 0.087
local styles = {
    rubyrooms={leaf=M.planks+0x5c2530,panel=M.velvet+0x5c1626,metal=M.lacquer+0xb98a4a,plate=M.lacquer+0x2a0f18},
    aftercut={leaf=M.iron+0x343a48,panel=M.iron+0x454d5e,metal=M.iron+0x8d9299,plate=M.iron+0x1b1b24},
    klintshop={leaf=M.lacquer+0x1f6f76,panel=M.lacquer+0x1a6069,metal=M.lacquer+0xc59b5d,plate=M.lacquer+0x17293a},
    velvetfinch={leaf=M.lacquer+0x15413e,panel=M.planks+0x533627,metal=M.lacquer+0xc59b5d,plate=M.lacquer+0x221f23},
}

-- The collider matches the service doors of the shops, so reach, hearing and travel stay the same.
local function block(width) return {w=width,h=2.402,d=0.107,y=1.204} end

-- Both faces carry a panel above and below the rail, a kick plate, a bar handle and the sign.
local function face(k,s,text,w)
    local half = w/2-0.137
    k:bevel(0,1.66,0.03,2*half-0.026,0.98,0.02,s.panel,0.03,0.01)
    k:bevel(0,0.67,0.03,2*half-0.026,0.62,0.02,s.panel,0.03,0.01)
    k:box(0,0.17,0.028,w-0.08,0.26,0.008,s.metal)
    for t=-1,1,2 do
        k:box(0,1.66+t*0.505,0.034,2*half+0.004,0.016,0.014,s.metal)
        k:box(t*half,1.66,0.034,0.016,1.02,0.014,s.metal)
    end
    k:bevel(0,1.72,0.045,math.max(0.42,Lettering.width(text,letter)+0.1),0.19,0.014,s.plate,0.02,0.006)
    Lettering.draw(k:at(0,1.715,0.053),text,letter,s.metal)
    k:post(w/2-0.075,0.94,0.052,0.012,0.36,s.metal,nil,8)
    for t=-1,1,2 do k:rod(w/2-0.075,1.12+t*0.13,0.02,w/2-0.075,1.12+t*0.13,0.052,0.009,s.metal,6) end
end

local function sketch(style,text,box)
    return function(g)
        local k = Frame.new(g,still,still,0)
        k:bevel(0,box.y,0,box.w,box.h,0.046,style.leaf,0.012,0.008)
        for t=-1,1,2 do k:box(t*0.35*box.w,2.424,0,0.06,0.04,0.03,style.metal) end
        face(k,style,text,box.w)
        face(k:at(0,0,0,180),style,text,box.w)
    end
end

-- Name a leaf in the house style of a club. The first call registers it.
function Leaves.one(objects,club,name,text,width)
    local id = club.."_"..name
    if not objects.library[id] then
        local box = block(width or 1.24)
        objects:define(id,{draft={box},sketch=sketch(styles[club],text,box)})
    end
    return id
end

-- A wider leaf also covers the jambs of a doorway without a deep reveal.
function Leaves.of(objects,club,width)
    return {office=Leaves.one(objects,club,"buerotuer","OFFICE",width),washroom=Leaves.one(objects,club,"wctuer","WC",width)}
end

return Leaves
