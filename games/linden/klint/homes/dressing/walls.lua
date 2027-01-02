local Faces = require("games.linden.klint.homes.dressing.faces")
local Finish = require("games.linden.klint.homes.finish")
local M = require("games.linden.scenery.materials")
local shade = require("games.linden.klint.homes.dressing.shade")
local Walls = {}
local strip,upright = Faces.strip,Faces.upright
local treatments = {}
local bronze = M.lacquer+0x8c6a48

function treatments.plain() end

function treatments.stripes(mesh,f,y,wall)
    upright(mesh,f,y+0.09,f.high,0.005,shade(wall,-0.08),0.32,0.13)
end

-- Narrow bands over a darker base, wide enough to stay whole across a room.
function treatments.pinstripes(mesh,f,y,wall,trim)
    upright(mesh,f,y+0.95,f.high,0.006,shade(wall,-0.07),0.24,0.045)
    strip(mesh,f,y+0.09,y+0.92,0.005,shade(wall,-0.13))
    strip(mesh,f,y+0.92,y+0.955,0.014,trim)
end

-- A rail at the height of the doors with a lighter frieze above it.
function treatments.rail(mesh,f,y,wall,trim)
    strip(mesh,f,y+2.2,f.high,0.004,shade(wall,0.1))
    strip(mesh,f,y+2.17,y+2.215,0.022,trim)
end

function treatments.tone(mesh,f,y,wall,trim)
    strip(mesh,f,y+0.09,y+1.02,0.004,shade(wall,-0.22))
    strip(mesh,f,y+1.02,y+1.055,0.012,trim)
end

-- Joinery below a rail: a smooth ground with raised fields.
function treatments.panels(mesh,f,y,wall,trim)
    strip(mesh,f,y+0.09,y+0.9,0.006,shade(trim,-0.04))
    upright(mesh,f,y+0.2,y+0.79,0.014,shade(trim,-0.01),0.62,0.46)
    upright(mesh,f,y+0.245,y+0.745,0.017,shade(trim,-0.06),0.62,0.37)
    strip(mesh,f,y+0.9,y+0.945,0.026,trim)
end

-- Two slim lines of bronze run around the room, one at the height of a hand and one above the doors.
function treatments.lines(mesh,f,y,wall)
    strip(mesh,f,y+0.09,y+0.98,0.005,shade(wall,-0.1))
    strip(mesh,f,y+0.98,y+1.0,0.013,bronze)
    strip(mesh,f,y+2.25,y+2.265,0.013,bronze)
end

function treatments.worn(mesh,f,y,wall)
    strip(mesh,f,y+0.09,y+0.62,0.003,shade(wall,-0.09))
    strip(mesh,f,y+0.09,y+0.24,0.004,shade(wall,-0.17))
end

-- Square tiles with soft joints and a finishing edge. Joints narrower than this break into dashes across a room.
local function tiles(mesh,f,low,high,color,size)
    local joint = shade(color,-0.17)
    strip(mesh,f,low,high,0.005,color)
    for row=0,math.floor((high-low)/size+0.5)-1 do strip(mesh,f,low+row*size-0.006,low+row*size+0.006,0.012,joint) end
    upright(mesh,f,low,high,0.012,joint,size,0.012)
    strip(mesh,f,high,high+0.02,0.011,shade(color,-0.45))
end

local function wet(space) return space.kind=="bath" or space.kind=="kitchen" end

-- Every rectangle of a room in the look of its flat. Wet rooms are tiled instead.
function Walls.draw(mesh,level,list,unit,look,class)
    for _,f in ipairs(list) do
        local _,wall,trim = Finish.of(level.building,f.space)
        if f.space.kind=="bath" then tiles(mesh,f,level.y+0.09,level.y+(class=="slum" and 1.29 or 1.89),shade(wall,0.08),class=="reich" and 0.3 or 0.2)
        elseif f.space.kind=="kitchen" then tiles(mesh,f,level.y+0.89,level.y+1.49,look.tile,0.2) end
        if not wet(f.space) then treatments[look.walls](mesh,f,level.y,wall,trim) end
    end
end

return Walls
