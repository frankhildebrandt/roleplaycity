local steel,teal,beech = 0x9aa09d,0x125359,0xcfa46c

-- Rungs for stretching, twelve between two uprights.
local function rungs(k)
    for s=-1,1,2 do k:box(s*0.46,1.25,0.07,0.04,2.5,0.14,beech) end
    for i=1,13 do k:rod(-0.45,0.14+i*0.17,0.11,0.45,0.14+i*0.17,0.11,0.02,beech,7) end
end

-- Exercise balls on a floor rack with bands over the rail.
local function balls(k)
    for s=-1,1,2 do k:rod(-1.1,0.12,0.14+s*0.13+0.13,1.1,0.12,0.14+s*0.13+0.13,0.02,steel,6) end
    for i=-1,1 do k:ball(i*0.68,0.42,0.33,0.31,({0x3a7f95,0xc8683f,0x7e9a54})[i+2]) end
    k:rod(-0.9,1.35,0.05,0.9,1.35,0.05,0.015,steel,6)
    for i=0,4 do k:box(-0.7+i*0.34,1.08,0.07,0.07,0.54-i%3*0.08,0.012,({0xc9473e,0x3a7f95,0xd9b347})[i%3+1]) end
end

-- Training stairs with a rail on both sides.
local function steps(k)
    for i=1,3 do k:box(-0.9+i*0.3,i*0.08,0,0.3,i*0.16,0.74,beech) k:box(0.9-i*0.3+0.3,i*0.08,0,0.3,i*0.16,0.74,beech) end
    for s=-1,1,2 do
        for _,x in ipairs({-0.6,0.9}) do k:rod(x,0,s*0.38,x,1.1,s*0.38,0.018,steel,6) end
        k:rod(-0.6,1.1,s*0.38,0.9,1.1,s*0.38,0.022,steel,8)
    end
end

return function(b,x,z,wall)
    for s=-1,1,2 do
        local u = x+s*0.55
        b:rod(u,1,z-2.65,u,1,z+2.65,0.03,beech,8)
        b:solid(u,0.5,z,0.1,1,5.3)
        for i=-1,1 do
            b:rod(u,0,z+i*2.46,u,0.98,z+i*2.46,0.026,steel,8)
            b:box(u,0.01,z+i*2.46,0.22,0.02,0.3,teal)
        end
        b:box(x+s*2.4,0.02,z,1.5,0.03,4.6,0x588f94)
        b:prop("polizei_umkleidebank",x+s*3.93,z,90)
    end
    b:box(x,0.012,z,0.82,0.014,5.1,0x46565a)
    for i=-1,0 do wall:part(rungs,-2.9+i*0.96) end
    wall:part(balls,2.9)
    wall:block(2.9,0.33,2.1,0.75,0.64)
    b:part(steps,x-2.4,0,z+3.9,0)
    b:solid(x-2.25,0.55,z+3.9,1.9,1.1,0.8)
end
