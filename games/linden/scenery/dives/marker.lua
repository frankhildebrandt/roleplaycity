local Marker = {}
local orange, white, iron = 0xf44321, 0xfff8d7, 0x213c49

-- A high-visibility barrel, a white diagonal diver flag and an all-round lantern.
function Marker.buoy()
    local g = Geometry.new()
    local function band(y,h,r,tip,color)
        g:tube(0,y,0, 0,y+h,0, r,tip,14,color)
    end
    band(-2.39,2,0.023,0.023,0xffc15c)
    band(-0.49,0.32,0.18,0.48,iron)
    band(-0.18,0.39,0.48,0.48,orange)
    band(0.21,0.1,0.48,0.47,white)
    band(0.31,0.23,0.47,0.28,orange)
    band(0.54,0.12,0.28,0.22,iron)
    band(0.66,1.37,0.042,0.038,iron)
    band(2.03,0.05,0.096,0.096,iron)
    band(2.08,0.18,0.077,0.077,0x01ffdb76)
    band(2.26,0.048,0.096,0.045,iron)
    g:box(0.48,1.57,0, 0.92,0.62,0.024, orange)
    g:box(0.48,1.57,0, 1.015,0.122,0.033, white,0,0,-0.56)
    g:upload()
    return g
end

function Marker.bubbles()
    local g = Geometry.new()
    for i=1,10 do
        local x,y,z = 0.12*math.sin(13*i), 0.056*i, 0.09*math.cos(17*i)
        local r = 0.013 + 0.017*(i%4)/3
        g:oval(x,y,z,r,r*0.88,r,6,0x68b6bc)
        g:oval(x+r*0.22,y+r*0.71,z,r*0.65,r*0.28,r*0.61,5,0x01d5faff)
    end
    g:upload()
    return g
end

function Marker.wake()
    local g = Geometry.new()
    for i=1,21 do
        local x,z = 0.1*math.sin(i*12.23), i*0.043-0.32
        local r = 0.012+0.023*(i%4)/3
        g:oval(x,0.027*math.cos(11*i),z,r,0.014,r*1.72,5,i%3==0 and 0xa2d9ce or 0xe9f9e3)
    end
    g:upload()
    return g
end

return Marker
