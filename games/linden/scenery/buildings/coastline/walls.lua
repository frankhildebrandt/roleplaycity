local Materials = require("games.linden.scenery.materials")
local Wall = require("games.linden.scenery.buildings.wall")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Downpipes = require("games.linden.scenery.buildings.downpipes")
local outlet = require("games.linden.scenery.buildings.coastline.outlet")
local footing = require("games.linden.scenery.buildings.coastline.footing")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Porch = require("games.linden.scenery.buildings.coastline.porch")
local Store = require("games.linden.scenery.buildings.coastline.store")
local flowers = require("games.linden.scenery.buildings.coastline.flowers")
local Walls = {}
local white, stone = Joinery.white, Joinery.stone
local plinth = Materials.exterior(Materials.concrete + 0x776b5e)

-- Wrought tie bars between the bays of exposed brick walls.
local function anchor(k, x, y, z)
    local s = z > 0 and 1 or -1
    for t = -1, 1, 2 do
        local at = z+s*(0.039+t*0.009)
        local a, b = x+t*0.142, x-t*0.142
        k:tri(a-s*0.027,y-0.26,at, a+s*0.027,y-0.26,at, b+s*0.027,y+0.26,at, k.iron)
        k:tri(a-s*0.027,y-0.26,at, b+s*0.027,y+0.26,at, b-s*0.027,y+0.26,at, k.iron)
    end
    k:panel(x, y, z+s*0.067, 0.119, 0.119, 0x5b625e)
end

local function balcony(k, y, z, w)
    k:box(0,y,z+0.197, w+0.18,0.118,0.486, stone)
    k:box(0,y+0.91,z+0.383, w,0.078,0.092, k.iron)
    k:box(0,y+0.205,z+0.383, w-0.032,0.057,0.074, k.iron)
    for t = -1, 1, 2 do
        k:box(t*(w/2-0.035),y+0.913,z+0.173, 0.061,0.065,0.359, k.iron)
    end
    local n = math.ceil(w / 0.175)
    for i = 0, n do
        k:box((i/n-0.5)*(w-0.08),y+0.465,z+0.383, 0.033,0.856,0.038, k.iron)
    end
end

-- A service entrance on the courtyard side replaces one complete window bay.
local function row(face, p, y, height, count, door, front, boxes)
    local k, z = face.kit, face.offset
    local step = face.half*2/count
    local w = p.floors and math.min(step*0.54, 1.49) or math.min(step*0.475, 1.25)
    if k.detail >= 2 then
        if door then face:row(0.385, 0.72, 1, step, w + 2 * Materials.casing, p.paint) end
        face:framed(y, height, count, step, w, function(x, column)
            if door and column == 0 then return p.paint end
            return Joinery.glass(k, x, y, z)
        end)
        return
    end
    local edge = (count-1)/2
    for col = -edge, edge do
        local x = col*step
        if door and col == 0 then
            Porch.door(k, x, z, p, front)
        else
            local shutters = front and not p.floors and math.abs(col) == edge and step >= w+1.10
            local french = front and boxes and p.form == "mansard" and col == 0
            local h = french and height+0.45 or height
            local mid = y - (h-height)/2
            Joinery.window(k, x, mid, z, w, h, shutters and p.paint, not front and y > 3.9)
            if k.detail == 0 then
                local s = z > 0 and 1 or -1
                if french then
                    balcony(k, mid-h/2-0.157, z, w+0.58)
                elseif boxes and (col == -edge or (front and col == edge)) then
                    flowers(k, x, y-h/2-0.16, z, w+0.17, p.paint)
                end
                if front or (not p.floors and door) then
                    k:box(x, y+height/2+0.125, z+s*0.057, w+0.37, 0.113, 0.199, stone)
                    if not p.floors then
                        k:panel(x, y+height/2+0.134, z+s*0.175, 0.173, 0.19, p.paint)
                    end
                end
            end
        end
    end
end

local function elevation(k, p, width, z, side)
    local front = not side and z > 0
    local face = Wall.new(k, width, z, p.wall)
    local count = math.max(3, math.floor(width / 2.67 + 0.5))
    if k.detail == 3 then
        if front and p.floors then
            Store.draw(face, p)
            face:row((3.94+p.eave)/2, 1.66, 2, width/2, width*0.194, k.glass)
        elseif front then
            face:row(1.59, 1.7, 3, width/3, width*0.13, function(_, column)
                return column == 0 and p.paint or k.glass
            end)
        end
    else
        if p.floors and front then
            Store.draw(face, p)
        else
            local bays = side and count or (width >= 9 and 5 or 3)
            row(face, p, 1.605, 1.49, bays, not side, front, not side and not p.floors)
            if side and k.detail == 0 and p.wall >= Materials.brick and p.wall < Materials.roof then
                for t = -1, 1, 2 do anchor(k, t*(width/2-width/bays), 1.89, z) end
            end
        end
        if p.floors then
            local step = (p.eave - 3.94) / p.floors
            if front and p.form == "mansard" and count%2 == 0 then count = count+1 end
            for floor = 1, p.floors do
                local y = 3.94 + (floor-0.5)*step
                row(face, p, y, math.min(1.83, step*0.55), count, false, front, not side and floor == 1)
            end
        end
    end
    face:fill(p.eave)
end

-- Fill only the setback on the shared side. A closed coping bridges different roof slopes.
local function partyWall(k, p, s)
    local width = Frame.inset
    local x = s*(p.w+width)/2
    if k.detail > 1 then
        k:box(x, (p.eave-1.5)/2, 0, width, p.eave+1.5, p.d, p.wall)
        return
    end
    local top = p.eave-0.151
    k:box(x, (top-1.5)/2, 0, width, top+1.5, p.d, p.wall)
    k:box(x, top+0.11, 0, width, 0.22, p.d+0.338, stone)
    k:box(x, 0.136, 0, width-0.012, 0.641, p.d+0.144, plinth)
end

function Walls.draw(k, p)
    local sides = Frame.turn(k)
    for s = -1, 1, 2 do
        elevation(k, p, p.w, s*p.d/2, false)
        if Frame.joined(k.b, s) then
            partyWall(k, p, s)
        else
            elevation(sides, p, p.d, s*p.w/2, true)
        end
    end
    if k.detail > 1 then return end
    k:box(0, -0.035, 0, p.w+0.13, 0.88, p.d+0.13, plinth)
    k:box(0, p.eave-0.235, 0, p.w+0.169, 0.16, p.d+0.184, white)
    if p.floors then k:box(0, 3.94, 0, p.w+0.185, 0.151, p.d+0.205, stone) end
    if k.detail > 0 then return end
    k:box(0, 0.411, 0, p.w+0.16, 0.083, p.d+0.17, stone)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            local x, z = s*(p.w/2-0.065), t*(p.d/2-0.06)
            if p.form == "cape" or p.form == "gable" or p.form == "mansard" then
                k:box(x, p.eave/2, z, 0.262, p.eave-0.845, 0.274, white)
            end
        end
    end
    local weathered = p.wall >= Materials.exterior(Materials.plaster)
    footing(k, p, weathered)
    for _, pipe in ipairs(Downpipes.coastline(k.b, p.w, p.d)) do
        k:box(pipe[1], p.eave/2, pipe[2], 0.082, p.eave-0.318, 0.084, k.iron)
        if weathered and pipe[3] > 0 then outlet(k, pipe) end
    end
end

return Walls
