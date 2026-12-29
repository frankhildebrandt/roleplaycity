local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Shops = {
    {name="Atlas Rigging", color=0x323d42, ink=0xe0b673, font="bold", stock=14, mark="block"},
    {name="Dean Market", color=0x5a352c, ink=0xe1c7a2, font="bold", stock=13, mark="scale"},
    {name="Riley Hardware", color=0x3c4538, ink=0xe9b870, font="bold", stock=14, mark="bolt"},
    {name="Weston Fish Co.", color=0x273b4c, ink=0xd6d2be, font="serif", stock=11, mark="fin"},
    {name="Marlow Books", color=0x493436, ink=0xe8c5a1, font="serif", stock=10, mark="spines"},
    {name="Nash Opticians", color=0x263e40, ink=0xd6c6ab, font="bold", stock=1, mark="lens"},
}

local function emblem(k, shop)
    local ink = shop.ink
    local function line(x,y,u,v)
        k:rod(x,y,0,u,v,0,0.026,ink,4)
    end
    if shop.mark == "block" then
        k:loop(0,0,0,0.17,0.24,0.029,ink,true)
        k:loop(0,-0.05,0,0.09,0.09,0.025,ink,true)
    elseif shop.mark == "scale" then
        line(-0.26,0.12,0.26,0.12)
        line(0,-0.21,0,0.21)
        for s = -1, 1, 2 do
            line(s*0.18,0.12,s*0.28,-0.11)
            line(s*0.18,0.12,s*0.08,-0.11)
            line(s*0.28,-0.11,s*0.08,-0.11)
        end
    elseif shop.mark == "bolt" then
        k:loop(0,0,0,0.24,0.24,0.032,ink,true,6)
        k:loop(0,0,0,0.11,0.11,0.022,ink,true)
    elseif shop.mark == "fin" then
        k:tri(-0.27,-0.12,0,0.04,-0.04,0,0.24,0.19,0,ink)
        line(-0.26,-0.18,0.25,-0.18)
    elseif shop.mark == "spines" then
        for i = -2, 0 do line(i*0.11,-0.22,i*0.11,0.22) end
        line(0.13,-0.22,0.22,0.19)
    else
        for s = -1, 1, 2 do k:loop(s*0.145,0,0,0.118,0.118,0.022,ink,true) end
        line(-0.06,0.062,0.06,0.062)
    end
end

function Shops.draw(k,b)
    local shop, z, w = b.shop,b.d/2,b.w-0.64
    local paint = M.iron+shop.color
    k:box(0,1.9,z,w,3.8,0.19,paint)
    for s = -1, 1, 2 do
        local x = s*(w+1.47)/4
        local span = (w-2.27)/2
        k:panel(x,1.68,z+0.12,span,2.41,M.lit+0x3f5e60+shop.stock)
        k:box(x,2.42,z+0.16,span,0.08,0.13,paint)
        k:box(x,0.45,z+0.13,span+0.28,0.12,0.28,paint)
        for i = -1, 1 do k:box(x+i*span/4,1.68,z+0.15,0.066,2.41,0.13,paint) end
    end
    k:panel(0,1.44,z+0.12,1.34,2.57,M.glass+0x374245)
    k:box(0.54,1.15,z+0.2,0.05,0.55,0.09,shop.ink)
    k:box(0,3.37,z+0.17,w+0.14,0.79,0.22,shop.color)
    Paint.face(k,0,3.01,z+0.291,w,0.034,shop.ink)
    emblem(k:at(0.6-w/2,3.37,z+0.32),shop)
end

function Shops.label(fonts,b)
    local shop, reach = b.shop,b.d/2+0.32
    local font = fonts[shop.font]
    local size = math.min(0.49,(b.w-3)/font:width(shop.name,1,0.03))
    font:sign(shop.name,b.x+reach*b.sin,3.37,b.z+reach*b.cos,size,b.yaw,shop.ink,0.03)
end

return Shops
