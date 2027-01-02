local steel,dark,grey = 0x7d878a,0x252b2f,0xb5bab6
local green = 0x016affbb

-- Walk-through detector. Its legs fill the colliders on both sides of the lane.
local function portal(k)
    for s=-1,1,2 do
        k:box(s*1.58,1.27,0,0.24,2.54,0.84,grey)
        k:box(s*1.58,0.08,0,0.27,0.16,0.9,dark)
        for i=0,5 do k:box(s*1.452,0.42+i*0.36,0,0.016,0.3,0.62,0x8f999b) end
        k:box(s*1.58,1.9,0.43,0.07,0.9,0.02,dark)
        for i=0,7 do k:box(s*1.58,1.54+i*0.1,0.444,0.04,0.06,0.006,i<5 and green or 0x3c4a46) end
    end
    k:box(0,2.63,0,3.42,0.25,0.84,grey)
    k:box(0,2.63,0.426,0.9,0.16,0.014,dark)
    k:box(0,2.63,0.436,0.5,0.05,0.006,green)
end

-- X-ray tunnel between two roller tables. Trays wait at the front and a bag is on its way in.
local function scanner(k)
    for s=-1,1,2 do
        for t=-1,1,2 do k:box(s*1.85,0.34,t*0.42,0.06,0.68,0.06,steel) end
        k:box(s*1.36,0.7,0.47,1.2,0.12,0.05,steel)
        k:box(s*1.36,0.7,-0.47,1.2,0.12,0.05,steel)
        for i=0,7 do k:rod(s*(0.85+i*0.15),0.72,-0.44,s*(0.85+i*0.15),0.72,0.44,0.035,0xc3c8c6,8) end
        for i=-3,3 do k:box(s*0.765,0.98,i*0.1,0.008,0.46,0.09,0x1a1d1f) end
    end
    k:box(0,0.38,0,1.5,0.76,1.02,0x59666b)
    k:box(0,0.75,0,1.51,0.03,0.8,dark)
    for s=-1,1,2 do k:box(0,0.995,s*0.45,1.5,0.47,0.12,grey) end
    k:box(0,1.3,0,1.5,0.14,1.02,grey)
    k:box(0,1.385,0,0.3,0.03,0.1,0x01ffb44d)
    k:box(-1.25,0.84,0,0.42,0.2,0.32,0x6d4a36)
    k:rod(-1.34,0.96,0,-1.16,0.96,0,0.018,dark,6)
    for i=0,3 do k:box(1.5,0.78+i*0.045,0.02*(i%2),0.5,0.035,0.36,i%2==0 and 0x8f9a9c or 0x7f8a8d) end
end

return function(b,x,z)
    b:part(portal,x,0,z,0)
    for s=-1,1,2 do b:solid(x+s*1.58,1.27,z,0.26,2.54,0.89) end
    b:solid(x,2.63,z,3.42,0.25,0.89)
    b:part(scanner,x+3.83,0,z,0)
    b:solid(x+3.83,0.41,z,3.94,0.82,1.07)
    b:solid(x+3.83,1.1,z,1.5,0.56,1.02)
end
