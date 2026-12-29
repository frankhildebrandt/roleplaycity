local F = require("games.linden.klint.kcpd.lobby.fittings")
local weights = require("games.linden.klint.kcpd.weights")
local navy,steel,teal = F.navy,0x909a9f,0x3f6769
local tile,grout = 0xc3d0ca,0x879a95

-- Leave a dry entrance between the sliding panels and the linear drain.
local function shower(b,x)
    b:box(x,1.323,30.89,2.073,2.62,0.038,teal)
    for i=1,7 do b:box(x,0.33*i,30.864,2.07,0.009,0.021,grout) end
    b:box(x,1.70,30.77,0.046,1.495,0.054,steel)
    b:box(x,2.425,30.47,0.054,0.057,0.66,steel)
    b:post(x,2.345,30.02,0.343,0.078,steel,0.227,16)
    b:post(x,2.338,30.02,0.297,0.013,navy,nil,16)
    b:box(x,1.03,30.73,0.486,0.094,0.114,steel)
    for s=-1,1,2 do b:box(x+s*0.197,1.03,30.663,0.062,0.059,0.047,s<0 and 0x984332 or navy) end
    b:prop("krankenhaus_spender",x-0.64,30.866,180,1.38)
    b:prop("motel_handtuchhalter",x+1.295,28.73,-90,1.49)
    b:box(x,0.022,29.41,1.69,0.012,0.12,navy)
    for s=-1,1,2 do b:box(x,0.031,29.41+s*0.021,1.68,0.008,0.014,steel) end
end

-- Each unisex suite has independent doors for the toilet and shower, with a dry shared entry.
local function changing(b,side)
    local x = 7.25*side
    F.wall(b,10*side,28,0.16,6)
    F.wall(b,x,29.52,0.14,2.95)
    b:box(x,0.002,28,5.32,0.022,5.82,tile)
    for i=-4,4 do b:box(x,0.014,28+i*0.64,5.31,0.005,0.013,grout) end
    for i=-3,3 do b:box(x+i*0.67,0.014,28,0.01,0.007,5.81,grout) end
    for i=0,1 do
        local u = side*(5.875+i*2.75)
        F.partition(b,0,28.05,u-1.375,u+1.375,u,1.08,"privacy",i==0 and "WC" or "SHOWER")
        F.lamp(b,u,29.56)
        if i==0 then
            b:prop("polizei_wc",u,30.36,180)
            b:prop("polizei_papierhalter",u+side*0.51,30.91,180,0.69)
            b:prop("krankenhaus_haltegriff",u,30.91,180,1.16)
        else
            shower(b,u)
        end
    end
    b:prop("polizei_waschbecken",6.21*side,25.39,0)
    b:prop("polizei_spiegel",6.21*side,25.09,0,1.17)
    b:prop("krankenhaus_spender",6.97*side,25.09,0,1.14)
    b:prop("polizei_umkleidebank",8.6*side,25.51,0)
    F.lamp(b,x,26.61)
end

-- A floor-level sparring square has a central opening towards the heavy bags.
local function sparring(b)
    local x,z = 11.28,37.34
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
    for _,u in ipairs({7.52,11.36,15.20}) do
        b:prop("asphalt_boxsack",u,46.25,0,-0.133)
        b:box(u,4.17,46.25,0.407,0.15,0.407,F.steel)
        b:box(u,0.02,46.25,2.39,0.02,2.45,0x2a373f)
    end
    for _,u in ipairs({12.2,15.37}) do
        b:box(u,0.017,28.11,1.42,0.022,3.42,teal)
        for i=-2,2 do b:box(u,0.031,28.11+i*0.58,1.27,0.01,0.065,F.brass) end
    end
    b:prop("polizei_umkleidebank",15.17,18.55,0)
    b:prop("krankenhaus_wasserspender",16.94,18.54,0)
end

return function(b)
    for side=-1,1,2 do
        changing(b,side)
        b:box(side*11.23,0,40.44,13.3,0.018,18.88,0x333e42)
        b:box(side*13.98,0,28,7.8,0.018,6,0x333e42)
        b:box(side*15.23,0,21.55,5.3,0.018,6.9,0x333e42)
        for _,z in ipairs({21.5,28}) do F.lamp(b,side*15,z) end
        for _,z in ipairs({33.6,40.1,47.26}) do
            b:box(side*11.25,4.11,z,8.74,0.14,0.32,F.steel)
            b:box(side*11.25,4.03,z,8.54,0.036,0.25,0x01fff7eb)
            b:light(side*11.25,3.67,z,8.6,0xfff6e8,1.04)
        end
        b:prop("kcpd_clock",7.28*side,31.09,0,2.57)
    end
    b:prop("asphalt_boxsack",15.27,22.26,0,-0.133)
    b:box(15.27,4.17,22.26,0.407,0.15,0.407,F.steel)
    sparring(b)
    weights(nil,b)
end
