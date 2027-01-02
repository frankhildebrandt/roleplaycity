local Operations = require("games.linden.klint.kcpd.operations")
local Patrol = require("games.linden.klint.kcpd.patrol")
local Command = require("games.linden.klint.kcpd.command")
local Finish = require("games.linden.klint.kcpd.finish")
local Safety = require("games.linden.klint.fitout.safety")
local M = require("games.linden.scenery.materials")
local stone, navy, steel = 0xdbd6c9, 0x203646, 0x333e42
local oak, brass = M.planks+0x77523c, 0xb18a54
local height = 4.25

-- Side rooms open on a continuous gallery that widens around the lift core.
local wings = {
    {
        {{0,10,"Patrol Office"}, {18,21.5,"Locker Room",true,12.5}, {25,26.8,"WC  /  Shower",true,10}, {31,35,"Fitness"}},
        {{0,10,"Staff Kitchen"}, {18,21.5,"Armory",true,12.5}, {25,26.8,"WC  /  Shower",true,10}, {31,35,"Boxing"}},
    },
    {
        {{4,10,"Investigations"}, {16,20,"Patrol"}, {24,28,"Detectives"}, {32,37,"Staff Lounge"}},
        {{4,10,"Conference"}, {16,18,"WC",true}, {20,22,"WC",true},
         {24,28,"Traffic"}, {32,35.5,"Special Ops"}, {39,42.5,"Standards"}},
    },
    [5] = {
        {{4,13,"Forensic Lab"}, {22,28,"Photo Lab"}, {35,40,"Evidence",true}},
        {{4,14,"Briefing Room"}, {25,27,"WC",true}, {29,31,"WC",true}, {33,38,"Planning"}},
    },
}

-- Low sills and glazed panels let the light reach the corridor from both facades.
local function bay(b,x,a,c,private)
    local z, length = (a+c)/2, c-a
    if private then
        b:solid(x,height/2,z,0.16,height,length)
        b:box(x,(height+1.04)/2,z,0.16,height-1.04,length,stone)
        b:box(x,0.52,z,0.185,1.04,length,navy)
        b:box(x,1.055,z,0.2,0.03,length,brass)
        return
    end
    b:wall(x,0.43,z,0.16,0.86,length,navy)
    b:wall(x,2.18,z,0.04,2.64,length,M.pane+0xdce9ed)
    b:box(x,0.872,z,0.19,0.045,length+0.01,brass)
    b:box(x,3.875,z,0.16,0.75,length,stone)
    local n = math.ceil(length/2.5)
    for i=0,n do
        b:box(x,2.18,a+i*length/n,0.106,2.64,0.068,steel)
    end
end

local function doorway(b,side,r,finish)
    local start,z,name,private = unpack(r)
    local wash = name:find("WC")
    local x, w = side*4.5, wash and 1.30 or 1.65
    for s=-1,1,2 do
        local edge = z+s*w/2
        if s<0 then bay(b,x,start,edge,private) else bay(b,x,edge,finish,private) end
        b:box(x,1.23,edge+s*0.04,0.25,2.46,0.12,steel)
    end
    b:box(x,3.35,z,0.16,1.8,w,stone)
    b:box(x,2.79,z,0.28,0.64,w+1.15,navy)
    b:box(x,2.5,z,0.29,0.03,w+1.16,brass)
    b:sign(name,x-side*0.15,2.8,z,0.216,-side*90,0xffedc4)
    b:door(x,z,w,-side*90,wash and "privacy" or "steel")
end

local function washroom(b,z,depth)
    local rear = z+depth/2-0.09
    b:wall(8.5,height/2,z,0.16,height,depth,0x9db5b1)
    b:prop("polizei_wc",7.94,z,-90)
    b:prop("polizei_papierhalter",8.41,z+0.55,-90,0.65)
    b:prop("krankenhaus_haltegriff",8.41,z,-90,1.14)
    b:prop("polizei_waschbecken",6.1,rear-0.3,180)
    b:prop("polizei_spiegel",6.1,rear,180,1.18)
    b:prop("krankenhaus_spender",6.75,rear,180,1.28)
    b:prop("autohaus_treteimer",7.36,rear-0.32,180)
    b:box(6.5,4.14,z,1.6,0.1,0.42,0x01fff4dd)
    b:light(6.5,3.67,z,4.3,0xfff3db,0.83)
end

-- Offices get carpet, laboratories and stores pale sheet flooring. Sport floors bring their own.
local function surfaces(b,side,r,a,finish,width)
    local near,far,name = 4.6,(r[5] or width)-0.24,r[3]
    if name:find("Fitness") or name:find("Boxing") then return end
    local back,front = math.max(a+0.1,width==18 and 0.24 or 4.24),math.min(finish-0.1,width==18 and 49.76 or 45.76)
    local left,right = math.min(side*near,side*far),math.max(side*near,side*far)
    local sheet = r[4] or name:find("Lab") or name:find("Kitchen")
    Finish.ceiling(b,left,back,right,front)
    Finish.floor(b,left,back,right,front,sheet and 0x8e948d or 0x69716e,sheet and 0x6e7876 or 0x444e50)
end

-- The two small washrooms share a wet wall. The bay behind them is part of the adjoining room.
local function wing(b,rows,side,level)
    local width = level==1 and 18 or 14
    for i,r in ipairs(rows) do
        local a = r[1]
        local finish = rows[i+1] and rows[i+1][1] or level==1 and 50 or 46
        doorway(b,side,r,finish)
        surfaces(b,side,r,a,finish,width)
        if i>1 then
            local endpoint = r[3]=="WC" and 8.5 or rows[i-1][5] or width
            local x,w = side*(4.5+endpoint)/2,endpoint-4.5
            b:solid(x,height/2,a,w,height,0.16)
            b:box(x,(height+1.045)/2,a,w,height-1.045,0.16,stone)
            b:box(x,0.088,a,w,0.176,0.189,steel)
            b:box(x,0.61,a,w,0.87,0.178,0x455b62)
            b:box(x,1.055,a,w+0.01,0.03,0.192,brass)
        end
        if r[3]=="WC" then
            washroom(b,r[2],finish-a)
        elseif level~=1 or a==18 then
            local count = math.ceil((finish-a)/8)
            for j=1,count do
                local z = a+(j-0.5)*(finish-a)/count
                local x = side*(4.5+(r[5] or width))/2
                b:box(x,4.12,z,4.8,0.15,0.45,steel)
                b:box(x,4.03,z,4.64,0.045,0.36,0x01fff8e6)
                b:light(x,3.68,z,8.5,level==5 and 0xeff8ff or 0xffe6c6,1.02)
            end
        end
    end
end

return function(b,level)
    if level==6 then return require("games.linden.klint.kcpd.executive")(b) end
    local start = level==1 and 0 or 4
    for side=-1,1,2 do
        wing(b,wings[level][side<0 and 1 or 2],side,level)
        b:box(side*2.88,4.16,25,0.38,0.16,50-2*start,oak)
        b:box(side*2.88,4.07,25,0.068,0.026,50-2*start,0x01ffdda1)
        b:box(side*2.46,0.009,25,0.052,0.009,50-2*start,brass)
        b:prop("krankenhaus_gruenpflanze",side*3.65,start+1.28,0)
        b:prop("krankenhaus_gruenpflanze",side*3.65,48.72-start,0)
    end
    Finish.gallery(b,start+2.5,30)
    Safety.exit(b,0,2.86,31.86,180)
    for _,z in ipairs({10,17,28,39}) do b:light(0,3.7,z,7.8,0xfff1de,0.85) end
    if level==1 then Patrol(b) elseif level==2 then Command(b) else Operations(b) end
end
