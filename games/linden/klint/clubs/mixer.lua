local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local black,knob = M.iron+0x1c1c25,M.lacquer+0x2a2a32

-- Five channels face the operator. Controls sit on the rounded case, with a bright line on each knob.
return function(k,w,body,cap,lamp)
    k:bevel(0,0.043,0,w,0.086,0.426,body,0.016,0.009,true)
    if k.detail>0 then return end
    for i=-2,2 do
        local x = i*w*0.18
        local z = -0.128+i%3*0.048
        Paint.sheet(k,x,0.087,-0.08,0.012,0.181,black)
        k:bevel(x,0.098,z,0.055,0.023,0.027,cap,0.006)
        Paint.sheet(k,x,0.11,z,0.046,0.003,black)
        k:post(x,0.086,0.079,0.021,0.032,knob,0.019,10)
        Paint.sheet(k,x,0.119,0.079,0.004,0.028,cap,-31+13*i)
        Paint.sheet(k,x,0.088,0.155,0.015,0.033,i==1 and black or lamp)
    end
end
