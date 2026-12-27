local Hoist = {}
local paint, iron, rust = 0xbd8336, 0x343e3e, 0x78432f

-- A seized winch and its braced column stand just inside the old loading fence.
function Hoist.winch(k, p)
    k:box(0,p.h/2-0.05,0, 0.323,p.h+0.1,0.323,paint)
    k:box(0,0.32,0, p.w,0.81,p.d,iron)
    k:tube(-0.02,3.54,0, -1.55,5.04,0, 0.098,0.098,4,paint)
    k:tube(0,5.61,0, -2.29,5.09,0, 0.044,0.044,4,iron)
    if k.detail > 1 then return end
    k:box(0,5.58,0, 0.395,0.146,0.404,iron)
    k:tube(0,1.34,-0.17, 0,1.34,0.26, 0.228,0.228,8,rust)
    k:tube(0,1.34,0.24, 0,1.34,0.302, 0.156,0.156,8,iron)
    for i = 1, 2 do k:box(0,0.7+i*0.144,0, 0.34,0.072,0.34,iron) end
end

function Hoist.jib(k, p)
    k:box(0.06,0.135,0, p.w+0.122,p.h,p.d,paint)
    k:box(-0.916,-0.05,0, 0.37,0.24,0.3,iron)
    k:tube(-0.916,-0.13,0, -0.916,-1.47,0, 0.032,0.032,4,iron)
    if k.detail > 1 then return end
    k:box(-0.916,-1.5,0, 0.245,0.34,0.23,rust)
    k:tube(-0.916,-1.64,0, -0.916,-1.89,0, 0.046,0.046,5,iron)
    k:tube(-0.916,-1.89,0, -0.716,-1.94,0, 0.046,0.04,5,iron)
    k:tube(-0.716,-1.94,0, -0.655,-1.787,0, 0.04,0.014,5,iron)
    if k.detail > 0 then return end
    for i = -2, 2 do k:box(i*0.24,0.135,0, 0.083,0.22,0.259,iron,0.46) end
end

return Hoist
