local Deck = require("games.linden.klint.homes.facade.deck")
local Kit = require("games.linden.scenery.buildings.kit")
local Openings = require("games.linden.klint.homes.openings")
local Portal = require("games.linden.klint.homes.facade.portal")
local Skin = require("games.linden.klint.homes.facade.skin")
local Terrace = require("games.linden.klint.rooftops.terrace")
local M = require("games.linden.scenery.materials")
local colors = {wall=M.concrete+0xb7a98f,trim=M.concrete+0xd9cdb4}

-- The shop below already draws the street wall. This adds the house entrance, the balconies and the roof.
return function(g,origin,b,detail)
    if detail==3 then return end
    local h = {kind="block",style=b.style,seed=b.seed,x=b.x-origin.x,y=b.y,z=b.z-origin.z,facing=b.facing,w=b.w+0.24,d=b.d+0.24,h=b.h}
    local k = Kit.new(g,h,detail)
    if detail==0 then k.furniture = origin.furniture end
    for _,face in ipairs(Openings.faces(b,0)) do
        if not face.upright then face.from,face.to = -b.w/2,-b.above end
        if face.name~="right" then Skin.face(k,b,0,face,-0.5,b.heights[1],colors) end
    end
    for n=1,b.top do Deck.draw(k,b,n,n==b.top and colors.wall) end
    Deck.heads(k,b,b.top,colors.wall)
    Terrace.draw(k,b,colors.wall)
    if detail>1 then return end
    for _,d in ipairs(b.plans[0].doors) do
        if d.street then Portal.draw(k,b,d,b.d/2,colors.trim) end
    end
end
