local M = require("games.linden.scenery.materials")
local Table = require("games.linden.klint.homes.dressing.things.table")
-- What fills one board of an open shelf. The origin is the middle of its back edge, +Z the front.
local Shelves = {}
local spines = {0x7a2f2b,0x2f4b5c,0xc9b48a,0x3f5a45,0xd8cfbd,0x8a6a3c,0x46424e,0xa8553a}
local cartons = {M.soil+0xb08d5c,M.soil+0xa37f50,M.lacquer+0x5f7f86,M.lacquer+0x8f5a48}

-- Books from one end, a keepsake in the gap that they leave.
local function books(k,half,room,dice)
    local x,stop = -half+0.02,-half+2*half*dice:between(0.45,0.8)
    while x<stop do
        local w,h = dice:between(0.022,0.05),room*dice:between(0.62,0.92)
        k:box(x+w/2,h/2,0.09,w-0.003,h,0.16,dice:pick(spines))
        x = x+w
    end
    if half-x>0.2 then Table[dice:pick({"photo","plant","candle","keys"})](k:at((x+half)/2,0,0.1),dice) end
end

local function boxes(k,half,room,dice)
    local count = dice:roll(2)+1
    local w = 2*half/count
    for i=1,count do
        local h,color = room*dice:between(0.45,0.85),dice:pick(cartons)
        local x = -half+(i-0.5)*w
        k:box(x,h/2,0.13,w-0.06,h,0.24,color)
        k:box(x,h-0.02,0.13,w-0.045,0.03,0.255,color-0x0a0a0a)
        k:box(x,h*0.5,0.252,0.1,0.05,0.003,0xe6dfce)
    end
end

local function linen(k,half,_,dice)
    for s=-1,1,2 do Table.towels(k:at(s*half*0.5,0,0.13),dice) end
end

local function tins(k,half,_,dice)
    for i=1,math.floor(2*half/0.13) do
        local x,h = -half+(i-0.5)*0.13,dice:between(0.09,0.2)
        k:post(x,0,0.1+i%2*0.04,0.045,h,dice:pick({M.lacquer+0xa84a37,M.lacquer+0x54707a,M.lacquer+0xc79a4a,M.pane+0xd0ddd6}),0.045,10)
        k:post(x,h,0.1+i%2*0.04,0.047,0.014,0xb9b6a8,0.047,10)
    end
end

Shelves.home = {books,books,boxes,books}
Shelves.store = {boxes,linen,tins,boxes}
return Shelves
