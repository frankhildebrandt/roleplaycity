local iron, ivory, brass = 0x253642, 0xede7cf, 0xc98b3e

-- The eyepiece sits at standing height behind the fork. The objective clears the shutter rails.
return function(k)
    local n = ({16, 10, 7, 5})[k.detail+1]
    local function barrel(a, b, r, tip, color, x)
        k:tube(x or 0,1.51+1.24*a,a-2.37, x or 0,1.51+1.24*b,b-2.37, r,tip,n,color)
    end
    barrel(1.09,7.36,0.39,0.58,ivory)
    barrel(7.36,7.78,0.68,0.68,brass)
    barrel(7.76,7.83,0.58,0.58,iron)
    if k.detail >= 2 then return end
    barrel(7.82,7.85,0.47,0.47,0x15336687)
    barrel(0,0.25,0.095,0.106,iron)
    barrel(0.25,1.09,0.17,0.39,brass)
    barrel(1.07,1.28,0.49,0.49,iron)
    for _, t in ipairs({1.88, 3.36, 5.94, 7.24}) do
        local radius = 0.4+t*0.03
        barrel(t,t+0.098,radius,radius,brass)
    end
    k:tube(0,0,-1.2, 0,0.33,-1.2, 0.94,0.86,n,iron)
    k:tube(0,0.33,-1.2, 0,2.13,-1.2, 0.57,0.33,n,0x396470)
    k:tube(0,2.12,-1.2, 0,2.32,-1.2, 0.55,0.55,n,brass)
    k:box(0,2.33,-1.2, 1.34,0.23,0.36,iron)
    for s = -1, 1, 2 do
        k:box(s*0.581,2.756,-1.2, 0.159,0.93,0.31,iron)
        k:tube(s*0.386,2.96,-1.2, s*0.773,2.96,-1.2, 0.24,0.24,n,brass)
    end
    if k.detail > 0 then return end
    barrel(0.12,1,0.072,0.098,ivory,-0.46)
    barrel(0.99,1.12,0.129,0.129,iron,-0.46)
    k:box(-0.31,2.18,-1.83, 0.35,0.086,0.11,iron)
    for i = 0, 7 do
        local a = i*math.pi/4
        k:tube(0.77,2.96,-1.2, 0.79,2.96+0.274*math.cos(a),-1.2+0.274*math.sin(a),
               0.024,0.024,4,iron)
    end
    k:tube(0.77,2.96,-1.47, 1.02,2.96,-1.47, 0.046,0.053,7,brass)
end
