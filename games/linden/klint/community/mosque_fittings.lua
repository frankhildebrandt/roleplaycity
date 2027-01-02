local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local Paint = require("games.linden.scenery.traces.paint")
local jade,gold,cedar,walnut = 0x166666,0xd7b16e,M.planks+0x905738,0x6b4029
local glaze,ivory = 0x9fc6ba,0xe9dfc8
local Fittings = {}

-- The tiled dado covers the long walls and both sides of the mihrab.
function Fittings.dado(b)
    for s=-1,1,2 do
        b:box(s*12.87,0.83,-15.2,0.05,1.38,19.4,glaze)
        b:box(s*12.85,1.55,-15.2,0.09,0.07,19.4,gold)
        b:box(s*12.85,0.1,-15.2,0.08,0.2,19.4,jade)
        b:box(s*7.45,0.83,-24.87,10.9,1.38,0.05,glaze)
        b:box(s*7.45,1.55,-24.85,10.92,0.07,0.09,gold)
        b:box(s*7.45,0.1,-24.85,10.91,0.2,0.08,jade)
    end
end

-- Two turned squares form each star. Small diamonds fill the joints between them.
local function tiles(k,width,bottom,rows)
    local count = math.floor(width/0.45)
    for row=0,rows-1 do
        for i=0,count-1 do
            local x,y = (i-(count-1)/2)*0.45,bottom+0.225+row*0.45
            local color = (i+row)%2==0 and jade or 0x2c7f8a
            Paint.face(k,x,y,0.002,0.27,0.27,color)
            Paint.face(k,x,y,0.003,0.27,0.27,color,45)
            Paint.face(k,x,y,0.004,0.12,0.12,(i+row)%2==0 and gold or ivory,45)
            if i>0 then Paint.face(k,x-0.225,y,0.002,0.1,0.1,ivory,45) end
        end
    end
end

-- Stars on the dado and on the washing screens share one pattern.
function Fittings.mosaic(k)
    tiles(k:at(0,0,-24.515),2.25,0.12,7)
    for s=-1,1,2 do
        for i=0,2 do tiles(k:at(s*12.843,0,-9.4-i*5.2,-s*90),4.6,0.2,3) end
        tiles(k:at(s*12.843,0,-23.5,-s*90),2.2,0.2,3)
        tiles(k:at(s*7.45,0,-24.843),10.8,0.2,3)
        tiles(k:at(s*10.86,0,-9.702),3.9,0.78,3)
        tiles(k:at(s*10.86,0,-9.857,180),3.9,0.3,4)
        tiles(k:at(s*8.822,0,-8.66,-s*90),2.1,0.3,4)
        tiles(k:at(s*8.978,0,-8.66,s*90),2.1,0.3,4)
        k:box(s*8.9,2.29,-8.66,0.2,0.07,2.3,gold)
        k:box(s*10.86,2.29,-9.78,4.1,0.07,0.2,gold)
    end
end

-- A row of woven niches faces the mihrab. Every worshipper has one.
function Fittings.niches(k)
    for row=0,8 do
        local z = -7.18-row*1.74
        for i=-12,12 do
            local x = i*0.67
            Paint.sheet(k,x,0.033,z+0.2,0.46,1,0x246f66)
            k:tri(x-0.23,0.033,z-0.3,x+0.23,0.033,z-0.3,x,0.033,z-0.62,0x246f66)
            Paint.sheet(k,x,0.0345,z+0.28,0.3,0.7,0x1d5b55)
            k:tri(x-0.15,0.0345,z-0.07,x+0.15,0.0345,z-0.07,x,0.0345,z-0.3,0x1d5b55)
        end
    end
end

local leathers = {0x2a2422,0x6b452e,0x3c4654,0xd8d2c6,0x8a3a30,0x4f5f49}

-- The heel stands at the front edge, as left by the owner.
local function shoe(k,x,y,z,color)
    k:box(x,y+0.01,z,0.082,0.02,0.25,0xcfc7b6)
    k:bevel(x,y+0.05,z+0.065,0.078,0.065,0.11,color,0.018)
    k:bevel(x,y+0.038,z-0.055,0.082,0.042,0.14,color,0.018)
    k:box(x,y+0.083,z+0.07,0.05,0.004,0.075,0x1a1716)
end

-- Open shelves with a tall back. Local +Z faces the bench.
function Fittings.shoeRack(k,seed)
    for i=0,4 do k:box((i-2)*0.87,0.79,0,0.045,1.58,0.55,cedar) end
    k:box(0,0.79,-0.257,3.52,1.58,0.03,walnut)
    k:box(0,1.6,0,3.62,0.05,0.6,cedar)
    for row=0,3 do k:box(0,0.09+row*0.37,0,3.5,0.03,0.52,cedar) end
    if k.detail>0 then return end
    for i=0,3 do
        k:box((i-1.5)*0.87,0.84,-0.28,0.76,1.3,0.02,cedar)
        Hall.arch(k,(i-1.5)*0.87,0.98,-0.29,0.28,0.36,0.022,gold)
        for s=-1,1,2 do k:box((i-1.5)*0.87+s*0.28,0.64,-0.29,0.03,0.68,0.02,gold) end
    end
    for row=0,3 do
        for i=0,11 do
            local n = i*5+row*7+seed
            if n%13<8 then
                local x = (math.floor(i/3)-1.5)*0.87+(i%3-1)*0.27
                for s=-1,1,2 do shoe(k,x+s*0.052,0.107+row*0.37,0.05+n%3*0.012,leathers[n%#leathers+1]) end
            end
        end
    end
end

-- The stairs rise towards a small canopy. Local origin is the foot, negative Z climbs.
function Fittings.minbar(k)
    for i=1,4 do
        k:box(0,i*0.14,0.09-i*0.47,1.22,i*0.28,0.47,cedar)
        k:box(0,i*0.28+0.006,0.09-i*0.47,0.82,0.012,0.47,0x1d5b55)
    end
    for s=-1,1,2 do
        k:box(s*0.64,1.55,-0.05,0.13,3.1,0.13,cedar)
        k:box(s*0.64,1.5,-2.24,0.12,3,0.32,cedar)
        k:post(s*0.64,1.1,-1.86,0.05,1.9,cedar,nil,10)
        for i=1,4 do
            k:box(s*0.6325,i*0.14,0.09-i*0.47,0.045,i*0.28,0.46,walnut)
            k:loop(s*0.665,i*0.14,0.09-i*0.47,0.006,i*0.1,0.014,gold,true,4)
        end
    end
    k:box(0,1.55,-2.34,1.2,3,0.06,jade)
    k:box(0,3.05,-0.05,1.5,0.14,0.2,cedar)
    Hall.arch(k,0,2.45,-0.05,0.56,0.5,0.04,gold)
    k:box(0,3.05,-2.1,1.5,0.12,0.72,cedar)
    k:post(0,3.11,-2.1,0.56,0.9,jade,0.03,8)
    k:post(0,4,-2.1,0.02,0.24,gold,nil,6)
    k:oval(0,4.28,-2.1,0.05,0.05,0.05,10,gold)
end

-- Books stand with their spines out. Two reading stands wait on the carpet.
function Fittings.bookcase(k)
    for s=-1,1,2 do k:box(s*1.18,0.9,0.16,0.05,1.8,0.32,cedar) end
    k:box(0,0.9,0.01,2.36,1.8,0.02,walnut)
    for row=0,4 do k:box(0,0.04+row*0.43,0.16,2.36,0.035,0.32,cedar) end
    for row=0,3 do
        for i=0,39 do
            local n = i*7+row*11
            if n%19>3 then
                local h = 0.25+n%3*0.02
                k:box(-1.11+i*0.0565,0.06+row*0.43+h/2,0.17,0.048,h,0.19,({jade,0x6d2f2b,0x24384a,0x6b5a2e})[n%4+1])
                if row>0 then k:box(-1.11+i*0.0565,0.06+row*0.43+h*0.72,0.267,0.049,0.016,0.004,gold) end
            end
        end
    end
end

function Fittings.stand(k)
    for s=-1,1,2 do
        k:rod(s*0.13,0,0.13,-s*0.13,0.26,0.13,0.014,walnut,5)
        k:rod(s*0.13,0,-0.13,-s*0.13,0.26,-0.13,0.014,walnut,5)
        k:tri(0,0.15,-0.15,0,0.15,0.15,s*0.16,0.27,0.15,ivory)
        k:tri(0,0.15,-0.15,s*0.16,0.27,0.15,s*0.16,0.27,-0.15,ivory)
        k:tri(0,0.15,-0.15,s*0.16,0.27,0.15,0,0.15,0.15,ivory)
        k:tri(0,0.15,-0.15,s*0.16,0.27,-0.15,s*0.16,0.27,0.15,ivory)
        for i=0,5 do
            k:rod(s*0.04,0.184,-0.1+i*0.04,s*0.13,0.252,-0.1+i*0.04,0.0025,0x4b463c,3)
        end
    end
end

-- Taps, soap and towels at the washing places.
function Fittings.washing(k,s)
    k:box(s*11.05,0.84,-9.69,2.93,0.05,0.05,0xb1bab9)
    for i=-1,1 do
        local x = s*(11.05+i*0.95)
        k:bevel(x+0.3,0.4,-9.36,0.09,0.035,0.06,0xe9dfc8,0.012)
        k:post(x,0.35,-9.34,0.05,0.004,0x6f7a7a,nil,10)
    end
    for i=0,2 do
        k:rod(s*8.985,1.66,-7.95-i*0.5,s*9.05,1.66,-7.95-i*0.5,0.012,gold,6)
        k:box(s*9.03,1.38,-7.95-i*0.5,0.05,0.56,0.2,i==1 and 0x8fb5a5 or ivory)
    end
end

return Fittings
