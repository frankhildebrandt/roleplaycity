local Vehicles = require("games.linden.klint.motors.vehicles")
local M = require("games.linden.scenery.materials")
local iron,steel = M.iron+0x252b30,M.iron+0xb6b8b8
local Workshop = {}

local function hoist(k,x,z,color)
    if k.detail>1 then return end
    for s=-1,1,2 do
        k:box(x+s*1.76,0.104,z,0.68,0.193,1.38,iron)
        k:box(x+s*1.76,1.52,z,0.327,0.73,0.553,steel)
        k:box(x+s*1.76,1.67,z+0.29,0.194,0.387,0.168,iron)
        k:box(x+s*1.76,1.74,z+0.38,0.143,0.079,0.012,0x018ed183)
        for t=-1,1,2 do
            k:rod(x+s*1.76,1.39,z,x+s*0.65,1.47,z+t*0.91,0.108,color)
            k:post(x+s*0.65,1.45,z+t*0.91,0.105,0.125,iron)
        end
    end
    k:box(x,3.89,z,3.69,0.25,0.32,color)
end

local function tireRack(k,x,z,color)
    if k.detail>1 then return end
    for s=-1,1,2 do
        k:box(x+s*2.03,1.23,z,0.082,2.46,0.84,iron)
    end
    for r=0,2 do
        local y = r*0.88+0.153
        k:box(x,y,z,4.14,0.09,0.936,color)
        if k.detail==0 then
            for i=-6,6 do
                local u = x+i*0.303
                k:tube(u-0.123,y+0.41,z,u+0.123,y+0.41,z,0.369,0.369,12,0x232527)
                k:tube(u-0.127,y+0.41,z,u+0.127,y+0.41,z,0.241,0.241,10,0x111214)
            end
        else
            k:box(x,y+0.41,z,3.9,0.711,0.734,0x27282b)
        end
    end
end

function Workshop.rack(b,x,z)
    b:part(tireRack,x,z,b.site.ink)
    b:solid(x,1.23,z,4.14,2.46,0.936)
end

-- Three boards of helmets, visors towards the shop floor.
function Workshop.helmets(k,x,z)
    if k.detail>1 then return end
    local shells = {0xe9e3d2,0xb8321f,0x1d2328,0xd9a21f,0x2f5d73}
    for row=0,2 do
        k:box(x,0.55+row*0.62,z,3.2,0.05,0.5,iron)
        for i=-3,3 do
            local u,y = x+i*0.44,0.72+row*0.62
            k:oval(u,y,z,0.14,0.15,0.165,10,shells[(i+row*2)%#shells+1])
            k:box(u,y+0.015,z+0.115,0.2,0.09,0.1,0x14191d)
        end
    end
    for s=-1,1,2 do k:box(x+s*1.6,1.1,z,0.06,2.2,0.5,iron) end
end

local function rollers(k,x,z)
    if k.detail>1 then return end
    for s=-1,1,2 do
        k:box(x+s*0.81,0.103,z,0.72,0.17,5.67,iron)
        k:box(x+s*1.157,0.156,z,0.035,0.058,5.67,0x0152ead2)
        for t=-1,1,2 do
            for i=-1,1 do
                local v = z+t*1.435+i*0.224
                k:tube(x+s*0.49,0.169,v,x+s*1.132,0.169,v,0.122,0.122,10,steel)
            end
        end
    end
end

function Workshop.fit(b,p)
    local tuner = p.kind=="tuner"
    local z = p.front-9
    for s=-1,1,2 do
        b:wall(-8.8+s*1.76,1.96,z,0.31,3.92,0.49,p.ink)
        b:prop("asphalt_werkzeugwagen",s*11.74,z+2.6,-22*s)
        b:prop("ganghof_werkbank",s*8.46,p.front-19.98)
    end
    b:part(hoist,-8.8,z,p.ink)
    Vehicles.park(b,-8.8,z,180,4,tuner and 0x2a9597 or 0x486074,1.36)
    if tuner then
        b:part(rollers,8.52,z)
        Vehicles.park(b,8.52,z,180,3,0xba295a,0.22,true)
        b:prop("asphalt_farbtisch",8.6,p.front-2.16,180)
        b:prop("asphalt_spraydosen",8.72,p.front-2.24,180,0.882)
        for s=-1,1,2 do
            b:light(8.52+s*1.19,0.18,z,3.8,0x29dfdf,0.86)
            b:box(s*23.79,3.42,z-1.42,0.06,0.096,18,0x01ed3165)
            b:light(s*23.44,3.42,z-1.42,8,0xff427a,1.21)
        end
    else
        for _,v in ipairs({z-4.1,z,z+4.1}) do Workshop.rack(b,8.2,v) end
        b:prop("autohaus_felgendisplay",4.87,p.front-1.18,180)
    end
end

return Workshop
