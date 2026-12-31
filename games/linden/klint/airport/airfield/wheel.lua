local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Surface = require("games.linden.klint.airport.airfield.surface")
local rubber,tread,dusty,groove = 0x222325,0x2c2c2b,0x3d3a35,0x131415
local steel,rim,shade,cap = M.iron+0xa09d92,M.iron+0xb9b4a4,M.iron+0x7a7870,0x4b4e4d
local Wheel = {ground=0.021}

-- Depth, radius and colour as shares of the wheel's width and radius, from the hidden shoulder to the hub cap.
local tyre = {
    {-0.3,0},{-0.47,0.76,groove},{-0.36,1,rubber},{-0.07,1,tread},{-0.04,0.958,groove},{0.04,0.958,groove},
    {0.07,1,groove},{0.36,1,tread},{0.47,0.93,rubber},{0.5,0.82,dusty},{0.45,0.665,rubber},{0.39,0.635,steel},
    {0.34,0.58,rim},{0.12,0.5,shade},{0.1,0.31,rim},{0.33,0.25,steel},{0.38,0.17,cap},{0.4,0,cap},
}
-- The small cart wheels have a smooth tread and a flat pressed disc.
local small = {
    {-0.3,0},{-0.47,0.76,groove},{-0.36,1,rubber},{0.36,1,tread},{0.48,0.92,rubber},{0.5,0.8,dusty},
    {0.42,0.64,rubber},{0.36,0.57,steel},{0.12,0.49,shade},{0.12,0.3,rim},{0.36,0.24,steel},{0.4,0,cap},
}
local simple = {
    {-0.36,0},{-0.36,1,rubber},{0.36,1,tread},{0.5,0.82,dusty},{0.4,0.635,rubber},
    {0.12,0.5,rim},{0.33,0.25,steel},{0.38,0,cap},
}
local far = {{-0.45,0},{-0.45,1,rubber},{0.45,1,rubber},{0.45,0.62,rubber},{0.3,0,rim}}

local colors = {rubber,tread,dusty,groove,steel,rim,shade,cap}
local slot = {}
for i,color in ipairs(colors) do slot[color] = i end
local origin = {x=0,y=0,z=0,yaw=0}

-- One tyre and rim per tug or pair of carts, kept only while drawing the train.
-- At nine sides the cart reaches the 40 degree smoothing limit exactly. Join those
-- edges in the final frame, where rounding decides which neighbours share a normal.
function Wheel.make(k,radius,width,nuts)
    local shape,steps = far,7
    if k.detail==0 then
        if radius>0.25 then shape,steps = tyre,18 else shape,steps = small,13 end
    elseif k.detail==1 then
        shape,steps = simple,radius>0.25 and 12 or 9
    end
    local source = steps~=9 and k.g.stamp and Geometry.new()
    local profile = {}
    for i,p in ipairs(shape) do
        profile[i] = {p[1]*width,p[2]*radius,source and slot[p[3]] or p[3]}
    end
    if source then Surface.turn(Frame.new(source,origin,origin,k.detail),0,0,0,profile,steps) end

    return function(frame,x,z)
        local f = frame:at(x,Wheel.ground+radius,z,z<0 and 180 or 0)
        if source then
            f.g:stamp(source,f.x,f.y,f.z,f.yaw,colors)
        else
            Surface.turn(f,0,0,0,profile,steps)
        end
        if f.detail>0 then return end
        for i=1,nuts do
            local a = 2*math.pi*i/nuts
            local u,v = 0.4*radius*math.cos(a),0.4*radius*math.sin(a)
            f:rod(u,v,0.09*width,u,v,0.24*width,0.045*radius,steel,4)
        end
    end
end

return Wheel
