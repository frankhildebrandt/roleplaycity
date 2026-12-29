local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local stone, iron = M.rock+0x918a7a, M.iron+0x293f3e
local oak, pale = M.planks+0x79604a, 0xddd0ac
local Yard = {}
local graves = {
    {6.1,-3.84,0.12}, {9.13,-3.53}, {6.07,-0.41}, {9.28,-0.26,-0.14},
    {6.21,3.01,-0.09}, {9.09,3.14},
}

function Yard.install(site)
    for _, grave in ipairs(graves) do
        local x, z = unpack(grave)
        site:box(x,0.63,z, 1.06,1.31,0.379)
        site:box(x,0.073,z+1, 1.04,0.174,1.936)
    end
    for s = -1, 1, 2 do
        site:box(1.95*s,1.135,8.52, 0.654,2.29,0.69,stone)
        site:box(1.874*s,0.869,7.63, 0.148,1.731,1.526)
        site:light(1.95*s,2.622,8.857, 5.3,0xffcb71,1.09,true)
    end
    site:box(0,2.904,8.52, 4.01,0.098,0.131)
    site:box(-4.063,0.265,8.52, 3.581,0.63,0.465,stone)
    site:box(6.83,0.265,8.52, 9.16,0.63,0.465,stone)
    site:box(11.21,0.31,0.906, 0.41,0.696,15.07,stone)
    site:box(7.43,0.31,-6.49, 7.356,0.696,0.438,stone)
    site:sign("ELSE  ·  1897",9.09,0.83,3.321,0.124,pale,"serif")
    site:sign("JAN  ·  1904",6.07,0.83,-0.229,0.124,pale,"serif")
end

local function gate(k)
    for s = -1, 1, 2 do
        local x = 1.95*s
        k:box(x,2.254,8.52, 0.806,0.184,0.826,0x67685b)
        k:box(x,2.598,8.52, 0.083,0.69,0.086,iron)
        k:box(x,2.508,8.761, 0.069,0.068,0.562,iron)
        Fixtures.lantern(k,x,2.588,8.928,0xffc963)
        if k.detail < 2 then
            for i = 0, 5 do
                local h = 1.52+0.02*(i-2)^2
                k:box(1.874*s,h/2+0.142,6.936+0.26*i, 0.069,h,0.066,iron)
            end
            for _, h in ipairs({0.422,1.339}) do k:box(1.874*s,h,7.63, 0.085,0.072,1.56,iron) end
        end
    end
    k:box(0,2.904,8.52, 4.01,0.098,0.131,iron)
    if k.detail > 1 then return end
    for i = -4, 4 do
        local h = 0.464-0.017*i*i
        k:box(i*0.369,2.927+h/2,8.52, 0.053,h,0.053,iron)
    end
end

local function memorial(k, grave)
    local x, z, lean = unpack(grave)
    k:box(x,0.064,z+1, 1.04,0.18,1.937,M.rock+0x827c6b)
    if lean then
        k:box(x,0.723,z, 0.167,1.568,0.179,oak,lean)
        k:box(x-lean*0.32,1.067,z, 0.934,0.164,0.193,oak,lean)
    else
        k:box(x,0.475,z, 1.054,1.009,0.302,stone)
        k:tube(x,0.946,z-0.147, x,0.946,z+0.147, 0.522,0.522,10,stone)
        if k.detail < 2 then
            k:box(x,0.8,z+0.148, 0.932,0.316,0.036,0x535447)
            k:box(x,1.169,z+0.152, 0.046,0.354,0.032,pale)
            k:box(x,1.247,z+0.152, 0.232,0.037,0.032,pale)
            for s = -1, 1, 2 do k:box(x+0.098*s,1.046,z+0.156, 0.245,0.04,0.048,pale,s*0.434) end
        end
    end
    if k.detail ~= 0 then return end
    k:box(x,0.159,z+1.052, 0.823,0.019,1.556,M.soil+0x695a42)
    for i = 1, 4 do
        local u, v = x+0.185*math.cos(3.8*i), z+0.493+0.152*math.sin(3.8*i)
        k:tube(u,0.16,v, u+0.052,0.322,v, 0.019,0.014,4,0x506339)
        k:tube(u+0.052,0.308,v, u+0.052,0.39,v, 0.04,0.068,5,i == 2 and 0xcb564d or 0xf3d4a0)
    end
end

function Yard.draw(k)
    gate(k)
    for _, grave in ipairs(graves) do memorial(k,grave) end
    k:box(0,-0.073,6.87, 2.714,0.186,5.107,M.flags+0xb6ab95)
    k:box(5.47,-0.08,6.349, 8.189,0.2,1.383,M.gravel+0xb3a78e)
    k:box(7.682,-0.08,0.611, 1.243,0.201,10.163,M.gravel+0xb3a78e)
end

return Yard
