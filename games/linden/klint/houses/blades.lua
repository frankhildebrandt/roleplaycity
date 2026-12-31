local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local frontage = require("games.linden.klint.homes.frontage")
local Blades = {}
local iron = M.iron+0x35383a
local neon = {cup=0xff8760, bars=0xde5334, bowl=0xff6935, lens=0x5aded6}
local drawings = {}

-- The cup and the diner share a saucer, but only the coffee has a handle.
local function crockery(k,ink,light,cup)
    local x = cup and -0.05 or 0
    local w = cup and 0.226 or 0.314
    k:cord(0.026,ink,{x-w,0.043,0, x+w,0.043,0, x+0.13,-0.19,0, x-0.13,-0.19,0, x-w,0.043,0})
    k:rod(x-0.23,-0.263,0,x+0.23,-0.263,0,0.021,light)
    if cup then k:cord(0.023,ink,{0.18,0.04,0, 0.31,0.04,0, 0.28,-0.08,0, 0.13,-0.08,0}) end
    for s=-1,1,2 do
        local u = x+s*0.076
        k:cord(0.019,light,{u,0.12,0, u+0.032,0.18,0, u-0.014,0.24,0, u+0.016,0.31,0})
    end
end
drawings.cup,drawings.bowl = crockery,crockery

function drawings.bars(k,ink,light)
    for i=-2,2 do
        local h = 0.31-0.092*math.abs(i)
        k:box(i*0.13,0,0,0.067,2*h,0.041,i==0 and light or ink)
    end
end

function drawings.lens(k,ink,light)
    for s=-1,1,2 do
        k:loop(s*0.19,0,0,0.144,0.144,0.027,ink,true,16)
        k:rod(s*0.345,0.04,0,s*0.392,0.09,0,0.022,light)
    end
    k:rod(-0.06,0.049,0,0.06,0.049,0,0.022,light)
end

function drawings.wheel(k,ink)
    k:loop(0,0,0,0.316,0.316,0.032,ink,true,16)
    for i=0,3 do
        local a = i*math.pi/4+0.18
        local x,y = math.sin(a)*0.31,math.cos(a)*0.31
        k:rod(-x,-y,0,x,y,0,0.016,ink)
    end
    k:rod(0,0,0,0,0,0.04,0.061,ink,8)
end

function drawings.bloom(k,ink)
    k:cord(0.025,ink,{-0.27,0.25,0, -0.14,0.14,0, 0,0.31,0, 0.14,0.14,0, 0.27,0.25,0,
                       0.21,0.03,0, 0,-0.08,0, -0.21,0.03,0, -0.27,0.25,0})
    k:rod(0,-0.08,0,0,-0.34,0,0.027,ink)
    k:cord(0.02,ink,{0,-0.28,0, 0.19,-0.12,0, 0.23,-0.19,0, 0,-0.28,0})
end

function drawings.kiln(k,ink)
    k:cord(0.03,ink,{-0.28,-0.24,0, -0.28,0.09,0, -0.14,0.26,0, 0.14,0.26,0,
                      0.28,0.09,0, 0.28,-0.24,0, -0.28,-0.24,0})
    k:cord(0.026,ink,{-0.091,-0.24,0, -0.091,0,0, 0.091,0,0, 0.091,-0.24,0})
end

-- Anchor both stays in the unlettered right end of the fascia, including curved streets.
local function mount(cell,b)
    local home = b.homes and b.homes.shop and b.homes
    if b.rebuilt and not b.hospitality and not home then return end
    local shop = b.shop
    if not shop or not drawings[shop.mark] then return end
    local c,s = b.cos or b.facing,b.sin or 0
    local x,z = math.min(5.85,b.w/2-1),b.d/2+1.24
    if home then
        local middle,width = frontage(home)
        x = middle+math.min(5.85,width/2-0.5)
    end
    cell.blades = cell.blades or {}
    table.insert(cell.blades,{
        x=b.x+c*x+s*z, y=b.y+(b.yaw and 3.44 or 3.5), z=b.z+c*z-s*x,
        yaw=b.yaw or (b.facing==1 and 0 or math.pi), shop=shop,
    })
end

function Blades.populate(cell)
    for _,b in ipairs(cell.houses) do mount(cell,b) end
    if cell.oldtown then
        for _,b in ipairs(cell.oldtown) do mount(cell,b) end
    end
end

local function blade(k,shop)
    local mark = shop.mark
    local glow = neon[mark]
    local ink = glow and 0x18000000+shop.ink or shop.ink
    local edge = glow and 0x18000000+glow or shop.ink
    local sides = mark=="kiln" and 8 or (k.detail==0 and 24 or 12)
    k:box(0,0,-0.912,0.17,0.61,0.12,iron)
    k:rod(-0.072,0,0,0.072,0,0,0.52,M.iron+shop.color,sides)
    k:rod(-0.018,0,0,0.018,0,0,0.525,edge,sides)
    for s=-1,1,2 do
        k:box(0,s*0.216,-0.648,0.075,0.064,0.53,iron)
        local face = k:at(s*0.087,0,0,s*90)
        face:loop(0,0,0,0.458,0.458,0.021,edge,true,sides)
        drawings[mark](face,ink,edge,mark=="cup")
    end
end

function Blades.draw(g,cell,detail)
    if not cell.blades or detail>1 then return end
    for _,p in ipairs(cell.blades) do blade(Frame.new(g,cell,p,detail),p.shop) end
end

function Blades.lights(renderer,cell,power)
    if not cell.blades or power<=0 then return end
    for _,p in ipairs(cell.blades) do
        local color = neon[p.shop.mark]
        if color then renderer:light(p.x,p.y-0.38,p.z,3.8,color,0.82*power,true) end
    end
end

return Blades
