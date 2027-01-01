-- A tower stands on the podium of its block. The tier of the caller draws that podium with its shops and doors.
local Crowns = require("games.linden.klint.towers.crowns")
local Designs = require("games.linden.klint.towers.designs")
local Facade = require("games.linden.klint.towers.facade")
local Lights = require("games.linden.klint.towers.lights")
local Masses = require("games.linden.klint.towers.masses")
local Plan = require("games.linden.klint.towers.plan")

local function highest(tiers)
    local top = tiers[1]
    for _,t in ipairs(tiers) do if t.high>top.high then top = t end end
    return top
end

return function(k,b,_,tier)
    local design,podium = Designs.of(b),Designs.podium(b)
    local style = design.style
    tier(k,b,1,0,podium,style.wall)
    Crowns.parapet(k,Plan.rect(b.w,b.d),podium,style.trim)
    local tiers = Masses[design.mass](b.w,b.d,podium,b.h,b.seed%11/10)
    for _,t in ipairs(tiers) do
        Facade.plan(k,Plan.edges(t.plan),t.low,t.high,style)
        Crowns.parapet(k,t.plan,t.high,style.trim)
    end
    local top = highest(tiers)
    top.w,top.d = Plan.size(top.plan)
    Crowns[design.crown](k,top,design.flood and Lights.crown(style) or style)
end
