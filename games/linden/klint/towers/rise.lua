-- The volumes of a tower above its podium, with their walls, parapets and the crown on the highest one.
local Crowns = require("games.linden.klint.towers.crowns")
local Facade = require("games.linden.klint.towers.facade")
local Lights = require("games.linden.klint.towers.lights")
local Masses = require("games.linden.klint.towers.masses")
local Plan = require("games.linden.klint.towers.plan")

local function highest(tiers)
    local top = tiers[1]
    for _,t in ipairs(tiers) do if t.high>top.high then top = t end end
    return top
end

return function(k,design,w,d,low,high)
    local style = design.style
    local tiers = Masses[design.mass](w,d,low,high,k.b.seed%11/10)
    for _,t in ipairs(tiers) do
        Facade.plan(k,Plan.edges(t.plan),t.low,t.high,style)
        Crowns.parapet(k,t.plan,t.high,style.trim)
    end
    local top = highest(tiers)
    top.w,top.d = Plan.size(top.plan)
    Crowns[design.crown](k,top,design.flood and Lights.crown(style) or style)
end
