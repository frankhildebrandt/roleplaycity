-- On the highest level a distant house shows the same panes as from the street. Lower levels keep their wide bays.
-- The towers stay above their own lot, and every kind of facade, mass and crown stands somewhere in Klint.
local Houses = require("games.linden.klint.houses")
local Designs = require("games.linden.klint.towers.designs")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local Fine = require("games.linden.klint.fine")
local Plan = require("games.linden.klint.towers.plan")
local apartments = require("games.linden.klint.breakers.apartments")
local Hotels = require("games.linden.klint.hotels")
local origin = {x=0,z=0}

local function ignore() end

-- The painted rooms above the street by place and colour, with both triangles of each pane.
local function panes(draw)
    local found,count = {},0
    local mesh = setmetatable({triangle=function(_,x,y,z,u,v,w,a,h,c,color)
        local tag = math.floor(color/0x1000000)
        if y<5 or (tag<0x19 or tag>0x1c) and (tag<0x0a or tag>0x0d) then return end
        found[("%.2f %.2f %.2f %.2f %x"):format(x,y,z,h,color)],count = true,count+1
    end,vertexCount=function() return 0 end},{__index=function() return ignore end})
    draw(mesh)
    return found,count
end

local function same(draw,name)
    local near,count = panes(function(g) draw(g,1,false) end)
    local far,distant = panes(function(g) draw(g,3,true) end)
    assert(count>0 and count==distant,name.." loses panes")
    for key in pairs(near) do assert(far[key],name.." changes a pane") end
    local _,plain = panes(function(g) draw(g,3,false) end)
    assert(plain==0,name.." paints rooms on lower levels")
end

-- Count the triangles and keep each of them above the lot. Cornices may stand out a little.
local function measure(b,detail,fine)
    local count,tall = 0,0
    local mesh = setmetatable({vertexCount=function() return 3*count end,
        triangle=function(_,x,y,z,u,v,w,a,h,c)
            count,tall = count+1,math.max(tall,y,v,h)
            for _,at in ipairs({{x,z,y},{u,w,v},{a,c,h}}) do
                assert(at[3]<5 or math.abs(at[1]-b.x)<=b.w/2+0.3 and math.abs(at[2]-b.z)<=b.d/2+0.3,"tower "..b.seed.." leaves its lot")
            end
        end,
        box=function() count = count+12 end,
        tube=function(_,_,_,_,_,_,_,_,_,n) count = count+4*(n or 8) end,
    },{__index=function() return ignore end})
    Houses.draw(mesh,Fine({fine=fine},b),detail)
    return count,tall
end

local seen,kinds = {},0
local function note(name)
    if not seen[name] then seen[name],kinds = true,kinds+1 end
end
for seed=1,397 do
    local narrow = seed%5==0
    local b = {kind="block",style="finance",seed=seed*7,x=0,y=0,z=0,w=narrow and 13 or 30+seed%7,d=narrow and 11 or 27+seed%7,
        h=53+seed%98,facing=seed%2*2-1}
    same(function(g,detail,fine) Houses.draw(g,Fine({fine=fine},b),detail) end,"tower "..b.seed)
    local fine,tall = measure(b,3,true)
    local plain = measure(b,3,false)
    assert(plain<fine and fine<20000,("tower %d takes %d triangles"):format(b.seed,fine))
    assert(tall>b.h+3 and tall<b.h+42,"tower "..b.seed.." ends at "..tall)
    local design = Designs.of(b)
    note(design.style.order); note(design.mass); note(design.crown)
end
assert(kinds==4+8+8,kinds.." kinds of towers")

local square = Plan.inset(Plan.rect(10,6),1)
assert(Plan.size(square)==8 and select(2,Plan.size(square))==4)
for _,side in ipairs(Plan.edges(Plan.notch(10,10,2))) do assert(math.abs(math.abs(side.first)-1)<1e-9) end

-- Neighbours downtown differ in design and tone, hotels included, and some dark or glazed shafts stand between the stone along the water.
local towers,front,hotels = {},{},0
local world = require("engine.world").new(require("games.linden").layout)
world.grid:visit(140,12170,690,12500,function(cell)
    for _,b in ipairs(cell.houses or {}) do
        if b.style=="finance" and not b.levels then
            assert(b.look,("No look for %s at %.0f %.0f, %.0f wide"):format(b.seed,b.x,b.z,b.w))
            local near = Designs.of(setmetatable({x=b.x-cell.x,z=b.z-cell.z},{__index=b})).style
            assert(near==Designs.of(b).style,"tower "..b.seed.." changes on the way there")
            local column = math.floor(b.x/48+0.5)
            towers[b] = near
            if Hotels.replace(b) then hotels = hotels+1 end
            if not front[column] or front[column].z<b.z then front[column] = b end
        end
    end
end)
local lots,glazed = 0,0
for a,first in pairs(towers) do
    lots = lots+1
    for b,second in pairs(towers) do
        if a~=b and (a.x-b.x)^2+(a.z-b.z)^2<75^2 then
            assert(first.name~=second.name and first.tone~=second.tone,
                ("%s and %s look alike: %s, %s"):format(a.address or a.seed,b.address or b.seed,first.name,second.name))
        end
    end
end
for column=7,12 do
    local tone = towers[front[column]].tone
    if tone=="dark" or tone=="blue" then glazed = glazed+1 end
end
assert(hotels==3,hotels.." hotels follow their neighbours")
assert(lots>40 and glazed>=2 and glazed<=4,glazed.." glazed towers along the water")

local checked = 0
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.home=="apartments" and not b.residents then
        same(function(g,detail,fine)
            local own = Fine({fine=fine},b)
            local k = Frame.new(g,origin,own,detail)
            k.b,k.panel = own,Kit.panel
            apartments(k,own)
        end,b.address)
        checked = checked+1
    end
end
assert(checked>0)
print(("PASS Klint skyline · %d kinds of parts, %d apartment houses"):format(kinds,checked))
