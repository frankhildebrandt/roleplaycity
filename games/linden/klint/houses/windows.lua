local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local levels = require("games.linden.klint.houses.levels")
local Landings = require("games.linden.klint.houses.landings")
local Masonry = require("games.linden.klint.houses.masonry")
local Bays = require("games.linden.klint.houses.bays")
local Openings = require("games.linden.klint.houses.openings")
local Facade = require("games.linden.klint.towers.facade")
local Works = require("games.linden.klint.houses.industrial.works")
local Stacks = require("games.linden.klint.houses.stacks")
local iron = M.iron+0x2d3132
local shades = {0x344656, 0x3e4e53, 0x42545b, 0x26373e, 0x495658, 0x373f42}

-- What remains of a row of windows on the third level of detail: a bar in each pane and the sills.
local function sills(face, bays, y, scheme, side)
    local k, z, s = face.kit, face.offset, face.offset>0 and 1 or -1
    if scheme.ribbon then Masonry.band(face,side,y-bays.height/2-0.12,0.18,0.125,0.245,0.14,scheme.trim) end
    for i=1,bays.count do
        local x = (i-(bays.count+1)/2)*bays.gap
        k:panel(x,y,z+s*0.053,0.084,bays.height,iron)
        if not scheme.ribbon then k:panel(x,y-bays.height/2,z+s*0.095,bays.width+0.26,0.16,scheme.trim) end
    end
end

-- Keep a separate key per floor, bay and elevation so offices light up in small groups. Walkable homes name their own pictures.
return function(face, b, low, top, side)
    local k, width = face.kit, face.half*2
    if b.style == "finance" and not b.residents then return Facade.wall(face,low,top,side) end
    local scheme = Masonry.scheme(b)
    local near, whole = k.detail < 2, k.detail < 3 or b.fine
    local bays = Bays(b, width, top-low, not whole)
    local cuts = near and b.cuts and b.cuts[side and "side" or face.offset > 0 and "front" or "rear"]
    if scheme.works then bays = Works.bays(b,face,side,bays,not whole)
    elseif whole then Masonry.relief(face,top,bays,scheme,side) end
    local plan = whole and Rooms.plan(b)
    local seed = b.seed+math.floor(face.offset*19)+math.floor(low)
    local rooms = {}
    local function pane(floor, col)
        local key = math.floor(col*11 + seed + floor*7)
        if plan and b.pictures then return b.pictures(face.offset, side, floor, col*bays.gap) end
        rooms[floor] = rooms[floor] or {}
        if plan then return Rooms.tint(plan, key + (side and 43 or 0), rooms[floor]) end
        local lit = (key*3+floor*floor)%13 < 3
        return (lit and M.lit or M.glass) + shades[key%#shades+1]
    end
    if scheme.works then return Works.wall(face,b,low,top,side,bays,pane,cuts) end
    Openings[scheme.field and "slots" or "rows"](face,bays,low,pane,scheme,cuts)
    for floor = 1, bays.floors do
        local y = low+(floor-0.5)*bays.step
        if near then
            levels(face,b,floor,bays.floors,y,bays.step,bays.count,bays.gap,bays.width,bays.height,side,scheme,cuts and cuts[floor])
        elseif k.detail==2 and y<32 then sills(face,bays,y,scheme,side) end
        if k.detail<3 then Landings.draw(face,b,floor,bays,y,side,scheme) end
    end
    if b.residents and b.cuts and not side and bays.floors>10 then Stacks.draw(face,b,bays,low) end
    if not scheme.ribbon then face:fill(top) end
end
