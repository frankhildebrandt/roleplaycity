local Materials = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local Borders = {}
local boards = Materials.palette(Materials.planks, {0xe3debd, 0x356156, 0x80999a, 0x975947})
local bricks = Materials.palette(Materials.salt, {0x8d4936, 0x9d503c, 0xa9644b, 0x88473b})
local coping = Materials.concrete + 0xc4b698
local hinge = Materials.iron + 0x32484b

local function pier(k, x, y, stone, color)
    local w = stone and 0.32 or 0.22
    k:box(x,y+0.46,0, w,1.36,w,color)
    k:box(x,y+1.153,0, w+0.046,0.073,w+0.046,stone and coping or hinge)
    if k.detail == 0 then
        k:box(x,y+0.04,0, w+0.026,0.29,w+0.026,C.stone)
        k:box(x,y+1.212,0, w-0.028,0.046,w-0.028,color)
    end
end

-- Gate leaves are hinged inward. The diagonal brace runs from the lower hinge to the latch.
function Borders.gate(k, site, height)
    local postX, half = site.wing+0.21, site.wing/2
    local paint = boards[site.seed%#boards+1]
    local frame = site.stone and hinge or paint
    local post = site.stone and bricks[site.seed%#bricks+1] or paint
    for s = -1, 1, 2 do
        local y = height(site:point(s*postX, 0))-k.y
        pier(k, s*postX, y, site.stone, post)
        local leaf = k:at(s*(site.wing+0.06), y, -0.15-half, s*90)
        for _, h in ipairs({0.24, 0.84}) do
            leaf:box(0,h,0, site.wing-0.02,0.072,0.077,frame)
            if k.detail == 0 then leaf:box((0.11-half)*s,h,0.051, 0.23,0.055,0.027,hinge) end
        end
        if k.detail < 2 then
            local count = math.ceil(site.wing / (k.detail == 0 and 0.155 or 0.25))
            for i = 1, count do
                local x = ((i-0.5)/count-0.5)*(site.wing-0.04)
                local h = 0.94 - 0.09*(x/half)^2
                leaf:box(x,0.11+h/2,-0.047, site.stone and 0.036 or 0.103,h,0.039,frame)
            end
            leaf:rod(s*(0.08-half),0.24,0.02, s*(half-0.08),0.84,0.02, 0.034,frame)
            leaf:box(s*(half-0.09),0.76,0.047, 0.068,0.18,0.064,C.copper)
        end
        if k.detail == 0 and s == 1 then
            local face = site.stone and 0.169 or 0.119
            k:box(s*postX,y+0.84,face, 0.21,0.13,0.035,hinge)
            Paint.face(k,s*postX,y+0.84,face+0.023, 0.15,0.073,C.paper)
            Paint.face(k,s*postX,y+0.845,face+0.027, 0.103,0.013,C.coal)
        end
    end
end

local function wall(k, width, color, index)
    k:box(0,0.154,0, width,0.82,0.25,color)
    k:box(0,0.583,0, width,0.074,0.31,coping)
    if k.detail == 2 then return end
    k:box(-width/2+0.15,0.322,0, 0.32,0.96,0.32,color)
    k:box(-width/2+0.15,0.822,0, 0.36,0.095,0.36,coping)
    if k.detail == 0 then
        k:box(0,0.01,0, width-0.024,0.24,0.273,C.stone)
        if index%3 == 1 then
            Paint.face(k,width*0.14,0.283,0.127, 0.234,0.059,0x793f35)
            k:tri(0.081,0.53,0.128, 0.218,0.52,0.128, 0.136,0.321,0.128,0x87513d)
            Paint.face(k,-0.176,0.069,0.14, 0.315,0.042,0x627047,6)
        end
    end
end

local function fence(k, width, color, index, open)
    local post = width/2-0.062
    k:box(-post,0.388,0, 0.124,1.18,0.125,color)
    for _, h in ipairs({0.29, 0.763}) do
        k:box(0,h,-0.032, width,open and 0.122 or 0.081,0.064,color)
    end
    if open or k.detail == 2 then return end
    local count = math.floor(width/(k.detail == 0 and 0.178 or 0.29))
    for i = 1, count do
        local x = (i/(count+1)-0.5)*width
        local h = 0.887 + 0.057*math.cos(x*3.1)
        local worn = (index+i*7)%13 == 0
        k:box(x,0.077+h/2,0.025, 0.108,h,0.05, worn and color-0x161713 or color)
        if k.detail == 0 and worn then
            Paint.face(k,x,0.307,0.052, 0.064,0.12,0x97795d,4)
        end
    end
end

-- Individual bays follow the slope while keeping the coping and the horizontal rails level.
function Borders.run(k, site, height)
    local masonry = site.kind == "wall"
    local palette = masonry and bricks or boards
    local color = site.kind == "rail" and C.oak or palette[site.paint%#palette+1]
    local n = math.ceil(site.width/(masonry and 2.85 or 2.1))
    local width = site.width/n
    for i = 1, n do
        local u = (i-(n+1)/2)*width
        local part = k:at(u, height(site:point(u,0))-k.y, 0)
        if masonry then
            wall(part, width, color, site.seed+i)
        else
            fence(part, width, color, site.seed+i, site.kind == "rail")
        end
        if i == n then
            local size = masonry and 0.32 or 0.124
            local endX = (width-size)/2+(masonry and 0.01 or 0)
            part:box(endX,0.32,0, size,masonry and 0.94 or 1.31,size,color)
            if masonry then part:box(endX,0.815,0, 0.36,0.095,0.36,coping) end
        end
    end
end

return Borders
