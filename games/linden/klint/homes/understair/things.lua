local M = require("games.linden.scenery.materials")
local Things = {}
local spines = {0x7a2f2b,0x2f4b5c,0xc9b48a,0x3f5a45,0xd8cfbd,0x8a6a3c,0x46424e,0xa8553a}
local cloth = {M.wool+0xb9ab94,M.wool+0x6f8288,M.wool+0xd9d0bf,M.wool+0x9a5f4a}
local wicker,rim,inside = M.wool+0xa98556,M.wool+0x86643d,0x3a2c1e

local function vary(seed,i,count) return math.floor((seed*0.618+i*0.7549+i*i*0.5698)%1*count) end

-- A row of books of different sizes that leaves some of the shelf empty.
function Things.books(box,s)
    local at,stop,i = s.from+0.015,s.from+(s.to-s.from)*(0.62+vary(s.seed,1,4)*0.09),0
    while true do
        i = i+1
        local w = 0.022+vary(s.seed,i,5)*0.006
        if at+w>stop then return end
        local h,d = math.min(0.3,s.room*(0.62+vary(s.seed,i,7)*0.035)),0.15+vary(s.seed,i,4)*0.012
        box(at+w/2,s.y+h/2,0.07+d/2,w-0.002,h,d,spines[vary(s.seed,i,#spines)+1])
        at = at+w
    end
end

function Things.blankets(box,s)
    local w,h = math.min(0.42,s.to-s.from-0.05),0.065
    for i=1,math.min(3,math.floor((s.room-0.06)/h)) do
        box((s.from+s.to)/2+vary(s.seed,i,3)*0.006-0.006,s.y+(i-0.5)*h,0.19,w-vary(s.seed,i,4)*0.01,h-0.004,0.26,cloth[vary(s.seed,i,#cloth)+1])
    end
end

local function basket(box,x,y,w,h)
    box(x,y+h/2,0.19,w,h,0.27,wicker)
    box(x,y+h-0.01,0.19,w+0.016,0.03,0.286,rim)
    box(x,y+h+0.006,0.19,w-0.03,0.004,0.24,inside)
    box(x,y+h*0.66,0.053,0.1,0.03,0.006,inside)
end

function Things.basket(box,s)
    basket(box,(s.from+s.to)/2,s.y,math.min(0.44,s.to-s.from-0.06),math.min(0.24,s.room-0.07))
end

-- As many baskets side by side as the shelf has room for.
function Things.baskets(box,s)
    local count = math.max(1,math.floor((s.to-s.from)/0.44))
    local w = (s.to-s.from)/count
    for i=1,count do basket(box,s.from+(i-0.5)*w,s.y,w-0.06,math.min(0.24,s.room-0.07)) end
end

return Things
