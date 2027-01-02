-- The upper walls of factories, warehouses and lofts as windows.lua asks for them.
local Axes = require("games.linden.klint.houses.industrial.axes")
local Drain = require("games.linden.klint.houses.drain")
local Murals = require("games.linden.klint.houses.industrial.murals")
local Surface = require("games.linden.klint.houses.industrial.surface")
local Wall = require("games.linden.klint.houses.industrial.wall")
local Masonry = require("games.linden.klint.houses.masonry")
local Works = {}

local function look(b,face,side)
    local own = Masonry.scheme(b).works[not side and face.offset>0 and "front" or "rest"]
    local sign = Murals.of(b,side,face.offset)
    return sign and Murals.wall(own,sign) or own
end

function Works.bays(b,face,side,bays,distant)
    return Axes(b,look(b,face,side),bays,distant)
end

-- A venue that paints its house in its own colour keeps the build of the wall below the paint.
local function painted(own,color)
    return setmetatable({pier=color,field=Masonry.shade(color,0.9)},{__index=own})
end

function Works.wall(face,b,low,top,side,bays,pane,skip)
    local own = look(b,face,side)
    if face.color~=Masonry.scheme(b).walls[1] then own = painted(own,face.color) end
    Wall.draw(face,b,own,low,top,side,bays,pane,skip)
    if face.kit.detail==0 and not side and face.offset>0 then Drain.draw(face.kit,face.offset,top,Masonry.scheme(b)) end
end

return Works
