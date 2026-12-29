local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Guide = {}
local boards = {}
local iron, zinc = M.iron+0x353c3b,M.iron+0x777a72
local enamel, ink = M.iron+0x17403b,0x18e1decb

-- Face approaching traffic. The cantilever reaches only across its own carriageway.
local function add(x,z,yaw,left,straight,right)
    local board = {x=x,y=9,z=z,yaw=yaw,rows={}}
    for _, row in ipairs({{left,-1},{straight,0},{right,1}}) do
        if row[1] then board.rows[#board.rows+1] = row end
    end
    local i,j = math.floor(x/48+0.5),math.floor(z/48+0.5)
    boards[i+j*65536] = board
end

add(512,11688,math.pi/2,nil,"Slate Row","Mist Wharf")
add(316,12168,-math.pi/2,nil,"Spindle Yard","Ravenmere Park")
add(163,12168,math.pi/2,nil,"Cinder Works","Ironhook")
add(984,11935,0,nil,"Mist Wharf","Ashbank")
add(-168,11935,0,nil,"Mist Wharf","Slate Row")
add(24,12404,0,"Cinder Works",nil,"Crown Point")

function Guide.populate(cell)
    cell.guide = boards[(cell.x+cell.z*65536)/48]
end

local function arrow(k,x,y,side)
    local a = k:at(x,y,0.19)
    if side == 0 then
        a:box(0,0,0,0.075,0.46,0.04,ink)
        for t = -1,1,2 do a:rod(0,0.23,0,t*0.15,0.06,0,0.043,ink) end
    else
        a:box(0,0,0,0.52,0.075,0.04,ink)
        for t = -1,1,2 do a:rod(side*0.26,0,0,side*0.09,t*0.15,0,0.043,ink) end
    end
end

function Guide.draw(g,cell,detail)
    local b = cell.guide
    if not b then return end
    local k = Frame.new(g,detail == 3 and {x=0,z=0} or cell,b,detail)
    k:post(7.54,0.82,0,0.18,7.23,zinc,0.14)
    k:box(3.88,7.42,-0.23,7.58,0.16,0.22,iron)
    k:box(3.88,6.12,-0.23,7.58,0.16,0.22,iron)
    local rows = #b.rows
    local h = rows*0.92+0.26
    k:box(3.73,6.77,0,6.95,h,0.25,enamel)
    if detail > 1 then return end
    for s = -1,1,2 do
        k:box(3.73,6.77+s*(h/2-0.07),0.134,6.82,0.041,0.018,ink)
        k:box(3.73+s*3.39,6.77,0.134,0.041,h-0.12,0.018,ink)
    end
    for i, row in ipairs(b.rows) do arrow(k,0.94,6.77+((rows+1)/2-i)*0.92,row[2]) end
    for i = 1,7 do
        local x = i-0.8
        k:rod(x,6.12,-0.23,x+1,7.42,-0.23,0.064,zinc)
    end
end

function Guide.label(fonts,cell)
    local b = cell.guide
    if not b then return end
    local c,s = math.cos(b.yaw),math.sin(b.yaw)
    for i, row in ipairs(b.rows) do
        local size = math.min(0.68,5.25/fonts.bold:width(row[1],1,0.025))
        fonts.bold:sign(row[1],b.x+4.09*c+0.17*s,b.y+6.77+((#b.rows+1)/2-i)*0.92,b.z+0.17*c-4.09*s,size,b.yaw,0xfff9dd,0.025)
    end
end

return Guide
