local P = require("games.linden.klint.motors.highside.palette")
local Mount = require("games.linden.klint.motors.highside.mount")
local Forms = require("games.linden.vehicles.cycles.forms")
local Parts = {}

function Parts.piston(k,x,y,z)
    k:post(x,y,z,0.046,0.07,P.steel,0.046,10)
    for i=0,2 do k:post(x,y+0.045+i*0.008,z,0.0468,0.003,P.black,0.0468,10) end
    k:rod(x-0.047,y+0.022,z,x+0.047,y+0.022,z,0.012,P.chrome,8)
    k:box(x,y-0.05,z,0.022,0.13,0.014,P.iron)
    k:rod(x,y-0.12,z-0.012,x,y-0.12,z+0.012,0.032,P.steel,8)
end

-- A finned barrel with its bore and four studs.
function Parts.barrel(k,x,y,z)
    k:post(x,y,z,0.058,0.15,P.iron,0.058,12)
    for i=0,6 do k:box(x,y+0.02+i*0.019,z,0.17,0.006,0.16,P.steel) end
    k:post(x,y+0.15,z,0.047,0.002,P.black,0.047,14)
    for s=-1,1,2 do
        for t=-1,1,2 do k:post(x+s*0.065,y+0.14,z+t*0.06,0.006,0.05,P.chrome) end
    end
end

function Parts.carburettor(k,x,y,z)
    k:box(x,y+0.055,z,0.075,0.08,0.06,P.steel)
    k:post(x,y+0.095,z,0.034,0.05,P.chrome,0.03,12)
    k:post(x,y,z,0.032,0.025,P.brass,0.034,10)
    k:tube(x,y+0.055,z+0.03,x,y+0.055,z+0.085,0.026,0.04,12,P.chrome)
    k:rod(x,y+0.055,z+0.08,x,y+0.055,z+0.087,0.03,P.black,12)
end

-- Discs and sprockets hang flat on the wall, the face towards +Z.
function Parts.disc(k,x,y,z,r,sprocket)
    local g = Mount.new(k,x,y,z,90)
    Forms.ring(g,28,{{-0.004,r,P.steel},{0.004,r,P.steel},{0.004,r*0.66,P.iron},{-0.004,r*0.66,P.iron}},0,0)
    for i=1,sprocket and 32 or 12 do
        local a = i*2*math.pi/(sprocket and 32 or 12)
        if sprocket then
            k:box(x+(r+0.005)*math.cos(a),y+(r+0.005)*math.sin(a),z,0.011,0.011,0.007,P.steel)
        else
            local q = r*(i%2==0 and 0.9 or 0.77)
            k:rod(x+q*math.cos(a),y+q*math.sin(a),z,x+q*math.cos(a),y+q*math.sin(a),z+0.006,0.008,P.black,6)
        end
    end
    for i=1,5 do
        local a = i*2*math.pi/5
        k:rod(x+r*0.68*math.cos(a),y+r*0.68*math.sin(a),z,x+r*0.3*math.cos(a+0.3),y+r*0.3*math.sin(a+0.3),z,0.01,sprocket and P.brass or P.orange,6)
    end
    k:loop(x,y,z,r*0.3,r*0.3,0.011,sprocket and P.brass or P.orange,true,16)
end

-- A header pipe with its silencer, hung from two hooks.
function Parts.exhaust(k,x,y,z,color)
    k:cord(0.022,P.brass,{x-0.62,y-0.2,z,x-0.6,y-0.05,z,x-0.48,y+0.02,z,x-0.15,y,z})
    k:tube(x-0.18,y,z,x-0.02,y+0.01,z,0.022,0.05,14,P.steel)
    k:tube(x-0.02,y+0.01,z,x+0.44,y+0.05,z,0.054,0.06,16,color)
    k:tube(x+0.44,y+0.05,z,x+0.49,y+0.055,z,0.061,0.034,16,P.black)
    for _,u in ipairs({-0.34,0.2}) do k:cord(0.006,P.black,{x+u,y+0.1,0,x+u,y-0.07,z,x+u,y-0.05,z+0.07}) end
end

-- Three boards with the insides of engines. Larger parts hang on the wall around them.
function Parts.shelf(k)
    for row=0,2 do
        local y = 1.05+row*0.42
        k:bevel(0,y,0.16,1.7,0.04,0.3,P.oak,0.006)
        for s=-1,1,2 do k:box(s*0.7,y-0.07,0.13,0.022,0.1,0.24,P.iron) end
    end
    if k.detail>0 then return end
    for i=0,5 do Parts.piston(k,-0.7+i*0.13,1.245,0.16) end
    for i=0,2 do Parts.barrel(k,0.16+i*0.25,1.07,0.16) end
    for i=0,3 do Parts.carburettor(k,-0.68+i*0.15,1.49,0.13) end
    for i=0,3 do
        for n=0,i%2+1 do k:bevel(0.08+i*0.21,1.535+n*0.082,0.16,0.19,0.08,0.2,(i+n)%2==0 and P.cream or 0x8a6c4a,0.004) end
    end
    for i=0,4 do
        k:bevel(-0.7+i*0.13,2.02,0.15,0.1,0.22,0.15,i%2==0 and P.ink or 0x2f5d73,0.014)
        k:post(-0.7+i*0.13,2.13,0.15,0.022,0.03,P.black,0.02,10)
        k:box(-0.7+i*0.13,2.01,0.227,0.07,0.1,0.003,P.cream)
    end
    for i=0,2 do k:rod(0.2+i*0.24,2.04,0.06,0.2+i*0.24,2.04,0.27,0.13-i*0.012,0xd8b457,16) end
end

-- An engine on a wheeled stand with a drip tray, ready to be split.
function Parts.stand(k)
    for s=-1,1,2 do
        k:box(s*0.27,0.14,0,0.05,0.05,0.78,P.orange)
        for t=-1,1,2 do
            k:rod(s*0.27-0.012,0.055,t*0.35,s*0.27+0.012,0.055,t*0.35,0.055,P.rubber,12)
            k:box(s*0.27,0.095,t*0.35,0.04,0.06,0.05,P.iron)
            k:rod(s*0.27,0.15,t*0.3,s*0.18,0.66,t*0.2,0.022,P.orange,8)
        end
        k:box(s*0.18,0.67,0,0.05,0.05,0.5,P.orange)
    end
    for t=-1,1,2 do
        k:box(0,0.14,t*0.35,0.56,0.05,0.05,P.orange)
        k:box(0,0.67,t*0.2,0.38,0.04,0.05,P.iron)
    end
    k:box(0,0.172,0,0.5,0.012,0.62,P.iron)
    for s=-1,1,2 do k:box(s*0.25,0.195,0,0.012,0.05,0.62,P.iron) k:box(0,0.195,s*0.31,0.5,0.05,0.012,P.iron) end
end

return Parts
