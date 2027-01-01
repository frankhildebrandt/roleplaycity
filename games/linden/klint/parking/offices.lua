-- The office tower above the parking decks follows the design of its lot like every other tower downtown.
local Crowns = require("games.linden.klint.towers.crowns")
local Designs = require("games.linden.klint.towers.designs")
local District = require("games.linden.klint.towers.district")
local Kit = require("games.linden.scenery.buildings.kit")
local Plan = require("games.linden.klint.towers.plan")
local rise = require("games.linden.klint.towers.rise")

return function(g,cell,p,detail,low)
    local b = {kind="block",style="finance",x=p.x-cell.x,y=p.y,z=p.z-cell.z,w=p.w,d=p.d,h=58,facing=1,seed=p.seed,
        look=District.design(p),fine=cell.fine}
    local k,design = Kit.new(g,b,detail),Designs.of(b)
    Crowns.parapet(k,Plan.rect(b.w,b.d),low,design.style.trim)
    rise(k,design,b.w-3,b.d-3,low,b.h)
end
