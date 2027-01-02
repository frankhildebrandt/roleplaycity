local Equipment = {}
local dark,steel,white,navy,amber = 0x23292c,0x8c9698,0xe8e5dc,0x1f3242,0xd9a441

-- Live scan station for prints and palms, as tall as the officer beside it.
function Equipment.scanner(k)
    k:box(0,0.45,0,0.78,0.9,0.56,0xb9bfbd)
    k:box(0,0.05,0,0.7,0.1,0.5,dark)
    k:box(0,0.93,0.05,0.84,0.07,0.68,dark)
    k:box(-0.16,0.975,0.16,0.3,0.03,0.26,steel)
    k:box(-0.16,0.993,0.16,0.24,0.006,0.2,0x0170d6a0)
    for i=0,1 do k:box(0.14+i*0.13,0.978,0.18,0.08,0.03,0.11,steel) k:box(0.14+i*0.13,0.995,0.18,0.05,0.006,0.07,0x0170d6a0) end
    k:box(0,1.32,-0.2,0.72,0.8,0.14,0xb9bfbd)
    k:box(0,1.42,-0.126,0.56,0.36,0.016,dark)
    k:box(0,1.42,-0.115,0.52,0.32,0.006,0x01507f96)
    for i=-2,2 do k:box(i*0.085,1.42+math.abs(i)*-0.02,-0.11,0.06,0.13,0.004,0x01c6dbe0) end
    k:box(0,1.78,-0.2,0.3,0.14,0.16,dark)
    k:post(0,1.76,-0.11,0.03,0.04,steel,nil,10)
    k:box(0,0.52,0.284,0.68,0.02,0.012,dark)
    k:box(0.22,0.68,0.286,0.18,0.03,0.014,dark)
end

-- Studio light on a stand, turned towards the height chart.
function Equipment.softbox(k)
    for i=0,2 do
        local a = i*math.pi*2/3
        k:rod(0,0.34,0,0.3*math.sin(a),0.02,0.3*math.cos(a),0.012,dark,5)
    end
    k:post(0,0.3,0,0.016,1.62,dark,nil,6)
    k:box(0,1.98,0.02,0.52,0.72,0.16,dark)
    k:box(0,1.98,0.104,0.56,0.76,0.02,navy)
    k:box(0,1.98,0.116,0.5,0.7,0.006,0x01f4f1e6)
end

-- Two worn shoe prints show where to stand.
function Equipment.footprints(k)
    for s=-1,1,2 do
        k:box(s*0.13,0.003,0.05,0.1,0.006,0.17,amber,s*8)
        k:box(s*0.12,0.003,-0.1,0.08,0.006,0.08,amber,s*8)
    end
end

function Equipment.copier(k)
    k:box(0,0.42,0,0.64,0.8,0.62,0xcfd0c9)
    for i=0,2 do
        k:box(0,0.17+i*0.19,0.313,0.6,0.165,0.014,0xbcbeb7)
        k:box(0,0.21+i*0.19,0.323,0.2,0.022,0.012,dark)
    end
    k:box(0.04,0.83,0.02,0.54,0.06,0.52,dark)
    k:box(0,0.93,0,0.64,0.15,0.62,0xcfd0c9)
    k:box(0,1.07,-0.05,0.6,0.13,0.46,0xdedfd8)
    k:box(-0.06,1.14,-0.02,0.34,0.012,0.3,white)
    k:box(0.22,1.02,0.27,0.24,0.02,0.16,dark)
    k:box(0.2,1.032,0.27,0.14,0.006,0.1,0x016fb6c6)
    k:box(0.04,0.866,0.08,0.3,0.014,0.24,white,3)
end

-- Steel drawers in a row. Tall ones stand at walls, low ones below windows.
function Equipment.files(k,item)
    local rows = item.rows or 4
    for i=1,item.count do
        local x = (i-(item.count+1)/2)*0.5
        k:box(x,rows*0.155+0.03,0,0.48,rows*0.31+0.06,0.52,item.color)
        for j=0,rows-1 do
            local y = 0.21+j*0.31
            local open = (i*3+j)%11==7 and 0.07 or 0
            k:box(x,y,0.266+open/2,0.45,0.28,0.014+open,item.color+0x0a0a0a)
            k:box(x,y+0.07,0.28+open,0.1,0.05,0.012,white)
            k:box(x,y-0.01,0.284+open,0.13,0.018,0.02,steel)
        end
    end
end

function Equipment.filesSolid(b,x,z,yaw,item)
    local w,h = item.count*0.5,(item.rows or 4)*0.31+0.06
    b:part(Equipment.files,x,0,z,yaw,item)
    b:solid(x,h/2,z,yaw%180==0 and w or 0.54,h,yaw%180==0 and 0.54 or w)
end

local function vest(k,x)
    k:box(x,1.3,0.13,0.42,0.42,0.16,navy)
    for s=-1,1,2 do
        k:box(x+s*0.13,1.58,0.13,0.1,0.18,0.13,navy)
        k:box(x+s*0.1,1.2,0.225,0.15,0.14,0.04,0x16242f)
    end
    k:box(x,1.42,0.214,0.3,0.07,0.008,white)
end

local function helmet(k,x,color)
    k:ball(x,1.96,0.15,0.135,color,0.13)
    k:box(x,1.965,0.28,0.18,0.07,0.03,0x15384a55)
end

-- Vests hang ready below the helmets of the shift.
function Equipment.rack(k,item)
    local n = item.count
    k:box(0,1.86,0.15,n*0.5,0.03,0.3,steel)
    k:box(0,1.7,0.13,n*0.5,0.03,0.03,steel)
    for s=-1,1,2 do k:box(s*n*0.25,1.78,0.14,0.03,0.2,0.28,steel) end
    for i=1,n do
        local x = (i-(n+1)/2)*0.5
        if (i+item.seed)%5~=0 then vest(k,x) end
        if (i+item.seed)%4~=1 then helmet(k,x,item.helmet or navy) end
    end
end

-- Photographs, notes and red thread on the wall of an open case.
function Equipment.case(k)
    k:box(0,1.62,0.015,3.3,1.36,0.03,0x8a6442)
    k:box(0,1.62,0.026,3.2,1.26,0.016,0xb98f5f)
    local pins = {{-1.25,1.95},{-0.7,1.6},{-1.1,1.25},{0,1.86},{0.15,1.3},{0.75,1.68},{1.25,2.0},{1.2,1.32}}
    for i,p in ipairs(pins) do
        k:box(p[1],p[2],0.037,0.24,0.3,0.004,white,0)
        k:box(p[1],p[2]+0.025,0.041,0.2,0.2,0.004,({0x50626b,0x7b6350,0x3d4a44})[i%3+1])
        if i%3~=0 then
            k:ball(p[1],p[2]+0.05,0.043,0.045,0xc59b7c,0.008)
            k:box(p[1],p[2]-0.035,0.045,0.13,0.07,0.003,i%2==0 and 0x2f4052 or 0x6a3b35)
        end
    end
    for _,l in ipairs({{1,2},{2,4},{3,2},{4,6},{5,6},{6,7},{8,6}}) do
        local a,b = pins[l[1]],pins[l[2]]
        k:rod(a[1],a[2]+0.13,0.055,b[1],b[2]+0.13,0.055,0.005,0xc2352c,4)
    end
    for i=0,3 do k:box(-0.35+i*0.62,1.12+i%2*0.06,0.038,0.13,0.13,0.004,0xf0dc8a) end
end

-- Cones, folded barriers and the radar tripod go out with the next traffic unit.
function Equipment.traffic(k)
    for i=0,4 do
        k:post(-0.5,0.03+i*0.09,0,0.14,0.5,0xd8602c,0.03,12)
        k:post(-0.5,0.25+i*0.09,0,0.094,0.07,white,0.081,12)
    end
    k:box(-0.5,0.015,0,0.38,0.03,0.38,dark)
    for i=0,2 do
        k:box(0.25,0.5,-0.12+i*0.07,0.8,0.24,0.03,white)
        for j=-1,1 do k:box(0.25+j*0.27,0.5,-0.103+i*0.07,0.12,0.24,0.003,0xd8602c) end
        for s=-1,1,2 do k:box(0.25+s*0.33,0.42,-0.12+i*0.07,0.04,0.84,0.035,steel) end
    end
end

-- Paper bags, boxes and clear pouches hold what people had in their pockets.
function Equipment.belongings(k)
    for s=-1,1,2 do k:box(s*1.08,1,0,0.04,2,0.44,steel) end
    for i=0,4 do
        k:box(0,0.1+i*0.46,0,2.16,0.03,0.44,steel)
        for j=0,4 do
            local kind,x,y = (i*3+j*2)%7,-0.84+j*0.42,0.115+i*0.46
            if i<4 and kind<3 then
                k:box(x,y+0.13,0,0.28,0.26,0.18,0xb58d5e)
                k:box(x,y+0.27,0,0.27,0.04,0.05,0xa37c50)
                k:box(x,y+0.14,0.092,0.14,0.09,0.004,white)
            elseif i<4 and kind<6 then
                k:box(x,y+0.1,0,0.34,0.2,0.36,kind==3 and 0x3f5f73 or 0x6b7377)
                k:box(x,y+0.11,0.182,0.14,0.07,0.004,white)
            end
        end
    end
end

-- Belt, phone, wallet and keys wait in a tray for the signature.
function Equipment.tray(k)
    k:box(0,0.01,0,0.46,0.02,0.32,0x59656a)
    for s=-1,1,2 do k:box(s*0.225,0.03,0,0.012,0.05,0.32,0x59656a) k:box(0,0.03,s*0.155,0.46,0.05,0.012,0x59656a) end
    k:box(-0.13,0.028,0.02,0.075,0.012,0.15,dark,12)
    k:box(0,0.032,-0.04,0.11,0.022,0.09,0x6b4127,-15)
    k:post(0.13,0.02,0.02,0.055,0.03,0x3b2a20,nil,14)
    for i=0,2 do k:box(0.04+i*0.018,0.026,0.08,0.012,0.005,0.055,0xc0b283,i*25) end
end

-- Officers leave their weapons here before they enter custody.
function Equipment.lockboxes(k)
    k:box(0,1.3,0.1,1.02,0.66,0.2,0x4b585d)
    for i=0,3 do
        for j=0,2 do
            local x,y = -0.375+i*0.25,1.09+j*0.21
            k:box(x,y,0.205,0.225,0.185,0.012,0x66757a)
            k:post(x+0.07,y-0.012,0.212,0.014,0.024,steel,nil,8)
            if (i+j*3)%4~=1 then k:box(x+0.07,y-0.04,0.222,0.012,0.05,0.006,amber) end
        end
    end
end

-- A wall bar with rings keeps one hand occupied during the paperwork.
function Equipment.bar(k,length)
    k:rod(-length/2,0.98,0.09,length/2,0.98,0.09,0.02,0xb5bcbc,8)
    for i=0,math.floor(length/1.2) do
        local x = -length/2+0.06+i*(length-0.12)/math.floor(length/1.2)
        k:box(x,0.98,0.045,0.05,0.09,0.09,steel)
    end
end

function Equipment.phone(k)
    k:box(0,1.42,0.03,0.3,0.44,0.06,steel)
    k:box(0.05,1.47,0.07,0.14,0.16,0.02,dark)
    for i=0,8 do k:box(0.01+i%3*0.04,1.43+math.floor(i/3)*0.04,0.083,0.026,0.026,0.006,white) end
    k:box(-0.09,1.44,0.09,0.05,0.24,0.05,dark)
    k:cord(0.008,steel,{-0.09,1.32,0.09, -0.1,1.12,0.11, 0.02,1.08,0.1, 0.06,1.22,0.05})
end

function Equipment.bag(k,color)
    k:box(0,0.14,0,0.56,0.24,0.26,color)
    k:box(0,0.27,0,0.5,0.05,0.2,color)
    for s=-1,1,2 do
        k:box(s*0.14,0.15,0,0.035,0.265,0.27,dark)
        k:cord(0.012,dark,{-0.14,0.27,s*0.09, -0.08,0.37,s*0.05, 0.08,0.37,s*0.05, 0.14,0.27,s*0.09})
    end
end

return Equipment
