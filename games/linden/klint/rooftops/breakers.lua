-- Tidy roofs by the sea: pale ballast and stonecrop, slim skylights and machines behind louvres.
local top = require("games.linden.klint.rooftops")
local Form = require("games.linden.klint.breakers.form")
local M = require("games.linden.scenery.materials")
local Spot = require("games.linden.scenery.rooftops.spot")
local boards = M.exterior(M.planks)+0x9a7d5f
local Breakers = {}

local function look(p)
    return {wall=p.stone,trim=p.trim,screen=p.stone}
end

function Breakers.apartments(k,b)
    top(k,{x=0,z=-0.8,w=b.w-2.3,d=b.d-4.1},b.h,"seaside",b.seed,look(b.palette))
end

-- Towers that reach through the roof keep their place. Villas with a gable or a hip have no flat roof.
function Breakers.villa(k,b)
    local form = Form.of(b)
    for n,m in pairs(form.decks) do
        Spot.new(k,m.x,n*Form.pitch+0.12,m.z):flat(0,0,0,m.w-0.1,m.d-0.1,boards)
    end
    if form.name=="gable" or form.pitched then return end
    local m,y,blocked = form[#form],(#form+1)*Form.pitch,{}
    for i,o in ipairs(form.blocks) do
        if o.high>y then blocked[#blocked+1] = {x=o.x,z=o.z,w=o.w+0.3,d=o.d+0.3} end
    end
    top(k,{x=m.x,z=m.z,w=m.w+0.1,d=m.d+0.1},y,"villa",b.seed,look(b.palette),blocked)
end

function Breakers.draw(k,b)
    if b.interior then return end
    if b.home=="villa" then Breakers.villa(k,b) else Breakers.apartments(k,b) end
end

return Breakers
