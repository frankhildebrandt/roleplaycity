local M = require("games.linden.scenery.materials")
-- Joinery of the public rooms: reception, mailboxes, shelves, lamps and the vacant shops.
local Rooms = {}
local brass,ink = M.lacquer+0xb08d4c,0x23282a

-- Mailboxes in even rows with a shelf for parcels below. Every box has a slot, a lock and a name plate.
function Rooms.mailboxes(pen,side,along,columns,rows,color)
    local cell,tall = 0.36,0.2
    local w,h = columns*cell,rows*tall
    local x,z = pen:spot(side,along,w/2,0.17)
    local upright = side=="x1" or side=="x2"
    pen:block(x,z,upright and 0.34 or w+0.1,upright and w+0.1 or 0.34,0.62+h)
    local k = pen:wall(side,along,0,w/2,0.01)
    k:box(0,0.62+h/2,0.15,w+0.1,h+0.1,0.3,ink)
    for i=0,columns-1 do
        for j=0,rows-1 do
            local u,y = -w/2+(i+0.5)*cell,0.62+(j+0.5)*tall
            k:box(u,y,0.305,cell-0.014,tall-0.014,0.014,color)
            k:box(u,y+0.055,0.313,cell-0.1,0.018,0.006,ink)
            k:box(u-0.06,y-0.02,0.314,0.13,0.035,0.004,0xeee7d4)
            k:tube(u+0.11,y-0.03,0.31,u+0.11,y-0.03,0.322,0.012,0.012,8,brass)
        end
    end
    k:box(0,0.3,0.15,w+0.1,0.04,0.3,color)
    k:box(0,0.04,0.15,w+0.1,0.08,0.28,ink)
    for s=-1,1,2 do k:box(s*(w/2+0.03),0.3,0.15,0.04,0.56,0.3,color) end
end

-- A long desk with a raised counter towards the visitor on the side +Z.
function Rooms.desk(pen,x,z,yaw,w,front,top)
    pen:block(x,z,w,0.86,1.1,yaw)
    local k = pen:at(x,0,z,yaw)
    k:box(0,0.72,-0.16,w-0.1,0.045,0.6,top)
    k:bevel(0,0.52,0.28,w,1.04,0.12,front,0.03)
    k:bevel(0,1.08,0.24,w+0.08,0.06,0.42,top,0.02)
    k:box(0,0.06,0.345,w-0.1,0.12,0.02,ink)
    for s=-1,1,2 do k:bevel(s*(w/2-0.03),0.52,-0.08,0.06,1.04,0.66,front,0.02) end
    local count = math.floor(w/0.13)
    for i=1,count do k:box(-w/2+(i-0.5)*w/count,0.57,0.35,0.05,0.86,0.025,top) end
    local turn = math.rad(yaw or 0)
    local function at(u,v) return x+u*math.cos(turn)+v*math.sin(turn),z-u*math.sin(turn)+v*math.cos(turn) end
    local a,b = at(-w*0.2,-0.18)
    pen:put("klint_laptop",a,b,(yaw or 0)+180,0.745)
    a,b = at(w*0.3,-0.2)
    pen:put("klint_files",a,b,(yaw or 0)+20,0.745)
    a,b = at(-w*0.2,-0.95)
    pen:put("polizei_drehstuhl",a,b,yaw)
end

-- Open shelves. The backs of sleeves or cases fill them in many colours.
function Rooms.shelf(pen,side,along,w,h,wood,tones,lift)
    local x,z = pen:spot(side,along,w/2,0.2)
    local upright = side=="x1" or side=="x2"
    if not lift then pen:block(x,z,upright and 0.38 or w,upright and w or 0.38,h) end
    local k = pen:wall(side,along,lift or 0,w/2,0.01)
    local rows,columns = math.floor(h/0.38),math.max(1,math.floor(w/0.8+0.5))
    local tall,wide = h/rows,w/columns
    k:box(0,h/2,0.01,w,h,0.02,wood)
    for i=0,rows do k:box(0,i*tall,0.18,w,0.03,0.36,wood) end
    for i=0,columns do k:box(-w/2+i*wide,h/2,0.18,0.03,h,0.36,wood) end
    for i=0,columns-1 do
        for j=0,rows-1 do
            local at,n = 0.03,0
            while at<wide-0.1 do
                local pick = (i*17+j*31+n*13)%23
                local thick = 0.05+pick%4*0.035
                if pick~=7 then
                    k:box(-w/2+i*wide+at+thick/2,j*tall+0.015+(tall*0.84-pick%3*0.02)/2,0.17,math.min(thick,wide-at-0.04)-0.006,tall*0.84-pick%3*0.02,0.28,tones[pick%#tones+1])
                end
                at,n = at+thick,n+1
            end
        end
    end
end

-- A pendant with a wide shade. It gives light and hangs as low as asked.
function Rooms.pendant(pen,x,z,y,r,color,range)
    local k = pen:at(x,y,z)
    k:rod(0,0.2,0,0,pen.clear-y,0,0.008,ink,4)
    k:tube(0,0,0,0,0.2,0,r,r*0.25,14,color)
    k:tube(0,0.012,0,0,0.0,0,r*0.94,r*0.94,14,0x01ffe0aa)
    pen:light(x,y-0.15,z,range or 6)
end

-- A strip of light below the ceiling or along a beam.
function Rooms.tube(pen,x,z,y,w,turned,color,range)
    local k = pen:at(x,y,z,turned and 90 or 0)
    k:box(0,0.03,0,w+0.04,0.05,0.1,ink)
    k:box(0,0,0,w,0.02,0.06,color or 0x01fff0d2)
    for s=-1,1,2 do k:rod(s*w*0.4,0.05,0,s*w*0.4,pen.clear-y,0,0.005,ink,3) end
    pen:light(x,y-0.2,z,range or 6)
end

-- Lavatory fittings along one wall: bowl, basin and mirror.
function Rooms.washroom(pen,tile)
    local hw,hd = pen.hw,pen.hd
    pen:lean("polizei_wc","z1",-hw*0.42,0,0.02)
    pen:lean("polizei_waschbecken","z1",hw*0.42,0,0.02)
    pen:lean("polizei_spiegel","z1",hw*0.42,1.25)
    for _,side in ipairs({"x1","x2","z1"}) do
        local along = (side=="z1" and hw or hd)-0.12
        local k = pen:wall(side,0,0.1,along)
        k:box(0,0.62,0.006,2*along,1.24,0.012,tile)
        k:box(0,1.25,0.012,2*along,0.03,0.024,ink)
    end
    pen:at(0,pen.clear-0.04,0):tube(0,0,0,0,0.04,0,0.16,0.16,14,0x01fff0d2)
    pen:light(0,pen.clear-0.3,0,4)
end

-- An empty shop: paper on the floor, a ladder and a lamp on its bare cord. The sheet in the window names the offer.
function Rooms.vacant(pen,seed)
    local hw,hd = pen.hw,pen.hd
    local turned = seed%2==0 and 1 or -1
    local k = pen:at(turned*(hw-1.1),0,-hd+1.3,20*turned)
    for s=-1,1,2 do
        k:rod(s*0.2,0,0.5,s*0.16,1.9,0.02,0.022,0xb9a47c,5)
        k:rod(s*0.2,0,-0.5,s*0.16,1.9,-0.02,0.018,0xb9a47c,5)
    end
    for i=1,6 do k:box(0,i*0.28,0.5-i*0.07,0.38,0.03,0.08,0xb9a47c) end
    pen:block(turned*(hw-1.1),-hd+1.3,0.5,1.05,1.5,20*turned)
    local f = pen:at(-turned*hw*0.3,0,-hd+2.2,8)
    f:box(0,0.004,0,2.1,0.006,1.5,0xd6cdb6)
    f:tube(0.5,0.006,0.2,0.5,0.3,0.2,0.15,0.15,12,0xe9e4d6)
    f:tube(0.1,0.006,-0.3,0.1,0.26,-0.3,0.13,0.13,12,0x8f9a8a)
    local l = pen:at(0,pen.clear-0.9,0)
    l:rod(0,0,0,0,0.9,0,0.006,ink,3)
    l:ball(0,-0.05,0,0.06,0x01ffe6b8,0.075)
    pen:light(0,pen.clear-1.1,0,7)
end

return Rooms
