local C = require("games.linden.scenery.traces.palette")
local shade = require("games.linden.scenery.traces.fittings").shade
local cloth = require("games.linden.scenery.materials").sand

-- The gathered neck leans to one side. Some pleats open into a broad flap above the band.
local mouth = {
    {0.128,0.681}, {0.103,0.687}, {0.133,0.701}, {0.126,0.719},
    {0.105,0.706}, {0.119,0.712}, {0.136,0.707}, {0.097,0.689},
    {0.132,0.696}, {0.144,0.684}, {0.112,0.674}, {0.108,0.666},
}

-- Each gore twists from the reinforced foot into a pleat. The last two points turn inside.
local function fold(i)
    local a = i*math.pi/6
    local ridge = i%2 == 0 and 1 or -1
    local ripple = 0.6*math.sin(5*a)+0.4*math.cos(3*a)
    local radius,lip = unpack(mouth[i+1])
    local function point(x,y,r,turn,color)
        return {x+r*math.sin(a+turn),y,r*math.cos(a+turn),cloth+color}
    end
    return {
        point(-0.009,0,0.154+0.004*ridge,0,0x1d343d),
        point(-0.006,0.144+0.009*ripple,0.184+0.005*ridge,0.02,C.navy),
        point(-0.006,0.159+0.009*ripple,0.186+0.005*ridge,0.02,0xc3ac85),
        point(-0.012,0.337+0.022*ripple,0.183-0.01*ridge,-0.076,C.paper),
        point(0.008,0.487+0.025*ripple,0.163+0.016*ridge,0.07,ridge > 0 and C.cream or 0xc3aa82),
        point(0.019,0.587+0.006*ripple,0.086+0.006*ridge,0.12,0x947d61),
        point(0.019,0.611+0.006*ripple,0.087+0.006*ridge,0.12,0xb8a17e),
        point(0.027,lip,radius,0.03,ridge > 0 and C.cream or 0xc5ac86),
        point(0.027,lip-0.006,radius-0.014,0.03,0xb99f79),
        point(0.022,0.63+0.005*ripple,0.067+0.006*ridge,0.11,0x544736),
    }
end

-- Fit a canvas repair and its stitches to the same triangle on the seaward panel.
local function patch(k, a,b,c)
    local function point(u,v,lift)
        return (1-u)*a[1]+(u-v)*b[1]+v*c[1]+lift, (1-u)*a[2]+(u-v)*b[2]+v*c[2],
               (1-u)*a[3]+(u-v)*b[3]+v*c[3]+lift
    end
    local function strip(l,r,y,h,lift,color)
        local x1,y1,z1 = point(l,y,lift)
        local x2,y2,z2 = point(r,y,lift)
        local x3,y3,z3 = point(r,h,lift)
        local x4,y4,z4 = point(l,h,lift)
        k:tri(x1,y1,z1, x2,y2,z2, x3,y3,z3,color)
        k:tri(x1,y1,z1, x3,y3,z3, x4,y4,z4,color)
    end
    strip(0.34,0.97,0.043,0.327,0.002,cloth+0x9e7853)
    for i = 0, 2 do strip(0.389+i*0.19,0.50+i*0.19,0.244,0.272,0.004,C.cream) end
end

-- A bound seam, drawband and rolled hem interrupt the continuous canvas.
local trim = {[2]=cloth+0x9b865e, [6]=cloth+C.rope, [8]=cloth+C.cream}

return function(k)
    local first = fold(0)
    for i = 1, 12 do
        local last = fold(i%12)
        for j = 1, #first-1 do
            local a,b,c,d = first[j],last[j],last[j+1],first[j+1]
            local base = trim[j] or a[4]
            k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3],trim[j] or shade(k,base,a[4],b[4],c[4]))
            k:tri(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3],trim[j] or shade(k,base,a[4],c[4],d[4]))
        end
        local a,b = first[#first],last[#last]
        k:tri(a[1],a[2],a[3], b[1],b[2],b[3], 0.022,0.613,0,cloth+0x453b32)
        if i == 2 then patch(k,first[3],last[3],last[4]) end
        first = last
    end
    k:rod(0.017,0.588,0.111, 0.05,0.575,0.123, 0.017,0x354e53,3)
    k:cord(0.009,C.navy,{0.027,0.603,0.084, 0.035,0.578,0.126, 0.084,0.484,0.195, 0.078,0.324,0.197})
    k:cord(0.008,C.navy,{0.035,0.578,0.126, -0.003,0.524,0.178, 0.006,0.416,0.196})
end
