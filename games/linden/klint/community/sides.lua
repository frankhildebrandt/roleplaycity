local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Sides = {}
local iron,brass,lamp = M.iron+0x2d3234,0xb18c55,0x18ffdba4
local plinth,pitch = 0.56,3.6

-- Centre height and height of the windows in each storey, for shops and for the two-storey halls.
local shop,hall = {{1.98,2.3}},{{1.98,2.3},{5.5,2.6}}

-- The side wall towards the crossing. Its neighbour across the alley stands only three metres away.
local function towardsStreet(cell,s) return s==cell.sx end

-- Bays along one side wall from the front corner to the back. The flats enter next to the middle.
local function bays(length)
    local count = math.floor(length/pitch)
    return count,length/count,math.ceil(count/2)
end

-- Four bars stand proud of the glass and cover its outer 7 cm, where the curtains behind it fray. From afar the frame is flat.
function Sides.window(face,x,storey,w,tint,colors)
    local y,h = unpack(storey)
    if face.detail==2 then
        face:panel(x,y,0.03,w+0.26,h+0.26,colors.trim)
        face:panel(x,y,0.06,w,h,tint)
    else face:panel(x,y,0.025,w+0.14,h+0.14,tint) end
    if face.detail>1 then return end
    for s=-1,1,2 do
        face:box(x+s*(w/2+0.065),y,0.09,0.13,h+0.26,0.2,colors.trim)
        face:box(x,y+s*(h/2+0.065),0.085,w,0.13,0.19,colors.trim)
    end
    face:box(x,y-h/2-0.2,0.1,w+0.46,0.15,0.32,colors.stone)
    face:box(x,y+h/2+0.24,0.07,w+0.46,0.24,0.26,colors.stone)
    if face.detail>0 then return end
    face:box(x,y,0.05,0.06,h,0.07,brass)
    face:box(x,y+h*0.22,0.045,w,0.05,0.05,brass)
end

local function lantern(face,x)
    face:box(x,2.42,0.19,0.13,0.44,0.09,iron)
    face:box(x,2.58,0.29,0.06,0.06,0.2,iron)
    face:box(x,2.3,0.37,0.17,0.36,0.17,lamp)
    face:box(x,2.52,0.37,0.27,0.08,0.27,iron)
    face:box(x,2.1,0.37,0.2,0.05,0.2,iron)
end

-- The front door of the flats above the venue, with a hood, a worn step and two lanterns.
local function entrance(face,x,gap,colors)
    for side=-1,1,2 do face:box(x+side*0.98,1.47,0.09,0.24,2.94,0.2,colors.trim) end
    face:box(x,2.78,0.085,1.72,0.34,0.19,colors.trim)
    face:panel(x,1.35,0.03,1.72,2.52,M.glass+0x354543)
    face:box(x,1.35,0.06,0.14,2.52,0.07,colors.trim)
    face:box(x,0.3,0.055,1.72,0.42,0.06,colors.trim)
    face:box(x,3.08,0.52,2.76,0.22,1.06,colors.stone)
    face:box(x,0.06,0.42,2.3,0.14,0.72,colors.stone)
    for side=-1,1,2 do
        face:box(x+side*0.14,1.16,0.12,0.04,0.62,0.05,brass)
        if face.detail==0 then lantern(face,x+side*gap/2) end
    end
end

-- From afar the strips and the plinth are flat.
local function flat(face,length,h,count,gap,colors)
    for i=0,count do
        face:panel(i*gap-length/2+(i==0 and 0.19 or i==count and -0.19 or 0),h/2,0.04,0.38,h,colors.stone)
    end
    face:panel(0,plinth/2,0.05,length,plinth,colors.stone)
end

-- Stone strips stand between the bays. Their ends and the plinth close the corner with the front, 5 mm before its wall.
local function masonry(face,length,h,count,gap,door,colors)
    for i=0,count do
        local end_ = i==0 and 0.185 or i==count and -0.185 or 0
        face:box(i*gap-length/2+end_,(plinth+h)/2-0.02,0.05,0.38,h-plinth+0.04,0.14,colors.stone)
    end
    local function course(from,to)
        face:box((from+to)/2,plinth/2-0.1,0.06,to-from,plinth+0.2,0.18,colors.stone)
    end
    local corner = length/2+0.005
    if not door then return course(-corner,corner) end
    local x = (door-0.5)*gap-length/2
    course(-corner,x-1.1)
    course(x+1.1,corner)
end

-- One closed wall of this length with windows, piers and a base. The frame stands in its middle and looks outwards.
function Sides.wall(face,b,length,site,s,entered)
    local design = site.design
    local colors = {trim=design.trim,stone=design.stone or M.concrete+0xbba88d}
    local count,gap,middle = bays(length)
    local plan,door,rooms = Rooms.plan(b,true),entered and middle,{{},{}}
    if face.detail<2 then masonry(face,length,site.height,count,gap,door,colors)
    elseif face.detail==2 then flat(face,length,site.height,count,gap,colors) end
    for i=1,count do
        local x = (i-0.5)*gap-length/2
        for n,storey in ipairs(design.shop and shop or hall) do
            local tint = b.pictures and b.pictures(s,true,0,x) or Rooms.tint(plan,b.seed+37*i+n*s,rooms[n])
            if i~=door or n>1 then Sides.window(face,x,storey,gap*0.56,tint,colors)
            elseif face.detail<3 then entrance(face,x,gap,colors) end
        end
    end
end

-- The hall of the flats upstairs keeps its own stretch of the rear wall, and its pictures do not fit the rooms here.
local function rear(k,b,site)
    local left = b.homes and -b.homes.above or -b.w/2
    local face = k:at((left+b.w/2)/2,0,-b.d,180)
    face.panel,face.b = Kit.panel,b
    Sides.wall(face,setmetatable({pictures=false},{__index=b}),b.w/2-left,site,2)
end

-- Give the closed walls of a converted ground floor the windows and the base its front already has.
function Sides.draw(k,cell,b,site)
    for s=b.homes and 1 or -1,1,2 do
        local face = k:at(s*b.w/2,0,-b.d/2,s*90)
        face.panel,face.b = Kit.panel,b
        Sides.wall(face,b,b.d,site,s,towardsStreet(cell,s))
    end
    rear(k,b,site)
end

-- Every other window on the street side, counted away from the door, as its place along the wall.
function Sides.windows(b)
    local count,gap,door = bays(b.d)
    local list = {}
    for i=1,count do
        if (i-door)%2==1 then list[#list+1] = (i-0.5)*gap-b.d/2 end
    end
    return list
end

-- One light between the two lanterns beside the door of the flats.
function Sides.lights(renderer,cell,b,power)
    local s = cell.sx
    local _,gap,door = bays(b.d)
    local x = (door-0.5)*gap-b.d/2
    renderer:light(b.x+s*(b.w/2+1.1),2.35,b.z-s*x,5.4,0xffdba4,0.95*power,true)
end

return Sides
