local M = require("games.linden.scenery.materials")
local face = require("games.linden.scenery.traces.paint").face
local Patina = require("games.linden.klint.quarters.patina")
local pulp,ink = M.wear+0xd8c49c,M.wear+0x293d54
local Paper = {}

-- The steel ribs still show through the print. One loose shred curls out between two ribs.
local function torn(k,color)
    face(k,0,0.13,0,0.64,0.58,pulp)
    face(k,0,0.154,0.006,0.56,0.446,color)
    k:tri(-0.32,-0.16,0, -0.26,-0.48,0, -0.14,-0.16,0,pulp)
    k:tri(-0.14,-0.16,0, -0.08,-0.24,0, 0.06,-0.16,0,pulp)
    k:tri(0.06,-0.16,0, 0.15,-0.269,0.078, 0.32,-0.16,0,M.wear+0xecdcb2)
    k:tri(0.06,-0.16,0, 0.32,-0.16,0, 0.15,-0.269,0.078,M.wear+0x927c60)
    k:tri(-0.285,-0.39,0.006, -0.256,-0.35,0.006, -0.226,-0.226,0.006,color)
    face(k,0.224,-0.461,0,0.18,0.064,pulp,-6)
end

-- A two-colour open book, opposite the publisher's glazed display case.
function Paper.book(k)
    local page = k:at(-1.43,1.45,0.086)
    torn(page,ink)
    for s=-1,1,2 do
        local x,y,u,v = -0.234,0.069,-0.013,0
        if s>0 then x,y,u,v = 0.013,0,0.234,0.035 end
        page:tri(x,y,0.012, u,v,0.012, u,v+0.24,0.012,pulp)
        page:tri(x,y,0.012, u,v+0.24,0.012, x,y+0.24,0.012,pulp)
    end
end

-- The older paint tag stops just short of this torn record sleeve.
function Paper.sound(k)
    local bill = k:at(-2.024,1.45,0.086)
    torn(bill,M.wear+0x994937)
    for i,h in ipairs({0.09,0.19,0.32,0.14,0.26,0.37,0.19,0.24,0.08}) do
        face(bill,(i-5)*0.058,0.15,0.012,0.032,h,pulp)
    end
end

-- A stencil below the vision strip, with a paint run under the trailing wing.
function Paper.plane(k)
    local p = k:at(1.05,1.16,0.087)
    local blue = M.wear+0x82b4ab
    p:tri(-0.47,0.11,0, -0.18,-0.054,0, 0.47,0.248,0,blue)
    p:tri(-0.162,-0.106,0, 0.18,-0.26,0, 0.47,0.248,0,pulp)
    p:tri(-0.205,-0.102,0, -0.208,-0.201,0, -0.105,-0.161,0,blue)
    Patina.runs(p,0.085,-0.194,0.006,0.165,pulp)
    for i=1,5 do face(p,-0.19-i*0.22,-0.14-i*0.097+i*i*0.012,0,0.139,0.033,blue,28-i*7) end
end

return Paper
