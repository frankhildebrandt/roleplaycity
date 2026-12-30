local Seating = {}
local iron, zinc = 0x264445, 0x99978c
local oak = {0x956035,0xad7549,0x9d6339,0xb17a4f,0xa06842}

-- The boards leave a drainage gap. Keep the top plane shared with loose items on the quay.
local function boards(k,width)
    if k.detail>1 then
        k:box(0,0.469,0,width,0.047,0.535,oak[3])
        k:box(0,0.742,0.285,width,0.41,0.048,oak[3])
        return
    end
    for i=-2,2 do
        k:bevel(0,0.469,i*0.109,width,0.047,0.099,oak[i+3],0.007)
    end
    for i=0,3 do
        local y,z = 0.586+i*0.104,0.25+i*0.021
        local color = oak[5-i]
        k:bevel(0,y,z,width,0.093,0.038,color,0.007)
        if k.detail==0 then
            for j=-2,2 do
                local x = j*0.37 + (i*3+j)%5*0.046
                local v = y+0.013*((i+j*3)%5-2)
                k:tri(x-0.31,v,z-0.02,x,v+0.006,z-0.02,x+0.267,v+0.002,z-0.02,color-0x160e09)
            end
        end
    end
end

local function trestle(k,x)
    k:box(x,0.415,0.018,0.063,0.062,0.556,iron)
    k:rod(x,0.407,0.258,x,0.927,0.351,0.026,iron,6)
    for s=-1,1,2 do
        local z = s*0.218
        k:rod(x,0.018,z,x,0.414,s*0.126,0.036,iron,6)
        k:box(x,0.014,z,0.119,0.028,0.108,iron)
        if k.detail==0 then
            k:rod(x,0.156,s*0.187,x,0.394,0,0.016,iron,6)
            k:rod(x,0.415,0.018+s*0.274,x,0.415,0.018+s*0.282,0.011,zinc,6)
        end
    end
    if k.detail==0 then
        for i=0,3 do
            local y,z = 0.586+i*0.104,0.25+i*0.021
            k:rod(x,y,z-0.017,x,y,z-0.023,0.01,zinc,6)
        end
    end
end

-- Local front faces -Z. The stop has one more frame under the long span.
function Seating.bench(k,stop)
    local width = stop and 3.19 or 2.56
    boards(k,width)
    for s=-1,1,2 do
        if k.detail>1 then
            k:box(s,0.223,0,0.085,0.446,0.46,iron)
            k:box(s,0.649,0.307,0.062,0.563,0.061,iron)
        else
            trestle(k,s*(stop and 1.39 or 1))
        end
    end
    if k.detail>1 then return end
    k:box(0,0.389,0,width-0.26,0.069,0.054,iron)
    if stop then
        trestle(k,0)
        for i=-2,2 do
            local x = i*0.76
            k:box(x,0.416,0,0.04,0.054,0.458,iron)
            k:rod(x,0.411,-0.202,x,0.68,-0.172,0.019,zinc,8)
            k:rod(x,0.68,-0.172,x,0.68,0.22,0.019,zinc,8)
            k:bevel(x,0.7,0.013,0.055,0.035,0.421,iron,0.012)
        end
    end
end

-- Offset the scissor legs so they meet at a pin instead of intersecting.
function Seating.folding(k,color)
    if k.detail>0 then
        k:box(0,0.45,0,0.474,0.04,0.432,color)
        k:box(0,0.751,0.232,0.474,0.19,0.031,color)
    else
        for i=-2,2 do k:bevel(0,0.456,i*0.088,0.474,0.028,0.08,color,0.005) end
        for i=0,1 do k:bevel(0,0.7+i*0.104,0.225+i*0.014,0.474,0.089,0.026,color,0.006) end
    end
    local sides = k.detail==0 and 6 or 4
    for s=-1,1,2 do
        local x,u = s*0.205,s*0.175
        k:rod(x,0.013,-0.216,x,0.425,0.19,0.015,iron,sides)
        k:rod(u,0.013,0.216,u,0.425,-0.19,0.015,iron,sides)
        k:rod(x,0.416,0.19,x,0.831,0.258,0.015,iron,sides)
        k:box(x,0.427,0,0.031,0.03,0.435,iron)
        if k.detail==0 then
            k:rod(s*0.158,0.232,0,s*0.228,0.232,0,0.013,zinc,8)
            k:rod(-0.219,0.425,s*0.19,0.219,0.425,s*0.19,0.014,iron,6)
            local span = s<0 and 0.205 or 0.175
            k:rod(-span,0.107,s*0.123,span,0.107,s*0.123,0.01,iron,6)
        end
    end
end

return Seating
