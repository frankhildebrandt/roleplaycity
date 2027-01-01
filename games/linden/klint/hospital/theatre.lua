local ceramic,dark,steel = 0xe6e9df,0x2d3639,0xa3aaa8

-- The anaesthetist's machine with vaporisers, bag and two displays.
local function anaesthesia(k)
    k:box(0,0.5,0,0.66,0.74,0.58,ceramic)
    for s=-1,1,2 do for t=-1,1,2 do k:ball(s*0.27,0.065,t*0.22,0.065,dark) end end
    k:box(0,0.885,0.04,0.74,0.035,0.68,steel)
    k:box(0,1.18,-0.16,0.66,0.56,0.24,ceramic)
    for s=-1,1,2 do
        k:box(s*0.19,1.68,-0.1,0.36,0.3,0.05,dark)
        k:box(s*0.19,1.68,-0.072,0.32,0.26,0.004,s>0 and 0x01265c49 or 0x01214b66)
        k:box(s*0.15,1.2,0.01,0.15,0.24,0.11,s>0 and 0xd2a638 or 0x7b548f)
    end
    if k.detail>0 then return end
    for i=0,2 do k:box(0,0.3+i*0.2,0.292,0.58,0.17,0.012,0xcfd6d2) k:box(0,0.35+i*0.2,0.305,0.2,0.014,0.016,steel) end
    k:cord(0.018,0x9fb7bb,{0.2,1,0.1, 0.34,0.9,0.28, 0.46,1.06,0.36, 0.42,1.3,0.3})
    k:ball(0.42,1.18,0.3,0.075,0x3f5f83,0.13)
end

-- The lamp pair hangs from one column, beside a boom for gas and power.
return function(b,x,z)
    b:box(x,0.01,z-0.8,5.75,0.012,5.7,0x7f9e98)
    b:rod(x,3.43,z,x,3.96,z,0.12,steel)
    for s=-1,1,2 do
        b:rod(x,3.53,z,x+s*0.99,2.91,z-0.78,0.05,steel,8)
        b:rod(x+s*0.99,2.95,z-0.78,x+s*0.99,2.77,z-0.78,0.51,ceramic,20)
        b:rod(x+s*0.99,2.78,z-0.78,x+s*0.99,2.6,z-0.78,0.018,ceramic,6)
        for i=0,5 do
            local a = i*math.pi/3
            local u,v = x+s*0.99+0.29*math.cos(a),z-0.78+0.29*math.sin(a)
            b:rod(u,2.77,v,u,2.72,v,0.11,0x01eeffff,10)
        end
    end
    b:light(x,2.61,z-0.78,4,0xf2ffff,1.22)
    b:rod(x-1.5,3.94,z-3.2,x-1.5,2.5,z-3.2,0.07,ceramic,10)
    b:box(x-1.5,2.16,z-3.2,0.3,0.72,0.3,ceramic)
    for i=0,2 do b:box(x-1.5,1.98+i*0.17,z-3.045,0.22,0.07,0.012,({0x3f7c4c,0xe3c44c,0x2f5c8f})[i+1]) end
    b:part(anaesthesia,x-1.32,0,z-3.1,24)
    b:solid(x-1.32,0.9,z-3.1,0.74,1.8,0.74)
end
