local M = require("games.linden.scenery.materials")
local Shop = {}
local glass = M.pane+0xf4f8f6

-- A continuous canopy shields the lettering. The signet occupies the left bay of the fascia.
function Shop.front(b,name,ink,serif)
    local half,trim = b.half,b.design.trim
    local width = half-1.3
    b:box(0,3.54,0,2*half,0.92,0.47,trim)
    b:box(0,3.94,0.62,2*half,0.12,1.67,trim)
    b:box(0,3.87,1.43,2*half-0.02,0.054,0.054,ink)
    b:box(0,3.14,0.24,2*half,0.058,0.075,ink)
    b:box(0,2.83,0,2.6,0.52,0.11,trim)
    b:sign(name,0,3.54,0.25,0.46,0,ink,serif)
    for s=-1,1,2 do
        local x = s*(half+1.3)/2
        b:box(x,0.19,0,width,0.38,0.31,trim)
        b:pane(x,1.73,0,width,2.7,0.047,glass)
        b:box(x,0.39,0,width,0.084,0.39,ink)
        for i=-1,1 do
            b:box(x+i*width/3,1.74,0,0.065,2.72,0.13,trim)
        end
        b:box(x,2.69,0,width,0.068,0.14,trim)
        b:box(x,3.64,-0.97,width-0.18,0.17,0.31,trim)
        b:box(x,3.53,-0.97,width-0.27,0.07,0.21,0x01ffebcc)
        b:light(x,2.89,-1.34,4.2,0xffecc8,0.98)
        for i=1,2 do
            local z = -3.2-i*3.4
            b:box(s*3.86,3.93,z,3.42,0.12,0.23,0x01fff3dd)
            b:light(s*3.86,3.1,z,6,0xfff1de,0.91)
        end
    end
    b:light(0,2.8,2.55-b.depth,4.4,0xffe6bd,0.84)
end

function Shop.pendant(k,x,z,y,color)
    k:post(x,y,z,0.016,4-y,color)
    k:post(x,y-0.26,z,0.326,0.29,color,0.064,12)
    k:post(x,y-0.28,z,0.298,0.023,0x01ffebbb,nil,12)
end

return Shop
