local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local steel, plate, rail = M.iron+0x565c59, M.iron+0x4a4f4c, M.iron+0xba7926
local tin, drum, rust = M.iron+0xa19b88, M.iron+0x35566b, M.iron+0x813e2e
local Loading = {w=1.5, d=4, h=3.1}
local slab = M.concrete+0x66635e
local pool = {0.9,1.2,0.7,1.1,1,0.6,1.3,0.8}
local drums = {{0,2.7},{0.64,2.75},{0.06,3.36},{-0.6,3.1}}

function Loading.populate(cell,x,z)
    cell.solids[#cell.solids+1] = {x=x,z=z,w=Loading.w,d=Loading.d,h=Loading.h+1.1}
    cell.solids[#cell.solids+1] = {x=x,z=z+3.04,w=1.9,d=1.5,h=0.95}
end

-- The arm folds over the lane. Its drop pipe hangs well above every cab.
local function arm(k)
    k:post(0.4,Loading.h,0.5,0.11,1.7,tin,0.11,10)
    k:rod(0.4,4.7,0.5,2.2,5.1,-0.3,0.1,tin,k.detail == 0 and 10 or 6)
    k:rod(2.2,5.1,-0.3,2.2,4.4,-0.3,0.09,rust,k.detail == 0 and 10 or 6)
    k:rod(0.4,4.7,0.5,-0.3,4.45,0.8,0.16,rail,6)
end

local function barrels(k)
    for _,p in ipairs(drums) do
        local x,z = p[1],p[2]
        k:post(x,0.05,z,0.29,0.88,drum,0.29,k.detail == 0 and 14 or 7)
        if k.detail == 0 then
            for i = 0,2 do k:post(x,0.05+i*0.43,z,0.302,0.03,steel,0.302,14) end
        end
    end
end

-- Tank lorries fill up at this platform. Local +X faces the lane.
function Loading.draw(k)
    local w,d,h = Loading.w/2,Loading.d/2,Loading.h
    k:box(0,h,0,Loading.w,0.1,Loading.d,plate)
    for s = -1,1,2 do
        for t = -1,1,2 do k:box(s*(w-0.08),h/2,t*(d-0.08),0.13,h,0.13,steel) end
    end
    barrels(k)
    if k.detail > 2 then return end
    arm(k)
    for i = 1,2 do
        local y = h+i*0.5
        k:rod(-w,y,-d,-w,y,d,0.027,rail,4)
        for t = -1,1,2 do k:rod(-w,y,t*d,w,y,t*d,0.027,rail,4) end
    end
    if k.detail > 1 then return end
    for s = -1,1,2 do
        for t = -1,1,2 do k:post(s*w,h,t*d,0.03,1.02,rail,0.03,4) end
        k:rod(s*0.24,0,-d-0.12,s*0.24,h+1,-d-0.12,0.03,rail,4)
        k:rod(s*(w-0.08),0.2,-d+0.1,s*(w-0.08),h-0.2,d-0.1,0.035,steel,4)
    end
    if k.detail > 0 then return end
    for y = 0.3,h,0.3 do k:rod(-0.24,y,-d-0.12,0.24,y,-d-0.12,0.018,steel,4) end
    Paint.spot(k,1.9,0.034,0.2,1.3,0.9,M.concrete+0x3a3632,pool,slab)
    Paint.spot(k,-0.2,0.034,3.2,1.2,1,M.concrete+0x453d35,pool,slab)
end

return Loading
