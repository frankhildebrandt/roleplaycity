local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Porch = require("games.linden.scenery.buildings.coastline.porch")
local white = Joinery.white

-- The two rakes follow the pitch of the actual roof, including short cross gables.
local function rakes(k, x, z, half, low, high, color)
    local rise = high-low
    local length = math.sqrt(half*half+rise*rise)
    for s = -1, 1, 2 do
        k:box(x+s*half/2, (low+high)/2, z, length, 0.126, 0.11, color, -s*math.atan(rise/half))
    end
end

-- Carry the central gable right out to the door on the long Frisian houses.
local function cross(k, p, reach)
    local w = Porch.cross(k, p)
    local low, top = p.eave+0.135, p.eave+(p.h-p.eave)*0.767
    local z = p.d/2+0.311
    local depth = z-reach*0.146
    k:gable(0, z-depth/2, w, depth, low, top, p.wall, p.roof)
    if k.detail > 1 then return end
    rakes(k, 0, z+0.025, w/2, low, top, p.reed and 0x6a543c or white)
    Joinery.window(k, 0, low+0.71, z, 0.97, 0.989, nil, true)
    if k.detail == 0 then k:box(0, low+0.114, z+0.041, 1.298, 0.117, 0.15, white) end
end

-- Set the front just above the main slope and bury the rear end of the little ridge inside it.
local function dormer(k, p, x, s, reach, width, count)
    local rise, low = p.h-p.eave, p.eave
    local shed = count > 1
    local face = reach*(1-(p.form == "mansard" and 0.199 or 0.348)/rise)
    local depth = face - reach*0.123
    local z = s*(face-depth/2)
    local head = low + math.min(rise*0.65, 2.19)
    local w = width-0.203
    k:box(x, (head+low)/2, z, w, head-low-0.06, depth, p.wall)
    if shed then
        k:box(x, head+0.139, z, width, 0.265, depth+0.232, p.roof)
        k:box(x, head-0.012, z, width+0.045, 0.088, depth+0.289, white)
    else
        local top = low + math.min(rise*0.84, 2.884)
        k:gable(x, z, width, depth+0.238, head, top, p.wall, p.roof)
        if k.detail == 0 then rakes(k, x, s*(face+0.144), width/2, head, top, white) end
    end
    local h = head-low-0.86
    for i = 1, count do
        local u = x+((i-0.5)/count-0.5)*w
        Joinery.window(k, u, low+0.536+h/2, s*face, w/count-0.457, h, nil, true)
    end
end

local function draw(k, p, reach, length)
    local entrance = p.form == "long" or p.form == "cross"
    if entrance then cross(k, p, reach) end
    if k.detail > 1 then return end
    if p.gable then
        if p.form ~= "hip" and not (k.b.joinLeft and k.b.joinRight) then
            dormer(Frame.turn(k), p, 0, k.b.joinRight and -1 or 1, reach, 1.92, 1)
        end
    elseif entrance or p.form == "mansard" then
        local count = length >= 9 and 3 or 2
        if not entrance then dormer(k, p, 0, 1, reach, 1.61*count, count) end
        dormer(k, p, 0, -1, reach, 3.18, 2)
    else
        local count = length > 10.1 and 3 or 2
        for i = 1, count do
            local x = (i-(count+1)/2) * math.min(3.81,length*0.77/count)
            dormer(k, p, x, 1, reach, 1.895, 1)
        end
        dormer(k, p, 0, -1, reach, 3.24, 2)
    end
end

return {draw = draw, rakes = rakes}
