local Material = require("games.linden.scenery.materials")
local Rack = {}
local pine, board, roof = Material.planks + 0x976444, Material.planks + 0xcf9563, 0x116663
local navy, yellow, mint, white = 0x153648, 0xffb52b, 0x149e94, 0xffefd0

local function cylinder(k, x, paint)
    k:tube(x,0.44,0.18, x,1.10,0.18, 0.11,0.11,10, paint)
    k:tube(x,1.10,0.18, x,1.16,0.18, 0.11,0.045,10, paint)
    k:tube(x,1.16,0.18, x,1.23,0.18, 0.036,0.036,7, 0xacbdc4)
    k:box(x,1.225,0.18, 0.16,0.04,0.038, navy)
    for _, y in ipairs({0.47,0.74,1.04}) do
        k:tube(x,y-0.033,0.18, x,y+0.033,0.18, 0.115,0.115,10, navy)
    end
    k:tube(x,0.86,0.18, x,0.895,0.18, 0.111,0.111,10, white)
end

local function fin(k, x, paint)
    k:box(x,1.15,0.18, 0.156,0.54,0.055, paint)
    k:box(x,1.56,0.184, 0.145,0.30,0.10, navy)
    k:box(x,1.59,0.239, 0.104,0.16,0.032, 0x071723)
    k:box(x,1.66,0.262, 0.165,0.042,0.03, yellow)
    for side = -1,1,2 do
        k:tube(x+side*0.088,0.865,0.205, x+side*0.065,1.5,0.208, 0.016,0.016,5, navy)
    end
    k:box(x,1.06,0.21, 0.025,0.36,0.03, white)
end

-- A striped sun roof and brass-edged sign make the open gear locker readable from shore and sea.
function Rack.draw(k)
    for sign = -1,1,2 do
        k:box(sign*1.27,1.11,0, 0.14,3.04,0.65, pine)
        k:box(sign*1.27,0.19,0, 0.19,0.25,0.94, navy)
        k:box(sign*1.27,1.22,0.32, 0.035,1.76,0.035, white)
    end
    k:box(0,1.36,-0.36, 2.6,2.38,0.1, roof)
    k:box(0,2.37,0.13, 2.65,0.55,0.48, navy)
    k:box(0,2.08,0.14, 2.69,0.052,0.51, yellow)
    k:box(0,2.71,0, 2.98,0.16,1.18, roof)
    k:box(0,0.33,0, 2.69,0.18,0.98, board)
    if k.detail == 2 then return end
    for i=-6,6 do
        k:box(i*0.217,2.788,0, 0.206,0.044,1.19, i%2 == 0 and mint or white)
        k:box(i*0.217,1.22,-0.288, 0.198,1.67,0.064, i%3 == 0 and 0x275860 or 0x28656a)
    end
    k:box(0,1.9,0, 2.35,0.071,0.075, board)
    k:box(-0.2,1.21,0, 0.091,1.69,0.65, pine)
    k:box(0.61,1.21,0, 0.091,1.69,0.65, pine)
    k:box(0,2.056,0.31, 1.94,0.044,0.075, 0x18fff1bb)
    for i=0,2 do cylinder(k, -1.02+i*0.303, i==1 and mint or yellow) end
    for i=0,2 do fin(k, -0.02+i*0.218, i==2 and k.red or mint) end
    for i=0,1 do
        local y = 1.31+i*0.42
        k:box(0.921,y,0.13, 0.39,0.14,0.074, navy)
        for side=-1,1,2 do
            local x = 0.92+side*0.081
            k:tube(x,y,0.16, x,y,0.226, 0.097,0.081,8, yellow)
            k:tube(x,y,0.224, x,y,0.235, 0.066,0.066,8, 0x154557)
        end
    end
    k:box(0.5,0.59,0.035, 1.29,0.34,0.59, navy)
    k:box(0.5,0.73,0.035, 1.32,0.064,0.62, yellow)
    k:box(0.5,0.59,0.34, 0.2,0.06,0.025, white)
    k:lifeRing(0,1.33,-0.53)
end

function Rack.label(fonts, rack)
    local x,z = rack.x+rack.sin*0.385, rack.z+rack.cos*0.385
    local depth = ("%.1f"):format(rack.site.dive.depth):gsub("%.", ",")
    local where = ("%02d   %s   ·   %s m"):format(rack.number, rack.site.name, depth)
    fonts.bold:sign("KIELGRUND", x, rack.y+2.48, z, 0.24, rack.yaw, white, 0.028)
    fonts.body:sign(where, x, rack.y+2.22, z, 0.137, rack.yaw, yellow, 0.003)
    fonts.bold:sign("SIELWERK", x+rack.sin*0.123, rack.y+0.327, z+rack.cos*0.123, 0.104, rack.yaw, navy, 0.009)
end

return Rack
