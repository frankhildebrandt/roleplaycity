local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local Quays = require("games.linden.klint.quays")
local Quayside = require("games.linden.klint.wharf.quayside")
local Railing = require("games.linden.klint.wharf.railing")
local Goods = require("games.linden.klint.waterfront.goods")
local Fittings = {line=-0.6}
local yellow, chain = M.iron+0xb98a2c, M.iron+0x8d7336
local steel, rubber, link = M.iron+0x5f4a3c, M.wear+0x25282a, M.iron+0x4a403a
local bay, sag, face = 2.4, 0.13, -1.09

function Fittings.railing(k,p)
    Railing.draw(k:at(0,Quays.top,Fittings.line),p.w)
end

-- The chain hangs through in three straight pieces, from afar in one.
local function hang(k,x,u,y,z)
    local n = k.detail == 0 and 3 or 1
    local a,b = x,y
    for i = 1,n do
        local t = i/n
        local v = y-sag*(1-(2*t-1)^2)
        k:rod(a,b,z,x+(u-x)*t,v,z,0.018,chain,3)
        a,b = x+(u-x)*t,v
    end
end

-- Yellow posts with two chains, as along the old dry docks.
function Fittings.chain(k,p)
    local n = math.max(1,math.floor(p.w/bay+0.5))
    local z = Fittings.line
    for i = 0,n-1 do
        local x = (i+0.5)*p.w/n-p.w/2
        k:box(x,Quays.top+0.5,z,0.075,1,0.075,yellow)
        if k.detail == 0 then k:box(x,Quays.top+0.012,z,0.2,0.024,0.2,steel) end
    end
    if k.detail > 1 then
        k:box(0,Quays.top+0.84,z,p.w,0.03,0.03,chain)
        return
    end
    for _,y in ipairs({0.94,0.52}) do
        for i = 0,n-2 do
            hang(k,(i+0.5)*p.w/n-p.w/2,(i+1.5)*p.w/n-p.w/2,Quays.top+y,z)
        end
        for s = -1,1,2 do
            local x = s*(p.w/2-p.w/n/2)
            k:rod(x,Quays.top+y,z,s*p.w/2,Quays.top+y-sag,z,0.018,chain,3)
        end
    end
end

-- An old lorry tyre on two chains keeps the hulls off the piles.
local function tyre(k,x,y)
    if k.detail > 0 then
        k:rod(x,y,face+0.08,x,y,face-0.14,0.46,rubber,8)
        return
    end
    k:loop(x,y,face,0.36,0.36,0.13,rubber,true,12)
    for s = -1,1,2 do k:rod(x+s*0.16,y+0.36,face,x+s*0.34,Quays.top-0.1,-0.84,0.02,link,3) end
end

function Fittings.berth(k,p)
    local m = p.moorage
    if k.detail < 2 and m.working then k:box(0,Quays.top-0.055,-0.82,p.w,0.13,0.05,steel) end
    if m.bollard then
        local post = k:at(0,Quays.top,Fittings.line)
        Quayside.bollard(post,m.seed)
        if m.seed%3 == 0 then Quayside.hawser(post) end
    end
    if m.tyres then
        for s = -1,1,2 do tyre(k,s*p.w/6,-1.5-m.seed%4*0.09-(s+1)*0.06) end
    end
    if m.good then m.good.draw(k:at(0,0.016,Goods.line,m.seed%5-2),m.seed) end
end

return Fittings
