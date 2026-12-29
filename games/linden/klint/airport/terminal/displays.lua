local M = require("games.linden.scenery.materials")
local D = {}
local iron,steel,paper = M.iron+0x303337,0x939a96,0xddd4bd
local colors = {0xb48038,0x374850,0xe6d9bb,0x88392a,0x427265,0x273136}

function D.fashion(k)
    for s=-1,1,2 do
        local rack=k:at(1.14*s,0,-2.36,90)
        for u=-1,1,2 do
            rack:box(u*1.22,0.07,0,0.16,0.09,0.71,iron)
            rack:post(u*1.22,0.08,0,0.036,1.87,iron)
        end
        rack:rod(-1.25,1.94,0,1.25,1.94,0,0.033,steel)
        for i=-5,5 do
            local x=i*0.215
            local color=colors[(i+5+s)%6+1]
            local h=0.78+0.12*(i%3)
            rack:rod(x,1.95,0,x,1.74,0,0.013,steel)
            rack:box(x,1.73-h/2,0,0.139,h,0.51,color)
            rack:box(x,1.72,0,0.15,0.14,0.23,color)
            for u=-1,1,2 do
                rack:box(x,1.42,0.29*u,0.162,0.56,0.119,color)
                rack:box(x,1.18,0.29*u,0.166,0.059,0.12,iron)
            end
        end
    end
    k:box(0,1.28,-4.58,1.37,2.4,0.09,0xb28c56)
    k:box(0,1.28,-4.51,1.22,2.26,0.07,M.glass+0x8c9794)
    for i=-1,1,2 do k:box(i*0.74,1.3,-4.5,0.05,2.3,0.05,0x01ffdda1) end
end

function D.snack(k)
    for row=1,5 do
        local y=0.28+0.39*row
        k:box(0,y,-4.11,3.27,0.079,0.77,iron)
        for i=-7,7 do
            local x=i*0.213
            local color=colors[(math.floor(i/3)+row)%6+1]
            if row%2==1 then
                k:post(x,y+0.05,-3.93,0.081,0.26,color)
                k:post(x,y+0.29,-3.93,0.084,0.029,steel)
            else
                k:box(x,y+0.18,-3.98,0.18,0.29,0.25,color)
                k:box(x,y+0.22,-3.85,0.14,0.065,0.017,paper)
            end
        end
    end
    for i=-6,0 do k:ball(i*0.17-0.18,1.15,-1.62,0.084,0x9d3420) end
end

function D.coffee(k)
    k:box(-0.74,1.34,-1.76,1.24,0.56,0.56,iron)
    k:box(-0.74,1.56,-1.46,1.26,0.21,0.09,steel)
    for i=0,3 do
        local x=i*0.27-1.15
        k:post(x,1.64,-1.74,0.078,0.17,paper,0.098)
        k:post(x,1.09,-1.39,0.061,0.15,0x254244,0.077)
        k:post(x,1.34,-1.4,0.033,0.15,steel)
    end
    for i=-1,1 do
        k:box(0,1.23+0.52*i,-4.04,3.29,0.08,0.66,M.planks+0x784c35)
        for j=-4,4 do
            k:box(j*0.31,1.46+0.52*i,-4,0.245,0.38,0.25,0x996c42)
            k:box(j*0.31,1.47+0.52*i,-3.87,0.21,0.19,0.02,0x254244)
        end
    end
end

function D.pizza(k)
    k:box(0,1.36,-4.04,3.38,1.46,0.84,steel)
    for i=0,1 do
        k:box(0,1.17+i*0.55,-3.59,3.35,0.39,0.1,iron)
        k:box(0,1.1+i*0.55,-3.53,3.14,0.058,0.05,0x01ff8437)
    end
    for i=0,5 do k:box(-1.29,1.12+i*0.074,-1.67,0.55,0.065,0.52,paper,i*2) end
    for _,x in ipairs({-0.67,0.06}) do
        k:post(x,1.09,-1.67,0.34,0.052,steel,nil,16)
        k:post(x,1.145,-1.67,0.31,0.047,0xd18c44,nil,16)
        for i=1,8 do k:post(x+0.2*math.cos(i*0.785),1.19,-1.67+0.2*math.sin(i*0.785),0.054,0.014,0x9e3725) end
    end
    k:box(-0.6,1.76,-1.57,2.1,0.11,0.71,iron)
    k:box(-0.6,1.69,-1.5,2.12,0.04,0.31,0x01ffc57e)
    for s=-1,1,2 do k:post(-0.6+s*1.05,1.09,-1.53,0.035,0.67,steel) end
end

return D
