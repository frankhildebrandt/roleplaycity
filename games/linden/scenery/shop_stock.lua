local Kit = require("games.linden.scenery.traces.kit")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local origin = {x = 0, z = 0}
local paper, gold = M.plaster + 0xe7d8b8, M.lacquer + 0xd3994e
local bindings = {
    Atelier = {offset = 0, 0xc86442, 0x26767b, 0xe9bd58, 0x873f55, 0xb5c09b},
    Druckerei = {offset = 5, 0x393e47, 0x875041, 0xc2a984, 0x67474a, 0x4a6171, 0xe1d2b4},
    Buchladen = {offset = 10, 0xa6463e, 0x44655b, 0xd49d50, 0x3e5976, 0x905669, 0x77989a},
    Lesesaal = {offset = 17, library = true, 0x36554f, 0x633f44, 0x624b3e, 0x344962},
}
-- Number of books resting against the left and right divider of each bay.
local runs = {
    {4,5}, {1,6}, {4,1}, {5,3}, {3,5}, {6,0}, {2,3}, {4,3}, {2,6}, {4,1},
    {3,2}, {0,7}, {5,1}, {7,2}, {2,4}, {3,2}, {4,5}, {2,4}, {1,5}, {4,0},
}
local jars = {0xb26c43, 0xe9d5a5, 0x6a8f80}
local empty = {6, 9}
local widths = {0.037, 0.219, 0.106, 0.206, 0.152, 0.062, 0.204, 0.132, 0.096, 0.227, 0.168}

local function panel(k, x, z, u, v, h, color)
    k:tri(x,0,z, u,0,v, u,h,v, color)
    k:tri(x,0,z, u,h,v, x,h,z, color)
end

-- The cut paper ends where the cloth wraps around the spine. Reverse the winding underneath.
local function pages(k, a, b, y, d, r, color, pair)
    local z = d - math.abs(r)
    k:tri(a,y,0, a,y,z, b,y,z, paper)
    k:tri(a,y,0, b,y,z, b,y,0, paper)
    if pair then
        k:tri(a,y,z, a+r,y,d, 0,y,z, color)
        k:tri(0,y,z, b-r,y,d, b,y,z, color)
    else
        k:tri(a,y,z, a+r,y,d, b-r,y,d, color)
        k:tri(a,y,z, b-r,y,d, b,y,z, color)
    end
end

-- Two matching volumes share the paper block. Fold their spines back into the seam.
local function book(k, w, h, d, color, pair)
    local r = math.min(0.018, w*0.14)
    local a, b, z = -w/2, w/2, d - r
    panel(k, a,0, a,z, h,color)
    panel(k, a,z, a+r,d, h,color)
    if pair then
        panel(k, a+r,d, 0,z, h,color)
        panel(k, 0,z, b-r,d, h,color)
    else
        panel(k, a+r,d, b-r,d, h,color)
    end
    panel(k, b-r,d, b,z, h,color)
    panel(k, b,z, b,0, h,color)
    pages(k, a, b, h, d, r, color, pair)
    if k.roll then pages(k, b, a, 0, d, -r, color, pair) end
end

-- Build inwards from the divider. The last volume can lean on its neighbour across the full depth.
local function books(g, y, edge, side, count, seed, stock)
    for i = 1, count do
        local n = seed*13 + side*i*7
        local roll, c, s = nil, 1, 0
        if i == count and seed%3 == 0 then
            roll = -side*(0.21 + 0.045*(n%4))
            c, s = math.cos(roll), math.sin(roll)
        end
        local w, d = widths[n%#widths + 1], 0.231 + 0.024*(n%4)
        local h = roll and 0.31 or 0.327 + 0.026*(n%5)
        local span = w*c + h*math.abs(s)
        local x = edge - side*span/2 + h*s/2
        local k = Kit.new(g, origin, {x = x, y = y + w*math.abs(s)/2, z = -10.175, yaw = 0, roll = roll})
        local tint = stock[(stock.library and seed or n + count)%#stock + 1]
        local finish = not stock.library and n%4 == 0 and M.lacquer or M.plaster
        local pair = w >= 0.20
        book(k, w, h, d, finish + tint, pair)
        if not pair then
            if stock.library then
                Paint.face(k, 0, 0.064, d + 0.002, w*0.63, 0.046, paper)
            elseif n%3 == 0 then
                Paint.face(k, 0, h*0.74, d + 0.002, w*0.69, 0.018, gold)
            end
        end
        edge = edge - side*span
    end
end

-- Join the tapered jar and rolled lid at one rim. The board closes the bottom.
local function jar(k, h, color)
    local lid, top = M.lacquer + 0x584336, h + 0.026
    local x, z = 0, 1
    for i = 1, 8 do
        local u, v = math.sin(i*math.pi/4), math.cos(i*math.pi/4)
        k:tri(x*0.112,0,z*0.112, u*0.112,0,v*0.112, u*0.12,h,v*0.12, color)
        k:tri(x*0.112,0,z*0.112, u*0.12,h,v*0.12, x*0.12,h,z*0.12, color)
        k:tri(x*0.12,h,z*0.12, u*0.12,h,v*0.12, u*0.094,top,v*0.094, lid)
        k:tri(x*0.12,h,z*0.12, u*0.094,top,v*0.094, x*0.094,top,z*0.094, lid)
        k:tri(x*0.094,top,z*0.094, u*0.094,top,v*0.094, 0,top,0, lid)
        x, z = u, v
    end
end

return function(g, x, y, title, row)
    if title == "Rösterei" then
        for i = 1, 12 do
            if i ~= empty[row] then
                local px = x - 3.6 + (i - 1)*0.65
                local k = Kit.new(g, origin, {x = px, y = y, z = -10.04, yaw = 0})
                jar(k, 0.19 + 0.055*((i + row)%4), jars[(i + row)%3 + 1])
            end
        end
        return
    end
    local stock = bindings[title]
    for bay = 1, 4 do
        local seed = stock.offset + (row - 1)*4 + bay
        local groups = runs[(seed - 1)%#runs + 1]
        local center = x + (bay - 2.5)*2.06
        books(g, y, center - 0.985, -1, groups[1], seed, stock)
        books(g, y, center + 0.985, 1, groups[2], seed + 1, stock)
    end
end
