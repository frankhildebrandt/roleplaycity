local C = require("games.linden.scenery.traces.palette")
local face = require("games.linden.scenery.traces.paint").face
local night, ink, gold = 0x273b63, 0x14293e, 0xf6c868

-- An original, static title card. The tail and the moon survive the last detail change.
local function moonrise(k)
    face(k,0,4.36,0.189, 11.2,6.3,night)
    face(k,0,3.69,0.197, 11.2,2.3,0xb66076)
    face(k,0,3.197,0.204, 11.2,1.33,0xf19263)
    k:rod(0.73,4.95,0.208, 0.73,4.95,0.219, 2.13,0x18ffdc89,k.detail == 2 and 14 or 32)
    face(k,0,2.053,0.23, 11.2,1.686,0x337488)
    for s = -1, 1, 2 do
        local x = 0.73
        local function wing(u,v, a,b, c,d)
            if s < 0 then a,b,c,d = c,d,a,b end
            k:tri(x+s*u,v,0.245, x+s*a,b,0.245, x+s*c,d,0.245,ink)
        end
        wing(0,2.37, 0.47,2.37, 0.18,3.65)
        wing(0,2.37, 0.18,3.65, 0,3.65)
        wing(0,3.65, 0.18,3.65, 1.33,4.26)
        wing(0,3.65, 1.33,4.26, 2.33,5.49)
        wing(0,3.65, 2.33,5.49, 0.67,4.91)
        wing(0,3.65, 0.67,4.91, 0,4.10)
    end
    if k.detail > 1 then return end
    for i = 1, 19 do
        local x = 0.66+0.38*math.sin(4*i)
        face(k,x,2.84-i*0.078,0.258, 0.52+i%4*0.29,0.038,i%2 == 0 and gold or C.cream)
    end
    for i = -6, 6 do
        local x, y = i*0.776, 2.07+0.42*math.sin(2*i)
        face(k,x,y,0.263, 1.05,0.049,0x285979,(i%3-1)*3)
        local star = 5.56+1.42*math.sin(9*i)
        if (x-0.73)^2+(star-4.95)^2 > 4.85 then
            face(k,x,star,0.226, i%2 == 0 and 0.105 or 0.057,0.082,C.cream,45)
        end
    end
    for i = 1, 3 do
        local x, y = i*0.73-5.22, 5.73-i%2*0.57
        for s = -1, 1, 2 do face(k,x+0.14*s,y,0.251,0.323,0.054,ink,s*23) end
    end
end

return function(k)
    k:box(0,4.36,0, 11.84,6.76,0.36,ink)
    k:box(0,0.426,0, 12.28,1.126,0.94,C.oak)
    k:box(0,8.059,0, 6.78,0.967,0.417,0x973b3c)
    moonrise(k)
    for s = -1, 1, 2 do
        k:box(s*5.862,3.832,0, 0.184,7.89,0.52,ink)
        k:box(s*5.714,4.36,0.215, 0.129,6.58,0.065,gold)
        k:box(0,8.059+s*0.404,0.216, 6.71,0.073,0.036,gold)
        k:rod(-5.84*s,1.02,-0.332, 5.84*s,7.694,-0.332, 0.088,C.iron)
        if k.detail < 2 then
            k:box(0,4.36+s*3.23,0.21, 11.48,0.084,0.046,C.cream)
            k:box(s*4.74,3.85,-0.244, 0.258,7.69,0.18,C.iron)
            if k.detail == 0 then
                for i = 0, 9 do k:ball(5.858*s,1.38+0.664*i,0.29,0.081,0x18ffde8a) end
            end
        end
    end
end
