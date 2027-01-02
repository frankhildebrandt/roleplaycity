local Hub = {}
local dark, chrome = 0x22282c, 0x3d000000 + 0xd9dedd

-- The pad that carries the arms, with its nuts in a ring round a domed cap.
function Hub.pad(w, x, r, nuts, face, cap)
    w:turn(20, {{x-0.07,r}, {x-0.022,r,face}, {x-0.004,r-0.02,face}, {x-0.004,0.088,face}, {x+0.008,0.08,dark},
                {x+0.02,0.066,cap}, {x+0.025,0,cap}})
    w:nuts(nuts, x-0.004, 0.02, (r+0.088)/2-0.004, 0.026, chrome)
end

-- A single large nut instead of a ring of small ones.
function Hub.lock(w, x, r, face, cap)
    w:turn(20, {{x-0.07,r}, {x-0.02,r,face}, {x,r-0.03,face}, {x,0.105,face}})
    w:nuts(1, x, 0.04, 0, 0.1, cap)
    w:turn(12, {{x+0.04,0.06}, {x+0.052,0.05,dark}, {x+0.052,0,dark}})
end

-- The flange of a lorry. Its axle end stands out through ten nuts.
function Hub.flange(w, x, r, face, cap)
    w:turn(20, {{x,r}, {x,0.17,face}, {x+0.07,0.155,cap}, {x+0.085,0.13,cap}, {x+0.085,0,cap}})
    w:nuts(10, x, 0.035, (r+0.17)/2, 0.03, chrome)
end

return Hub
