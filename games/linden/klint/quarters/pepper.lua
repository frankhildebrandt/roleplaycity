local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local skin,stem = M.wear+0xb3361c,M.leaves+0x58632d

-- The two broadest sections flatten on the shelf. The drying tip curls away from it.
local sections = {
    {-0.108,0.036,-0.012,0,0}, {-0.085,0.034,-0.009,0.034,0.037},
    {-0.033,0.036,0.009,0.036,0.041}, {0.037,0.026,0.017,0.026,0.027},
    {0.091,0.017,0.004,0.013,0.014}, {0.128,0.023,-0.028,0,0},
}

return function(k)
    local start = k.g.smooth and k.g:triangles()
    for i=2,#sections do
        local a,b = sections[i-1],sections[i]
        local u,v = 1,0
        for j=1,8 do
            local c,s = math.cos(j*math.pi/4),math.sin(j*math.pi/4)
            local y0,z0 = a[2]+a[4]*u,a[3]+a[5]*v
            local y1,z1 = b[2]+b[4]*c,b[3]+b[5]*s
            if a[4]>0 then k:tri(a[1],y0,z0, a[1],a[2]+a[4]*c,a[3]+a[5]*s, b[1],y1,z1,skin) end
            if b[4]>0 then k:tri(a[1],y0,z0, b[1],y1,z1, b[1],b[2]+b[4]*u,b[3]+b[5]*v,skin) end
            u,v = c,s
        end
    end
    if start then k.g:smooth(65,start) end
    k:tube(-0.094,0.036,-0.01,-0.146,0.049,-0.034,0.015,0.006,5,stem)
    Paint.sheet(k,0.056,0.006,0.082,0.017,0.022,0xffe7b5,28)
    Paint.sheet(k,0.094,0.006,0.065,0.021,0.016,0xffe7b5,-14)
end
