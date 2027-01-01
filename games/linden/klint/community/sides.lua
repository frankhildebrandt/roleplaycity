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
local function bays(b)
    local count = math.floor(b.d/pitch)
    return count,b.d/count,math.ceil(count/2)
end

-- Four bars stand proud of the glass and cover its outer 7 cm, where the curtains behind it fray.
function Sides.window(face,x,storey,w,tint,colors)
    local y,h = unpack(storey)
    face:panel(x,y,0.025,w+0.14,h+0.14,tint)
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

-- Stone strips stand between the bays. Their ends and the plinth close the corner with the front.
local function masonry(face,b,h,count,gap,door,colors)
    for i=0,count do
        local end_ = i==0 and 0.19 or i==count and -0.19 or 0
        face:box(i*gap-b.d/2+end_,(plinth+h)/2-0.02,0.05,0.38,h-plinth+0.04,0.14,colors.stone)
    end
    local function course(from,to)
        face:box((from+to)/2,plinth/2-0.1,0.06,to-from,plinth+0.2,0.18,colors.stone)
    end
    if not door then return course(-b.d/2,b.d/2) end
    local x = (door-0.5)*gap-b.d/2
    course(-b.d/2,x-1.1)
    course(x+1.1,b.d/2)
end

-- Give the closed side walls of a converted ground floor the windows and the base its front already has.
function Sides.draw(k,cell,b,site)
    local design = site.design
    local colors = {trim=design.trim,stone=design.stone or M.concrete+0xbba88d}
    local count,gap,middle = bays(b)
    local plan = Rooms.plan(b,true)
    for s=b.homes and 1 or -1,1,2 do
        local face = k:at(s*b.w/2,0,-b.d/2,s*90)
        face.panel,face.b = Kit.panel,b
        local door = towardsStreet(cell,s) and middle
        if k.detail<2 then masonry(face,b,site.height,count,gap,door,colors) end
        for i=1,count do
            local x = (i-0.5)*gap-b.d/2
            for n,storey in ipairs(design.shop and shop or hall) do
                local tint = b.pictures and b.pictures(s,true,0,x) or Rooms.tint(plan,b.seed+37*i+n*s)
                if i~=door or n>1 then Sides.window(face,x,storey,gap*0.56,tint,colors)
                elseif k.detail<2 then entrance(face,x,gap,colors) end
            end
        end
    end
end

-- Every other window on the street side, counted away from the door, as its place along the wall.
function Sides.windows(b)
    local count,gap,door = bays(b)
    local list = {}
    for i=1,count do
        if (i-door)%2==1 then list[#list+1] = (i-0.5)*gap-b.d/2 end
    end
    return list
end

-- One light between the two lanterns beside the door of the flats.
function Sides.lights(renderer,cell,b,power)
    local s = cell.sx
    local _,gap,door = bays(b)
    local x = (door-0.5)*gap-b.d/2
    renderer:light(b.x+s*(b.w/2+1.1),2.35,b.z-s*x,5.4,0xffdba4,0.95*power,true)
end

return Sides
