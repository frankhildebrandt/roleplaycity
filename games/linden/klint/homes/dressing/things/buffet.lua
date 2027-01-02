local M = require("games.linden.scenery.materials")
-- Breakfast on a sideboard. Each thing stands on its origin and faces +Z.
local Buffet = {}
local crust = {0xb5793c,0xc98d4c,0x9a6130}

function Buffet.bread(k)
    k:post(0,0,0,0.11,0.07,M.soil+0xa67c48,0.15,12)
    for i=1,7 do
        local a,out = i*2.2,i==7 and 0 or 0.08
        k:ball(out*math.cos(a),i==7 and 0.12 or 0.082,out*math.sin(a),0.05,M.soil+crust[i%3+1],0.034)
    end
end

function Buffet.juice(k,dice)
    local color = dice:pick({0xe3973a,0xc9493a,0xd9b04a})
    k:post(-0.07,0,0,0.055,0.17,color,0.045,10)
    k:post(-0.07,0.17,0,0.045,0.05,M.pane+0xdfeaea,0.055,10)
    k:loop(-0.005,0.12,0,0.03,0.05,0.006,M.pane+0xc9d8d8,true,7)
    for i=0,2 do k:post(0.07+i%2*0.07,0,-0.05+i*0.055,0.028,0.1,M.pane+0xdfeaea,0.033,8) end
end

function Buffet.plates(k)
    for i=0,6 do k:post(0,i*0.013,0,0.07,0.012,M.lacquer+0xe8e2d3,0.115,12) end
end

function Buffet.cake(k)
    k:post(0,0,0,0.06,0.02,M.lacquer+0xe8e2d3,0.03,10)
    k:post(0,0.02,0,0.014,0.08,M.lacquer+0xe8e2d3,0.014,8)
    k:post(0,0.1,0,0.14,0.01,M.lacquer+0xe8e2d3,0.14,14)
    k:post(0,0.11,0,0.11,0.06,M.soil+0x8f5a2c,0.1,12)
    k:post(0,0.17,0,0.1,0.008,0xefe3cb,0.095,12)
end

return Buffet
