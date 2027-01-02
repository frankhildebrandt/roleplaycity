local M = require("games.linden.scenery.materials")
local floor = math.floor
-- Shelves and wares of Tansy Drugs. Local +Z faces the customer.
local Goods = {}
local cream,amber = 0xf3e9d8,0x8a4a1c
local paints = {0x472443,0xf5cb45,0x3f8f93,0xf3e9d8,0xc4553e,0x8fb7a1,0x6e4b86,0xe9a06a}
local cough = {0xb8402f,0x2f7f8a,0xd08a24,0x6e4b86}

function Goods.bottle(k,x,y,z,n)
    local color = cough[n%#cough+1]
    k:post(x,y,z,0.04,0.16,color,nil,8)
    k:post(x,y+0.16,z,0.036,0.05,color,0.016,8)
    k:post(x,y+0.21,z,0.02,0.03,cream,nil,8)
end

local function jar(k,x,y,w,h,color)
    k:post(x,y,0,w*0.4,h*0.78,color,nil,8)
    k:post(x,y+h*0.78,0,w*0.42,h*0.16,cream,nil,8)
end

local function carton(k,x,y,w,h,color)
    k:box(x,y+h/2,0,w-0.012,h,0.16,color)
    if k.detail==0 then k:box(x,y+h*0.6,0.082,w-0.04,h*0.3,0.004,color==cream and paints[1] or cream) end
end

-- The same article stands three times in a row, like on any well kept shelf.
local function facing(k,width,y,seed,medicine)
    local x,i = -width/2+0.05,seed*17
    while true do
        local sort = floor(i/3)
        local w,h = 0.11+0.02*(sort*7%4),0.14+0.03*(sort*5%4)
        if x+w>width/2-0.04 then return end
        local round = sort%(medicine and 2 or 4)==1
        local color = medicine and (round and amber or sort%3==0 and paints[3] or cream) or paints[sort%#paints+1]
        if round then jar(k,x+w/2,y,w,h,color) else carton(k,x+w/2,y,w,h,color) end
        x,i = x+w+(i%3==2 and 0.025 or 0),i+1
    end
end

function Goods.rack(k,width,levels,height,color,seed)
    k:box(0,height/2,-0.1,width-0.06,height,0.04,cream)
    for s=-1,1,2 do k:box(s*(width/2-0.015),height/2,0.02,0.03,height,0.26,color) end
    local medicine = seed=="medicine"
    for n,y in ipairs(levels) do
        k:box(0,y-0.015,0.02,width-0.06,0.03,0.26,cream)
        k:box(0,y-0.015,0.155,width-0.06,0.045,0.01,color)
        facing(k,width-0.08,y,(medicine and 3 or seed%7)+n*5,medicine)
    end
end

-- Ice cream, sauce and a cherry in a footed glass.
function Goods.sundae(k,n)
    k:post(0,0,0,0.05,0.012,0xdfeaea,nil,12)
    k:post(0,0.012,0,0.012,0.05,0xdfeaea)
    k:post(0,0.06,0,0.03,0.12,n%2==0 and 0xf0b8b4 or 0xf6e3b4,0.058,12)
    k:oval(0,0.2,0,0.055,0.05,0.055,10,cream)
    k:oval(0,0.235,0,0.034,0.022,0.034,8,n%2==0 and 0x5b3020 or 0xb8402f)
    k:oval(0,0.262,0,0.014,0.014,0.014,6,0xc01f2a)
end

function Goods.bag(k)
    k:box(0,0.12,0,0.19,0.24,0.1,M.wear+0xe9dcc4)
    k:box(0,0.225,0.052,0.19,0.03,0.006,0x472443)
    k:box(0.03,0.13,0.053,0.08,0.05,0.004,0xf5cb45)
end

return Goods
