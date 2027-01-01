local Safety = {}
local red,white,steel = 0xb3322a,0xeceae2,0xa5aaa6

-- A recessed cabinet keeps the extinguisher behind a break-glass front.
function Safety.cabinet(k)
    k:box(0,1.14,0.02,0.34,0.76,0.04,white)
    k:box(0,1.14,0.042,0.28,0.7,0.012,0x3b4143)
    if k.detail>0 then return k:box(0,1.06,0.06,0.13,0.46,0.06,red) end
    k:post(0,0.84,0.082,0.062,0.44,red,nil,12)
    k:post(0,1.28,0.082,0.06,0.045,red,0.022,12)
    k:box(0,1.345,0.088,0.035,0.04,0.095,0x2c3133)
    k:cord(0.009,0x2c3133,{0.02,1.34,0.1, 0.085,1.22,0.11, 0.075,0.96,0.11})
    k:box(0,1.04,0.147,0.09,0.15,0.004,white)
    for s=-1,1,2 do
        k:box(s*0.158,1.14,0.1,0.025,0.74,0.13,white)
        k:box(0,1.14+s*0.365,0.1,0.34,0.025,0.13,white)
    end
    k:box(0.12,1.14,0.168,0.02,0.11,0.014,steel)
end

function Safety.callPoint(k)
    k:box(0,1.18,0.022,0.12,0.15,0.044,red)
    if k.detail>0 then return end
    k:box(0,1.165,0.048,0.085,0.04,0.012,white)
    k:box(0,1.215,0.046,0.07,0.012,0.004,white)
end

-- The red letters stand over doors that lead out of the public area.
function Safety.exit(b,x,y,z,yaw)
    local a = math.rad(yaw)
    b:box(x,y,z,0.36,0.2,0.055,white,yaw)
    b:sign("EXIT",x+math.sin(a)*0.034,y,z+math.cos(a)*0.034,0.13,yaw,0xe0322a)
end

-- Dispenser of three glove sizes above a sharps bin.
function Safety.gloves(k)
    k:box(0,1.52,0.05,0.27,0.4,0.1,0x9ba3a1)
    for i=0,2 do
        k:box(0,1.39+i*0.13,0.052,0.25,0.115,0.108,({0x4d83a8,0x7c6aa2,0x4f9a8c})[i+1])
        if k.detail==0 then k:box(0,1.39+i*0.13,0.108,0.12,0.035,0.006,0xdfe5e6) end
    end
    k:box(0,1.02,0.07,0.21,0.27,0.14,0xc0382d)
    if k.detail==0 then
        k:box(0,1.17,0.07,0.22,0.03,0.15,0xe6e1d3)
        k:box(0,1.02,0.143,0.13,0.1,0.004,0xe3b53c)
    end
end

return Safety
