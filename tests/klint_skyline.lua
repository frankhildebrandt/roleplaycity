-- On the highest level a distant house shows the same panes as from the street. Lower levels keep their wide bays.
local Houses = require("games.linden.klint.houses")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Fine = require("games.linden.klint.fine")
local apartments = require("games.linden.klint.breakers.apartments")
local origin = {x=0,z=0}

local function ignore() end

-- The painted rooms above the street by place and colour, with both triangles of each pane.
local function panes(draw)
    local found,count = {},0
    local mesh = setmetatable({triangle=function(_,x,y,z,u,v,w,a,h,c,color)
        local tag = math.floor(color/0x1000000)
        if y<5 or tag<0x19 or tag>0x1c then return end
        found[("%.2f %.2f %.2f %.2f %x"):format(x,y,z,h,color)],count = true,count+1
    end},{__index=function() return ignore end})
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

local rhythms,kinds = {},0
for seed=1,97 do
    local b = {kind="block",style="finance",seed=seed,x=0,y=0,z=0,w=30,d=28,h=60+seed%70,facing=1}
    same(function(g,detail,fine) Houses.draw(g,Fine({fine=fine},b),detail) end,"tower "..seed)
    local bays = require("games.linden.klint.houses.bays")(b,30,60)
    local key = ("%.2f %.2f"):format(bays.width/bays.gap,bays.height/bays.step)
    if not rhythms[key] then rhythms[key],kinds = true,kinds+1 end
end
assert(kinds==6,"the towers repeat "..kinds.." rhythms")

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
print(("PASS Klint skyline · %d rhythms, %d apartment houses"):format(kinds,checked))
