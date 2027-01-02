-- Lamps, curtains, boards and desks that several rooms of the Old Town Hall share.
local M = require("games.linden.scenery.materials")
local Fixtures = {}
local brass,opal = 0xb08d52,0x01ffe9c6

-- An opal globe on a brass rod.
local function globe(k,y)
    k:post(0,4.1,0,0.13,0.1,brass,0.07,12)
    k:post(0,y+0.2,0,0.014,4.1-y-0.2,brass)
    k:post(0,y+0.12,0,0.1,0.1,brass,0.05,10)
    k:oval(0,y,0,0.19,0.16,0.19,k.detail==0 and 12 or 6,opal)
end

function Fixtures.globe(b,x,z,range,power)
    b:part(globe,x,0,z,0,3.25)
    b:light(x,3.02,z,range or 6.4,0xffe4ba,power or 0.95)
end

-- The number of a meeting room over its door. Local +Z faces the corridor.
function Fixtures.number(b,x,z,yaw,text)
    local a = math.rad(yaw)
    local function out(d) return x+d*math.sin(a),z+d*math.cos(a) end
    local u,v = out(0.118)
    b:box(u,2.72,v,0.36,0.3,0.02,brass,yaw)
    u,v = out(0.135)
    b:sign(text,u,2.72,v,0.19,yaw,0x2b2118)
end

-- Heavy drapes in folds.
function Fixtures.drape(k,width)
    local n = math.floor(width/0.42)
    for i=1,n do k:box((i-(n+1)/2)*width/n,2.03,(i%2)*0.07,width/n+0.03,3.9,0.1,M.velvet+0x6b2b30) end
    k:box(0,4,0.06,width+0.2,0.28,0.24,M.planks+0x5f4030)
end

-- Two desks back to back, each with its own lamp and files.
function Fixtures.desks(b,x,z)
    for s=-1,1,2 do
        local yaw = s==1 and 0 or 180
        b:prop("polizei_schreibtisch",x,z+s*0.44,yaw)
        b:prop("polizei_drehstuhl",x,z+s*1.53,s==1 and 180 or 0)
        b:prop("klint_laptop",x,z+s*0.48,yaw,0.761)
        b:prop("polizei_schreibtischlampe",x+s*0.69,z+s*0.34,s==1 and -24 or 156,0.761)
        b:prop("klint_files",x-s*0.58,z+s*0.44,yaw-10,0.761)
    end
end

function Fixtures.cups(b,x,z,lift,count)
    for i=1,count do b:prop("polizei_becher",x+(i-(count+1)/2)*0.34,z+(i%2)*0.14,i*50,lift) end
end

return Fixtures
