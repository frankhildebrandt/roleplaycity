-- Lines that give large plain fields of a facade their scale: battens on timber and the joints of cast concrete.
local M = require("games.linden.scenery.materials")
local Cladding = {}
local grain = M.wear+0x3e2b21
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

local function strip(k,x,y,z,w,h,color)
    k:tri(x-w/2,y-h/2,z, x+w/2,y-h/2,z, x+w/2,y+h/2,z, color)
    k:tri(x-w/2,y-h/2,z, x+w/2,y+h/2,z, x-w/2,y+h/2,z, color)
end

-- Large stone slabs in running bond on a wall that faces +Z.
function Cladding.bond(k,x,y,z,w,h,color)
    if k.detail>1 then return end
    local rows,rise = spread(h,0.98)
    local count,step = spread(w,1.7)
    for i=0,rows-1 do
        local low = y-h/2+i*rise
        if i>0 then strip(k,x,low,z,w,0.022,color) end
        for j=1,count-i%2 do
            local at = (j-(i%2==0 and 0 or 0.5))*step
            if at<w-0.2 then strip(k,x-w/2+at,low+rise/2,z,0.022,rise,color) end
        end
    end
end

-- Narrow shadows between upright slats.
function Cladding.slats(k,x,y,z,w,h,color)
    if k.detail>1 then return end
    local count,step = spread(w,0.24)
    for i=1,count-1 do strip(k,x-w/2+i*step,y,z,0.035,h,color) end
end

-- The masonry or the timber of a house continues over the three open faces of a block.
function Cladding.block(k,m,p)
    local slats = m.color==p.wood and grain or p.slats
    local lines,color = slats and Cladding.slats or p.bond and Cladding.bond,slats or p.bond
    if not lines or k.detail>1 then return end
    for i=0,3 do
        if i~=(m.x<0 and 1 or 3) then
            local side = i%2==1
            lines(k:at(m.x,0,m.z,i*90),0,(m.low+m.high)/2,(side and m.w or m.d)/2+0.006,side and m.d or m.w,m.high-m.low-0.02,color)
        end
    end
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
