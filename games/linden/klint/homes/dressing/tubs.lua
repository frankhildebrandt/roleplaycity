local M = require("games.linden.scenery.materials")
local Places = require("games.linden.klint.homes.dressing.places")
local plant = require("games.linden.klint.homes.dressing.things.plant")
-- The model of the orange tree ends at its trunk and the planters come empty. All of them get what they lack.
local lacking = {}

function lacking.zitrusbaum(k)
    k:post(0,0,0,0.19,0.34,M.soil+0xa9613f,0.25,14)
    k:post(0,0.34,0,0.27,0.05,M.soil+0xb56c48,0.27,14)
    k:post(0,0.39,0,0.235,0.004,M.soil+0x3b2a1d,0.235,12)
end

function lacking.pflanzkuebel(k)
    k:post(0,0.49,0,0.31,0.02,M.soil+0x3b2a1d,0.31,12)
    for i=1,3 do
        local a = i*2.1
        plant(k:at(0.13*math.cos(a),0.5,0.13*math.sin(a),i*70),1.05+i*0.17)
    end
end

function lacking.motel_kuebel(k) plant(k:at(0,0.38,0),1.25) end

return function(mesh,level)
    for _,item in ipairs(level.items) do
        local draw = lacking[item.shape.id]
        if draw then draw(Places.standing(mesh,level,item)) end
    end
end
