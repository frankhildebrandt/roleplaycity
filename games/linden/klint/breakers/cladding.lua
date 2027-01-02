-- Lines that give large plain fields of a facade their scale: battens on timber and the joints of cast concrete.
local M = require("games.linden.scenery.materials")
local Cladding = {}
local joint,width = M.wear+0x62605b,0.065

local function spread(span,pitch)
    local count = math.max(1,math.floor(span/pitch+0.5))
    return count,span/count
end

-- Upright battens on a timber field that faces +Z.
function Cladding.battens(k,x,y,z,w,h,color)
    if k.detail>1 then return end
    local count,step = spread(w,0.32)
    for i=1,count-1 do k:box(x-w/2+i*step,y,z+0.02,0.055,h,0.04,color) end
end

-- Joints around all four sides of a block, one storey high and as wide as the boards it was cast in.
function Cladding.formwork(k,m)
    if k.detail>1 then return end
    local low,high = m.low,m.high
    local rows,rise = spread(high-low,1.7)
    for i=1,rows-1 do k:box(m.x,low+i*rise,m.z,m.w+0.06,width,m.d+0.06,joint) end
    for _,side in ipairs({{m.w,m.d,0},{m.d,m.w,90}}) do
        local own = k:at(m.x,0,m.z,side[3])
        local count,step = spread(side[1],2.5)
        for i=1,count-1 do own:box(i*step-side[1]/2,(low+high)/2,0,width,high-low-0.02,side[2]+0.06,joint) end
    end
end

return Cladding
