local Frame = require("games.linden.scenery.city.frame")
local Feeds = require("games.linden.klint.expressway.feeds")
local Belt = require("games.linden.klint.expressway.belt")
local Width = require("games.linden.klint.expressway.width")
local shoulder = require("games.linden.klint.expressway.deck").rail
local M = require("games.linden.scenery.materials")
local Guide = {}
local boards,exits = {},{}
local iron, zinc = M.iron+0x353c3b,M.iron+0x777a72
local enamel, ink = M.iron+0x115044,0x18e1decb

local function tile(x,z)
    local i,j = math.floor(x/48+0.5),math.floor(z/48+0.5)
    return i+j*65536
end

-- Each fork takes the outer lane right. Stay on the spur for the loop towards Cinder Works.
local function add(x,z,yaw,straight,right)
    boards[tile(x,z)] = {x=x,y=9,z=z,yaw=yaw,rows={{straight,0},{right,1}}}
end

add(610,11688,math.pi/2,"Slate Row","Mist Wharf")
add(240,12168,-math.pi/2,"Spindle Yard","Ravenmere Park")
add(276,12168,math.pi/2,"Cinder Works","Ironhook")
add(984,11983,0,"Mist Wharf","Ashbank")
add(984,11845,math.pi,"Crown Point","Spindle Yard")
add(-168,11983,0,"Mist Wharf","Slate Row")
add(-168,11845,math.pi,"Ironhook","Cinder Works")
add(24,12404,0,"Cinder Works","Crown Point")

-- Follow the tangent on the bend approaching the Ironhook fork from the west.
for _,p in ipairs(Belt.spans) do
    if p.x< -164 and p.z>12100 then
        add(p.x,p.z,p.yaw+math.pi/2,"Ravenmere Park","Ironhook")
        break
    end
end

-- A driver turning up an off-ramp sees the sign on the right-hand barrier.
for _,path in ipairs(Feeds.paths) do
    local a,b = path[#path-1],path[#path]
    if b.y==0 then
        local yaw = math.atan2(b.x-a.x,b.z-a.z)
        local c,s = math.cos(yaw),math.sin(yaw)
        local offset = Width.rail+Width.flare(a.y)
        local x,z = a.x+offset*c,a.z-offset*s
        exits[tile(x,z)] = {x=x,y=a.y,z=z,yaw=yaw}
    end
end

function Guide.colliders(box)
    for _,p in pairs(boards) do
        local c,s = math.cos(p.yaw),math.sin(p.yaw)
        local x,z = p.x-s*0.76,p.z-c*0.76
        for side=-1,1,2 do
            box(x+c*side*shoulder,z-s*side*shoulder,0.42,1.26,p.y,8.05,p.yaw)
        end
        box(x,z,2*shoulder+0.42,1.86,p.y+5.59,2.46,p.yaw)
    end
end

function Guide.populate(cell)
    local key = tile(cell.x,cell.z)
    cell.guide,cell.noEntry = boards[key],exits[key]
end

local function arrow(k,x,y,side)
    local a = k:at(x,y,0.19)
    if side == 0 then
        a:box(0,0,0,0.075,0.46,0.04,ink)
        for t = -1,1,2 do a:rod(0,0.23,0,t*0.15,0.06,0,0.043,ink) end
    else
        a:rod(-0.2,-0.2,0,0.2,0.2,0,0.051,ink)
        a:rod(0.2,0.2,0,0.2,-0.05,0,0.051,ink)
        a:rod(0.2,0.2,0,-0.05,0.2,0,0.051,ink)
    end
end

-- Two braced chords span both carriageways. The uprights stand within the outer rails.
local function gantry(k)
    local bay = shoulder/6
    for side=-1,1,2 do
        local x = side*shoulder
        k:box(x,4.01,-0.76,0.34,7.92,0.75,zinc)
        k:box(x,0.57,-0.76,0.42,1.04,1.26,iron)
        if k.detail<2 then
            for s=-1,1,2 do k:box(x,4.14,-0.76+s*0.37,0.39,6.12,0.055,iron) end
            k:box(x,5.67,-0.76,0.42,0.15,1.26,iron)
            k:box(x,7.95,-0.76,0.42,0.14,1.26,iron)
            k:rod(x,4.42,-0.76,x-1.42*side,5.98,-0.76,0.11,zinc)
        end
    end
    for _,z in ipairs({-0.31,-1.21}) do
        for _,h in ipairs({6.02,7.55}) do k:box(0,h,z,2*shoulder+0.16,0.18,0.18,iron) end
        if k.detail<3 then
            for i=-6,5 do
                local a,b = 6.02,7.55
                if i%2==1 then a,b=b,a end
                k:rod(i*bay,a,z,(i+1)*bay,b,z,0.076,zinc)
            end
        end
    end
    if k.detail>1 then return end
    for i=-6,6,2 do
        k:box(i*bay,6.02,-0.76,0.13,0.14,0.9,zinc)
        k:box(i*bay,7.55,-0.76,0.13,0.14,0.9,zinc)
    end
    for x=0.82,6.83,1.5 do k:box(x,6.77,-0.19,0.082,2.05,0.15,zinc) end
end

local function noEntry(k)
    k:post(0,0.05,0,0.052,2.67,zinc)
    k:box(0,2.4,0.086,0.98,0.98,0.08,0xf2eedc)
    k:rod(0,2.4,0.12,0,2.4,0.142,0.46,0xbf2921,20)
    k:box(0,2.4,0.15,0.72,0.125,0.017,0xfffaeb)
end

function Guide.draw(g,cell,detail)
    if detail<3 and cell.noEntry then noEntry(Frame.new(g,cell,cell.noEntry,detail)) end
    local b = cell.guide
    if not b then return end
    local k = Frame.new(g,detail == 3 and {x=0,z=0} or cell,b,detail)
    gantry(k)
    local rows = #b.rows
    local h = rows*0.92+0.26
    k:box(3.73,6.77,-0.04,6.95,h,0.17,zinc)
    k:box(3.73,6.77,0.086,6.91,h-0.04,0.08,enamel)
    if detail > 1 then return end
    for s = -1,1,2 do
        k:box(3.73,6.77+s*(h/2-0.07),0.134,6.82,0.041,0.018,ink)
        k:box(3.73+s*3.39,6.77,0.134,0.041,h-0.12,0.018,ink)
    end
    for i, row in ipairs(b.rows) do arrow(k,0.94,6.77+((rows+1)/2-i)*0.92,row[2]) end
end

function Guide.label(fonts,cell)
    local p = cell.noEntry
    if p then
        local x,z = p.x+0.17*math.sin(p.yaw),p.z+0.17*math.cos(p.yaw)
        fonts.bold:sign("DO NOT",x,p.y+2.6,z,0.114,p.yaw,0xfffaeb,0.012)
        fonts.bold:sign("ENTER",x,p.y+2.2,z,0.114,p.yaw,0xfffaeb,0.012)
    end
    local b = cell.guide
    if not b then return end
    local c,s = math.cos(b.yaw),math.sin(b.yaw)
    for i, row in ipairs(b.rows) do
        local size = math.min(0.68,5.25/fonts.bold:width(row[1],1,0.025))
        fonts.bold:sign(row[1],b.x+4.09*c+0.17*s,b.y+6.77+((#b.rows+1)/2-i)*0.92,b.z+0.17*c-4.09*s,size,b.yaw,0xfff9dd,0.025)
    end
end

return Guide
