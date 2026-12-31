local M = require("games.linden.scenery.materials")
local Marks = require("games.linden.klint.clubs.marks")
local Paint = require("games.linden.scenery.traces.paint")
local Trim = {}
local copper,gold = M.iron+0xa86c43,M.lacquer+0xc59b5d
local iron,steel = M.iron+0x303038,M.iron+0x726963

-- A brass arch frames each sconce on one side of the hall. The bottom rail runs just below the backs of the sofas.
function Trim.boxes(k,rows,s)
    k:bevel(s*6.959,0.65,-9.7,0.082,0.92,7.6,M.planks+0x52242a,0.017)
    k:rod(s*6.908,1.103,-13.5,s*6.908,1.103,-5.9,0.031,copper,8)
    local n = k.detail==0 and 16 or 8
    for _,z in ipairs(rows) do
        local f = k:at(s*6.96,0,z,-s*90)
        local x,y = 1.24,2.1
        for i=1,n do
            local a = i*math.pi/n
            local u,v = 1.24*math.cos(a),2.1+1.12*math.sin(a)
            f:tri(0,2.1,0.014,x,y,0.014,u,v,0.014,M.wear+0x65182b)
            f:rod(x,y,0.039,u,v,0.039,0.027,copper,6)
            x,y = u,v
        end
        Paint.face(f,0,1.6,0.014,2.48,1,M.wear+0x65182b)
        for t=-1,1,2 do f:post(t*1.24,1.1,0.039,0.027,1,copper) end
    end
end

-- Power comes down the old brick pier. Rubber covers bridge the cable runs behind the stacks.
function Trim.power(k,stacks)
    k:rod(6.928,3.31,-13.1,6.928,3.31,-1.23,0.054,iron,8)
    for _,z in ipairs(stacks) do
        local rack = z< -10
        local y,run = rack and 1.64 or 1.1,rack and 1.51 or 2.39
        k:bevel(4.91,3.62,z,4.18,0.23,0.2,iron,0.028)
        k:post(6.928,0.02,z,0.04,3.59,steel,nil,8)
        k:bevel(6.91,y,z,0.19,0.44,0.32,iron,0.031)
        k:bevel(4.565+run/2,0.026,z,run,0.032,0.158,M.wear+0x1e1e25,0.05,0.014)
        if k.detail==0 then
            k:rod(6.82,y,z,6.766,y,z,0.094,steel,12)
            k:rod(6.77,y,z,6.74,y,z,0.064,iron,12)
            k:cord(0.018,iron,{6.74,y,z,6.686,y-0.04,z,6.652,y-0.112,z,6.72,rack and 1.254 or 0.044,z})
            for i=1,5 do k:post(6.928,0.52*i,z,0.054,0.041,iron) end
            for i=1,math.floor(run/0.22) do Paint.sheet(k,4.55+i*0.22,0.043,z,0.028,0.102,0x927c54,19) end
        end
    end
end

-- The coffer above the chandelier follows the outer brass band of the parquet.
function Trim.salon(k,green)
    local n = k.detail==0 and 48 or 24
    k:post(0,3.689,-9,3.21,0.061,gold,3.26,n)
    k:post(0,3.665,-9,3.159,0.024,green,nil,n)
    k:post(0,3.646,-9,1.83,0.019,gold,nil,n)
    k:post(0,3.63,-9,1.776,0.016,green,nil,n)
    for s=-1,1,2 do
        k:bevel(s*6.949,0.632,-9,0.1,0.86,17.94,M.planks+0x3f261c,0.013)
        k:rod(s*6.901,1.071,-17.94,s*6.901,1.071,-0.06,0.029,gold,8)
        if k.detail==0 then
            for i=1,11 do k:post(s*6.899,0.221,-1.5*i,0.014,0.804,gold) end
        end
    end
    local f = k:at(4.32,2.05,-17.956)
    for i=-5,5 do
        local h = 2.26-0.31*math.abs(i)
        f:post(i*0.36,-h/2,0,0.047,h,gold,nil,8)
    end
    f:rod(0,0,0.035,0,0,0.094,0.74,gold,n)
    f:rod(0,0,0.09,0,0,0.111,0.699,green,n)
    Marks.finch(f:at(0,0,0.127),gold)
end

return Trim
