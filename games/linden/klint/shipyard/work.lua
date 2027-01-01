-- What the yard is working on. Every piece knows its footprint, so drawing and collision agree.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Goods = require("games.linden.klint.waterfront.goods")
local Section = require("games.linden.klint.shipyard.section")
local Stock = require("games.linden.klint.shipyard.stock")
local Gas = require("games.linden.klint.shipyard.gas")
local Hut = require("games.linden.klint.shipyard.hut")
local Mast = require("games.linden.klint.freight.mast")
local Work = {}
local ragged = {1,0.7,1.2,0.8,1.1,0.6,0.9,1.3}
local reel, pallets, blocks = Goods[2], Goods[3], Goods[6]
-- Piece, X and Z inside the lot, turn in degrees.
local pieces = {
    slip = {
        {Hut,-1,-37.9,180}, {Gas,4.6,-37.6,0}, {blocks,-6.6,-37.6,4}, {Stock,-4.2,38.4,0}, {reel,3.6,38.2,90},
    },
    cranes = {
        {Section,-2.4,0,0}, {Section,1.6,-33.6,90}, {Stock,5.4,0.4,90}, {Stock,-3.6,32.6,0}, {Stock,4,33.4,0},
        {Gas,-7.4,-0.6,90}, {pallets,-5,-33,90}, {blocks,-6.6,36,0},
    },
}
local masts = {slip={{11.4,-39.3,-1},{11.4,39.3,-1}}}

function Work.populate(cell,p)
    for _,item in ipairs(pieces[p.kind] or {}) do
        local piece,x,z,turn = unpack(item)
        local a = math.rad(turn)
        cell.solids[#cell.solids+1] = {
            x=p.x+x,z=p.z+z,w=piece.w,d=piece.d,h=piece.h,cos=math.cos(a),sin=math.sin(a),
        }
    end
    for _,m in ipairs(masts[p.kind] or {}) do Mast.populate(cell,p.x+m[1],p.z+m[2]) end
end

function Work.lights(renderer,p,power)
    for _,m in ipairs(masts[p.kind] or {}) do Mast.light(renderer,p.x+m[1],p.z+m[2],m[3],power) end
end

-- Primer drifts off the hull and settles beside the keel blocks.
local function overspray(k)
    for i = -5,5 do
        local side = i%2*2-1
        Paint.spot(k,side*(5.6+i%3*0.5),0.03,i*5.6,1.3+i%4*0.3,2.2+i%3*0.6,M.concrete+(i%3 == 0 and 0x6e4b41 or 0x584c43),
                   ragged,M.concrete+0x625e56)
    end
end

function Work.draw(k,p)
    for i,item in ipairs(pieces[p.kind] or {}) do
        local piece,x,z,turn = unpack(item)
        piece.draw(k:at(x,0.03,z,turn),i)
    end
    if p.kind == "slip" and k.detail == 0 then overspray(k) end
    for _,m in ipairs(masts[p.kind] or {}) do Mast.draw(k,unpack(m)) end
end

return Work
