local black, steel, alloy = 0x232e33, 0x46525a, 0xa2adb1

local function cylinders(g)
    for s = -1, 1, 2 do
        local x = s*0.079
        g:tube(x,0.372,-0.084, x,0.644,-0.19, 0.094,0.096,8,black)
        for i = 1, 6 do
            g:box(x, 0.444+i*0.028, -0.114-i*0.011, 0.155, 0.012, 0.183, 0x76848a, 0, -0.37)
        end
        g:box(x, 0.641, -0.191, 0.16, 0.056, 0.185, steel, 0, -0.37)
        g:tube(x,0.59,-0.253, x,0.416,-0.342, 0.026,0.025,8,0xb18a63)
        g:tube(x,0.426,-0.34, x,0.243,-0.3, 0.025,0.025,8,0xa27d5c)
        g:tube(x,0.248,-0.303, x,0.176,-0.16, 0.025,0.026,8,alloy)
        g:oval(x,0.421,-0.341, 0.026,0.026,0.026,8,0xb18a63)
        g:oval(x,0.245,-0.302, 0.026,0.026,0.026,8,0xa27d5c)
    end
end

local function covers(g, accent)
    for s = -1, 1, 2 do
        g:tube(s*0.158,0.359,-0.012, s*0.184,0.359,-0.012, 0.134,0.113,16,steel)
        g:tube(s*0.18,0.359,-0.012, s*0.195,0.359,-0.012, 0.085,0.079,16,0x29343a)
        g:tube(s*0.194,0.359,-0.012, s*0.199,0.359,-0.012, 0.039,0.036,12,accent)
        for i = 1, 6 do
            local a = i*math.pi/3
            local y, z = 0.359+0.098*math.cos(a), -0.012+0.098*math.sin(a)
            g:tube(s*0.182,y,z, s*0.19,y,z, 0.008,0.007,6,alloy)
        end
    end
end

-- Merge both headers below the crankcase and lead the silencer up the left side.
local function exhaust(g)
    g:tube(0,0.181,-0.174, -0.11,0.177,0.199, 0.083,0.046,8,steel)
    g:tube(-0.109,0.178,0.193, -0.197,0.263,0.427, 0.039,0.041,8,alloy)
    g:tube(-0.193,0.259,0.415, -0.215,0.447,0.833, 0.054,0.086,10,black)
    g:tube(-0.197,0.284,0.469, -0.213,0.431,0.791, 0.064,0.088,10,alloy)
    g:tube(-0.215,0.443,0.825, -0.216,0.464,0.868, 0.048,0.046,10,steel)
    g:tube(-0.216,0.463,0.867, -0.217,0.466,0.873, 0.036,0.036,10,0x141d20)
end

return function(g, level, accent, bare)
    g:tube(-0.162,0.362,-0.015, 0.162,0.362,-0.015, 0.152,0.152,level == 0 and 16 or 8,black)
    if level ~= 0 then
        g:box(0, 0.537, -0.143, 0.296, 0.277, 0.2, steel, 0, -0.37)
        if level == 1 then
            g:tube(-0.181,0.222,0.321, -0.215,0.447,0.833, 0.05,0.084,6,alloy)
        end
        return
    end
    cylinders(g)
    covers(g, accent)
    if not bare then exhaust(g) end
end
