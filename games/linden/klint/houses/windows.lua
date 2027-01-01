local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local levels = require("games.linden.klint.houses.levels")
local Masonry = require("games.linden.klint.houses.masonry")
local Bays = require("games.linden.klint.houses.bays")
local Openings = require("games.linden.klint.houses.openings")
local Facade = require("games.linden.klint.towers.facade")
local Stacks = require("games.linden.klint.houses.stacks")
local shades = {0x344656, 0x3e4e53, 0x42545b, 0x26373e, 0x495658, 0x373f42}

local function sills(face, bays, y, scheme)
    local k, z, s = face.kit, face.offset, face.offset>0 and 1 or -1
    k:panel(0,y-bays.height/2,z+s*0.095,face.half*2,0.17,scheme.trim)
    if not scheme.ribbon then return end
    for i=1,bays.count do
        k:panel((i-(bays.count+1)/2)*bays.gap,y,z+s*0.09,0.14,bays.height,scheme.frame)
    end
end

-- Keep a separate key per floor, bay and elevation so offices light up in small groups. Walkable homes name their own pictures.
return function(face, b, low, top, side)
    local k, width = face.kit, face.half*2
    if b.style == "finance" and not b.residents then return Facade.wall(face,low,top,side) end
    local scheme = Masonry.scheme(b)
    local near = k.detail < 2
    local bays = Bays(b, width, top-low, not near and not b.fine)
    local cuts = near and b.cuts and b.cuts[side and "side" or face.offset > 0 and "front" or "rear"]
    if near or b.fine then Masonry.relief(face,top,bays,scheme,side) end
    local plan = (near or b.fine) and Rooms.plan(b)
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
    Openings[scheme.field and "slots" or "rows"](face,bays,low,pane,scheme,cuts)
    for floor = 1, bays.floors do
        local y = low+(floor-0.5)*bays.step
        if near then
            levels(face,b,floor,bays.floors,y,bays.step,bays.count,bays.gap,bays.width,bays.height,side,scheme,cuts and cuts[floor])
        elseif k.detail==2 and y<29 then sills(face,bays,y,scheme) end
    end
    if b.residents and b.cuts and not side and bays.floors>10 then Stacks.draw(face,b,bays,low) end
    if not scheme.ribbon then face:fill(top) end
end
