local F = require("games.linden.klint.kcpd.lobby.fittings")
local weights = require("games.linden.klint.kcpd.weights")
local navy,steel,teal = F.navy,0x909a9f,0x3f6769
local tile,grout = 0xc3d0ca,0x879a95

-- Leave a dry entrance between the sliding panels and the linear drain.
local function shower(b,x)
    b:box(x,1.323,45.55,2.073,2.62,0.038,teal)
    for i=1,7 do b:box(x,0.33*i,45.524,2.07,0.009,0.021,grout) end
    b:box(x,1.70,45.43,0.046,1.495,0.054,steel)
    b:box(x,2.425,45.13,0.054,0.057,0.66,steel)
    b:post(x,2.345,44.82,0.343,0.078,steel,0.227,16)
    b:post(x,2.338,44.82,0.297,0.013,navy,nil,16)
    b:box(x,1.03,45.39,0.486,0.094,0.114,steel)
    for s=-1,1,2 do b:box(x+s*0.197,1.03,45.323,0.062,0.059,0.047,s<0 and 0x984332 or navy) end
    b:prop("krankenhaus_spender",x-0.64,45.526,180,1.38)
    b:prop("motel_handtuchhalter",x+1.022,43.53,-90,1.49)
    b:box(x,0.022,44.21,1.69,0.012,0.12,navy)
    for s=-1,1,2 do b:box(x,0.031,44.21+s*0.021,1.68,0.008,0.014,steel) end
end

local function stalls(b,side)
    for i=0,3 do
        local x = side*(5.95+i*2.2)
        F.partition(b,0,42.35,x-1.10,x+1.10,x,1.06,"privacy",i==0 and "WC" or nil)
        if i<3 then F.wall(b,x+side*1.10,44.01,0.134,3.33) end
        b:box(x,4.14,43.97,1.16,0.11,0.39,F.light)
        b:light(x,3.54,44.06,4.36,0xe9fafa,0.75)
        if i==0 then
            b:prop("polizei_wc",x,45.061,180)
            b:prop("polizei_papierhalter",x+side*0.51,45.58,180,0.69)
            b:prop("krankenhaus_haltegriff",x,45.58,180,1.16)
        else
            shower(b,x)
        end
    end
end

-- Full-height liners screen both exterior windows. An offset lobby prevents sight lines from the lift.
local function changing(b,side)
    local x = 9.25*side
    F.wall(b,x,29.8,9.05,0.2)
    F.partition(b,-side,4.8*side,29.8,45.7,33.2,1.64,"privacy",side<0 and "MEN   /   SHOWERS" or "WOMEN   /   SHOWERS")
    F.wall(b,13.71*side,37.76,0.16,15.92)
    F.wall(b,x,45.69,9.09,0.16)
    F.wall(b,7.12*side,32.56,0.18,5.43)
    b:box(x,0.001,37.75,8.94,0.022,15.79,tile)
    for i=0,9 do b:box(x,0.014,36+i*0.64,8.82,0.007,0.013,grout) end
    for i=1,12 do b:box(side*(4.82+i*0.67),0.014,38.89,0.01,0.007,5.77,grout) end
    for i=0,9 do b:prop("polizei_schliessfach",side*(7.745+i*0.605),30.25,0) end
    for i=0,7 do b:prop("polizei_schliessfach",side*13.28,31.12+i*0.605,-90*side) end
    for _,z in ipairs({32.64,35.86}) do b:prop("polizei_umkleidebank",side*9.88,z,0) end
    for _,z in ipairs({38.42,39.82}) do
        b:prop("polizei_waschbecken",side*13.32,z,-90*side)
        b:prop("polizei_spiegel",side*13.60,z,-90*side,1.18)
    end
    b:prop("krankenhaus_spender",side*13.59,39.09,-90*side,1.12)
    b:prop("autohaus_treteimer",side*13.24,37.26,-90*side)
    b:prop("polizei_umkleidebank",5.34*side,38.57,90)
    b:prop("kcpd_clock",side*7.23,33.12,90*side,2.32)
    F.lamp(b,side*9.86,33.3)
    F.lamp(b,x,39.7)
    stalls(b,side)
end

-- A floor-level sparring square has a central opening towards the heavy bags.
local function sparring(b)
    local x,z = 9.28,10.06
    b:box(x,0.011,z,6.45,0.026,6.45,navy)
    b:box(x,0.024,z,5.55,0.014,5.55,0x446175)
    for s=-1,1,2 do
        for t=-1,1,2 do
            local u,v = x+s*2.91,z+t*2.91
            b:post(u,0,v,0.158,1.69,F.steel,nil,12)
            b:post(u,0.36,v,0.294,1.26,s==t and 0x903b31 or 0x1b395c,nil,12)
        end
        b:solid(x+s*2.91,0.79,z,0.26,1.58,6.08)
        b:solid(x+s*1.91,0.79,z+2.91,2.07,1.58,0.18)
    end
    b:solid(x,0.79,z-2.91,6.08,1.58,0.18)
    for i=1,4 do
        local h = 0.20+i*0.306
        local paint = i==4 and 0xa04035 or 0xe9e5d7
        b:box(x,h,z-2.91,5.82,0.047,0.047,paint)
        for s=-1,1,2 do
            b:box(x+s*2.91,h,z,0.047,0.047,5.82,paint)
            b:box(x+s*1.91,h,z+2.91,2.002,0.047,0.047,paint)
            if i==1 then b:post(x+s*0.91,0,z+2.91,0.10,1.53,F.steel) end
        end
    end
    for _,u in ipairs({6.52,9.36,12.20}) do
        b:prop("asphalt_boxsack",u,18.55,0,-0.133)
        b:box(u,4.17,18.55,0.407,0.15,0.407,F.steel)
        b:box(u,0.02,18.55,2.39,0.02,2.45,0x2a373f)
        b:box(u,0.017,24.21,1.42,0.022,3.42,teal)
        for i=-2,2 do b:box(u,0.031,24.21+i*0.58,1.27,0.01,0.065,F.brass) end
    end
    b:prop("polizei_umkleidebank",9.15,28.92,180)
    b:prop("krankenhaus_wasserspender",12.57,29.32,180)
end

return function(b)
    for side=-1,1,2 do
        changing(b,side)
        b:box(side*9.24,0,17,9.25,0.018,25.31,0x333e42)
        for _,z in ipairs({7.82,14.2,21.5,26.8}) do
            b:box(side*9.25,4.11,z,6.74,0.14,0.32,F.steel)
            b:box(side*9.25,4.03,z,6.54,0.036,0.25,0x01fff7eb)
            b:light(side*9.25,3.67,z,7.2,0xfff6e8,1.04)
        end
        b:prop("kcpd_clock",9.28*side,29.68,180,2.57)
    end
    sparring(b)
    weights(nil,b)
end
