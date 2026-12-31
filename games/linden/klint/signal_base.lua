local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Terrain = require("games.linden.island.terrain")
local casting, flange = M.iron+0x414b46, M.iron+0x56605b
local zinc, gasket = M.iron+0xa19c89, 0x1d2422
local washer = {1,1,1,1,1,1,1,1}

-- The four studs clear the bell of the casting and sit inside the chamfered corners.
local function anchor(k,x,y,z)
    Paint.spot(k,x,y+0.001,z,0.024,0.024,0x674937,washer)
    k:post(x,y-0.003,z,0.018,0.027,zinc,0.016,6)
end

-- Local -X and +Z both face the junction. The inspection cover follows that bisector.
local function hatch(k)
    local face = k:at(0,0.374,0,-45)
    face:box(0,0,0.132,0.124,0.222,0.044,gasket)
    face:bevel(0,0,0.143,0.118,0.216,0.041,flange,0.014,0.006)
    for s=-1,1,2 do
        Paint.face(face,0,0.079*s,0.165,0.014,0.014,zinc,45)
        Paint.face(face,0,0.079*s,0.166,0.012,0.002,gasket,25*s)
    end
end

-- The pavement at the waterfront sits lower than the slabs on the regular grid.
return function(k,head)
    local y = Terrain.height(head.x,head.z)
    k:box(0,y-0.003,0,0.329,0.026,0.329,gasket)
    k:bevel(0,y+0.031,0,0.372,0.046,0.372,flange,0.033,0.007)
    for s=-1,1,2 do
        anchor(k,0.131*s,y+0.054,-0.131)
        anchor(k,0.131*s,y+0.054,0.131)
    end
    k:post(0,y+0.051,0,0.157,0.49-y,casting,0.135,12)
    k:post(0,0.529,0,0.146,0.087,flange,0.105,12)
    hatch(k)
end
