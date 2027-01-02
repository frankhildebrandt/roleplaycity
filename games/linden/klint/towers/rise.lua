-- The volumes of a tower above its podium, with their walls, terraces and the crown on the highest one. The podium has a
-- floor plan of its own.
local Crowns = require("games.linden.klint.towers.crowns")
local Facade = require("games.linden.klint.towers.facade")
local Lights = require("games.linden.klint.towers.lights")
local Masses = require("games.linden.klint.towers.masses")
local Plan = require("games.linden.klint.towers.plan")
local Upkeep = require("games.linden.klint.towers.upkeep")
local Tiers = require("games.linden.klint.rooftops.tiers")

local function highest(tiers)
    local top = tiers[1]
    for _,t in ipairs(tiers) do if t.high>top.high then top = t end end
    return top
end

return function(k,design,podium,w,d,low,high)
    local style = design.style
    local tiers = Masses[design.mass](w,d,low,high,k.b.seed%11/10)
    for _,t in ipairs(tiers) do
        Facade.plan(k,Plan.edges(t.plan),t.low,t.high,style)
    end
    local top = highest(tiers)
    Tiers.tower(k,podium,low,tiers,top,design.crown,k.b.seed,style)
    if style.belt then Facade.finials(k,Plan.edges(top.plan),top.high,style) end
    if style.order=="curtain" then Upkeep.cradle(k,top.plan,top.high) end
    top.w,top.d = Plan.size(top.plan)
    Crowns[design.crown](k,top,design.flood and Lights.crown(style) or style)
end
