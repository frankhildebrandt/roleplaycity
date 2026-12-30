-- Run with LuaJIT from the project root. Compare like-facing planes in each tile's local frame.
package.path = "./?/init.lua;"..package.path
local game = require("games.linden")
local world = require("engine.world").new(game.layout)
local scenery = require("games.linden.scenery")
local abs, min, max, floor = math.abs, math.min, math.max, math.floor
local tiles, boxes, hits, area = 0,0,0,0
local detail = tonumber(arg[2]) or 0
local report, planes, origin = {}
local horizon = {x=0,z=0}
local function skip() return 0 end
local mesh = setmetatable({}, {__index=function() return skip end})
Geometry = {new=function() return mesh end}

local function hit(a,b,size)
    local key = ("%08x/%08x"):format(min(a.color,b.color),max(a.color,b.color))
    local row = report[key] or {key=key,n=0,area=0,largest=0}
    row.n,row.area = row.n+1,row.area+size
    if size>row.largest then
        row.largest = size
        row.sample = ("%.2f %.2f %.2f"):format(origin.x+b.x,b.y,origin.z+b.z)
    end
    report[key] = row
    area,hits = area+size,hits+1
end

-- Sweep on the first axis. Opposing normals at joints and edges with zero area are harmless.
local function before(a,b) return a.left<b.left end
local function compare(faces)
    if #faces<2 then return end
    table.sort(faces,before)
    for i,a in ipairs(faces) do
        for j=i+1,#faces do
            local b = faces[j]
            if b.left>=a.right-1e-6 then break end
            if a.color~=b.color then
                local height = min(a.top,b.top)-max(a.bottom,b.bottom)
                if height>1e-6 then hit(a,b,(min(a.right,b.right)-b.left)*height) end
            end
        end
    end
end

local function sides(axis,yaw,depth,thickness,u,v,w,h,x,y,z,color)
    local face = {left=u-w/2,right=u+w/2,bottom=v-h/2,top=v+h/2,x=x,y=y,z=z,color=color}
    for side=-1,1,2 do
        local key = ("%d/%d/%d"):format(axis*side,yaw,floor((depth+side*thickness/2)*1e5+0.5))
        local list = planes[key] or {}
        list[#list+1] = face
        planes[key] = list
    end
end

-- Fold quarter turns so a rotated facade can be compared with its perpendicular wing.
function mesh:box(x,y,z,w,h,d,color,yaw,pitch,roll)
    if (pitch or 0)~=0 or (roll or 0)~=0 then return end
    local quarter = math.pi/2
    local turns = floor((yaw or 0)/quarter+0.5)
    local angle = (yaw or 0)-turns*quarter
    if turns%2~=0 then w,d = d,w end
    local c,s = math.cos(angle),math.sin(angle)
    local u,v = x*c-z*s,z*c+x*s
    local key = floor(angle*1e6+0.5)
    sides(1,key,u,w,v,y,d,h,x,y,z,color)
    sides(2,key,y,h,u,v,w,d,x,y,z,color)
    sides(3,key,v,d,u,y,w,h,x,y,z,color)
    boxes = boxes+1
end

local function scan(tile)
    origin,planes = detail==3 and horizon or tile,{}
    scenery.tile(tile,detail)
    for _,faces in pairs(planes) do compare(faces) end
    tiles = tiles+1
end
if tonumber(arg[3]) then
    scan(world.grid:at(tonumber(arg[3]),tonumber(arg[4])))
else
    local bounds = require(arg[1]=="island" and "games.linden.island.atlas" or "games.linden.klint.plan").bounds
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,scan)
end
local rows = {}
for _,row in pairs(report) do rows[#rows+1] = row end
table.sort(rows,function(a,b) return a.area>b.area end)
print(("tiles %d boxes %d pairs %d summed area %.3f"):format(tiles,boxes,hits,area))
for _,row in ipairs(rows) do
    print(("%9.3f %7d %s  %s"):format(row.area,row.n,row.key,row.sample))
end
