local C = require("games.linden.scenery.traces.palette")
local face = require("games.linden.scenery.traces.paint").face
local Cloth = require("games.linden.places.summer.cloth")
local Obstacles = {}
local cream, lead, orange = 0xfff0cc, 0x254857, 0xe3542f

function Obstacles.gate(k)
    for s = -1, 1, 2 do
        k:box(s*0.638,0.666,0, 0.684,1.28,1.11,C.wood)
        k:post(s*0.638,1.306,0, 0.522,0.634,lead,0,6)
        k:box(s*0.638,1.295,0, 0.765,0.111,1.18,cream)
        if k.detail < 2 then
            face(k,s*0.638,0.896,0.561,0.187,0.39,lead)
            k:post(s*0.638,1.868,0, 0.022,0.538,lead)
            Cloth.pennant(k,s*0.638,2.411,0,0.371,0.253,orange)
        end
    end
    k:box(0,0.729,0, 0.597,0.55,0.91,C.wood)
    k:box(0,1.073,0, 1.156,0.152,1.14,cream)
end

-- A ribbon curls up from the felt and lands one ball width to the right.
function Obstacles.loop(k)
    local n = k.detail == 2 and 10 or 20
    local x,y,z = -0.315,0.075,0
    for i = 1, n do
        local a = i*math.pi*2/n
        local u,v,w = -0.315+i*0.63/n,0.985-0.91*math.cos(a),-0.91*math.sin(a)
        Cloth.triangle(k,x-0.239,y,z, x+0.239,y,z, u+0.239,v,w,C.teal)
        Cloth.triangle(k,x-0.239,y,z, u+0.239,v,w, u-0.239,v,w,C.teal)
        for s = -1, 1, 2 do k:rod(x+s*0.24,y,z, u+s*0.24,v,w,0.055,C.yellow,3) end
        x,y,z = u,v,w
    end
    for s = -1, 1, 2 do k:box(0.315*s,0.055,1.074*-s,0.49,0.045,2.151,C.teal) end
end

function Obstacles.mill(k)
    for s = -1, 1, 2 do
        k:box(s*0.478,0.398,0, 0.456,0.738,1.21,C.red)
        k:box(s*0.478,0.74,0, 0.561,0.102,1.287,cream)
    end
    k:post(0,0.783,0, 0.945,1.918,cream,0.617,8)
    k:post(0,2.701,0, 0.889,0.814,lead,0,8)
    k:rod(0,2.33,0.5, 0,2.33,1.01, 0.168,orange,8)
    for i = 0, 3 do
        local angle = 0.572+i*math.pi/2
        local x,y = math.cos(angle),math.sin(angle)
        k:rod(0,2.33,0.845, 1.619*x,2.33+1.619*y,0.845, 0.058,C.oak)
        local a, b = 0.473*x, 2.33+0.473*y
        local u, v = 1.592*x, 2.33+1.592*y
        Cloth.triangle(k,a,b,0.874, u,v,0.874, u-0.379*y,v+0.379*x,0.874,C.yellow)
        Cloth.triangle(k,a,b,0.874, u-0.379*y,v+0.379*x,0.874, a-0.22*y,b+0.22*x,0.874,C.yellow)
        if k.detail < 2 then
            k:rod(a-0.22*y,b+0.22*x,0.9, u-0.379*y,v+0.379*x,0.9, 0.033,C.red)
        end
    end
    if k.detail < 2 then face(k,0,1.27,0.891,0.184,0.441,lead) end
end

function Obstacles.cutter(k)
    k:post(0,0.036,0, 0.686,0.367,orange,0.881,8)
    k:post(0,0.403,0, 0.917,0.115,lead,0.917,8)
    k:box(0,0.794,-0.149, 0.96,0.561,0.664,cream)
    k:box(0,1.102,-0.149, 1.12,0.097,0.79,orange)
    k:post(0.284,1.141,-0.182, 0.159,0.375,lead)
    k:post(-0.233,1.141,-0.182, 0.034,1.152,C.oak)
    Cloth.pennant(k,-0.233,2.29,-0.182,0.504,0.294,C.red)
    if k.detail > 1 then return end
    for i = -1, 1 do face(k,0.296*i,0.877,0.191,0.238,0.243,lead) end
    for s = -1, 1, 2 do
        k:rod(0.71*s,0.236,-0.033,0.71*s,0.236,0.469, 0.121,C.iron,8)
    end
end

function Obstacles.beacon(k)
    for i = 0, 3 do
        k:post(0,0.035+i*0.632,0, 0.642-i*0.071,0.632,i%2 == 0 and orange or cream,0.571-i*0.071,8)
    end
    k:post(0,2.563,0, 0.535,0.141,lead)
    k:post(0,2.704,0, 0.333,0.483,0x18ffdd8a)
    k:post(0,3.187,0, 0.544,0.376,lead,0,8)
    if k.detail > 1 then return end
    for i = 0, 7 do
        local a = i*math.pi/4
        k:post(0.333*math.sin(a),2.7,0.333*math.cos(a), 0.025,0.49,lead,nil,4)
    end
end

return Obstacles
