local M = require("games.linden.scenery.materials")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local rubber,tread,dusty,groove,steel,rim,shade,cap = 1,2,3,4,5,6,7,8
local colors = {
    [rubber]=0x222325, [tread]=0x2c2c2b, [dusty]=0x3d3a35, [groove]=0x131415,
    [steel]=M.iron+0xa09d92, [rim]=M.iron+0xb0ab9c, [shade]=M.iron+0x6d6b64, [cap]=0x4b4e4d,
}
-- The slabs of the airfield lie at this height. Every tread meets them with one flat facet.
local Wheel = {ground=0.021,radius=0.51}
Wheel.hub = Wheel.ground+Wheel.radius
local outer = 1.262

-- Depth from the middle in metres, radius as a share of the wheel, and the colour of the strip up to there.
local steering = {
    {-0.1,0},{-0.17,0.84,groove},{-0.125,1,rubber},{0.125,1,tread},{0.16,0.95,rubber},{0.17,0.86,dusty},{0.15,0.665,rubber},
    {0.138,0.63,steel},{0.07,0.55,shade},{0.108,0.31,rim},{0.165,0.24,steel},{0.17,0,cap},
}
-- Twin tyres share a deep dish, with the axle flange in front of it.
local driven = {
    {-0.15,0},{-0.25,0.86,groove},{-0.21,1,rubber},{-0.045,1,tread},{0,0.86,groove},{0.045,1,groove},{0.21,1,tread},{0.24,0.95,rubber},
    {0.25,0.86,dusty},{0.23,0.665,rubber},{0.218,0.63,steel},{0.06,0.55,shade},{0.03,0.33,rim},{0.155,0.24,steel},{0.165,0,cap},
}
local plain = {{-0.8,0},{-1,1,rubber},{0.74,1,tread},{1,0.86,rubber},{0.93,0.65,dusty},{0.35,0.54,shade},{0.6,0,rim}}
local far = {{-0.9,0},{-1,1,rubber},{1,1,rubber},{1,0.62,rubber},{0.6,0,rim}}

-- Ten pointed nut covers hold the disc, each made of three faces.
local function nuts(f,depth,color)
    for i=1,10 do
        local a = 2*math.pi*i/10
        local x,y = 0.215*math.cos(a),0.215*math.sin(a)
        for j=1,3 do
            local u,v = a+j*2*math.pi/3,a+(j+1)*2*math.pi/3
            f:tri(x+0.024*math.cos(u),y+0.024*math.sin(u),depth-0.02, x+0.024*math.cos(v),y+0.024*math.sin(v),depth-0.02,
                x,y,depth+0.04,color)
        end
    end
end

local function section(shape,scale,palette)
    local profile = {}
    for i,p in ipairs(shape) do profile[i] = {p[1]*scale,p[2]*Wheel.radius,palette[p[3]]} end
    return profile
end

local function wheel(half,shape,depth)
    local function draw(f,palette)
        if f.detail>1 then return Surface.turn(f,0,0,0,section(far,half,palette),7) end
        Surface.turn(f,0,0,0,section(shape,1,palette),18)
        nuts(f,depth,palette[steel])
    end
    return {half=half,plain=section(plain,half,colors),place=Parts.form(draw)}
end
local front,rear = wheel(0.17,steering,0.09),wheel(0.25,driven,0.045)

-- Nine sides put the tread exactly on the 40 degree smoothing limit. Keep
-- these joins in the final frame, where rounding decides which normals blend.
function Wheel.axle(k,z,twin)
    local tyre = twin and rear or front
    for side=-1,1,2 do
        local f = k:at(side*(outer-tyre.half),Wheel.hub,z,side*90)
        if k.detail==1 then Surface.turn(f,0,0,0,tyre.plain,9) else tyre.place(f,colors) end
    end
    if k.detail<2 then k:rod(-0.8,Wheel.hub,z,0.8,Wheel.hub,z,0.07,M.iron+0x2b2f30,k.detail==0 and 6 or 3) end
end

return Wheel
