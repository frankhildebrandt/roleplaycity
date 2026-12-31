local Scenery = require("games.linden.scenery")
local Traces = require("games.linden.scenery.traces")
local Buckets = require("engine.world.buckets")
local abs, min, max = math.abs, math.min, math.max
local Surfaces = {}
Surfaces.__index = Surfaces

-- Capture the existing architecture, furniture, slabs and rails in world coordinates.
function Surfaces:add(x,y,z, rx,ry,rz)
    if self.planting then return end
    x, z = x + self.cell.x, z + self.cell.z
    local part = {left=x-rx, right=x+rx, back=z-rz, front=z+rz, bottom=y-ry, top=y+ry}
    self.parts:add(part, x-rx-1, z-rz-1, x+rx+1, z+rz+1)
end

function Surfaces:box(x,y,z, w,h,d, color,yaw,pitch,roll)
    local c, s = abs(math.cos(yaw or 0)), abs(math.sin(yaw or 0))
    local width = w + h*abs(math.sin(roll or 0))
    local depth = d + h*abs(math.sin(pitch or 0))
    local height = h + w*abs(math.sin(roll or 0)) + d*abs(math.sin(pitch or 0))
    self:add(x,y,z, (width*c+depth*s)/2,height/2,(depth*c+width*s)/2)
end

function Surfaces:tube(x,y,z, u,v,w, r,tip)
    if x == u and z == w then
        self:add(x,(y+v)/2,z, max(r,tip),abs(y-v)/2,max(r,tip))
    else
        local radius = max(r,tip)
        self:add((x+u)/2,(y+v)/2,(z+w)/2, abs(x-u)/2+radius,abs(y-v)/2+radius,abs(z-w)/2+radius)
    end
end

function Surfaces:triangle(x,y,z, u,v,w, a,b,c)
    if self.planting or not (x == u and u == a or y == v and v == b or z == w and w == c) then return end
    local left, right, low, high, back, front = min(x,u,a), max(x,u,a), min(y,v,b), max(y,v,b), min(z,w,c), max(z,w,c)
    self:add((left+right)/2,(low+high)/2,(back+front)/2, (right-left)/2,(high-low)/2,(front-back)/2)
end

function Surfaces:plant()
    self.planting = true
    return true
end

function Surfaces:still() self.planting = false end
function Surfaces:upload() self.uploads = self.uploads + 1 end
function Surfaces:vertexCount() return 0 end
function Surfaces:wallUV(first, x, y, z, w, d)
    assert(first == 0 and x and y and z and w > 0 and d > 0)
end
function Surfaces:grass() end
function Surfaces:fern() end
function Surfaces:joint(x,y,z, w,d) self:add(x,y,z, w/2,0,d/2) end
function Surfaces:flag() end
function Surfaces:hem() end
function Surfaces:sheet() end
Surfaces.oval = Surfaces.add

-- Run the real tile builder with the traces disconnected. Restore the engine before assertions.
function Surfaces.read(cells)
    local api, draw = Geometry, Traces.draw
    local builds, calls = 0, 0
    local parts = Buckets.new(4)
    local mesh = setmetatable({parts = parts, uploads = 0}, Surfaces)
    Geometry = {new = function()
        builds = builds+1
        return mesh
    end, planted = function() return true end}
    Traces.draw = function(g, cell, detail)
        assert(g == mesh and cell == mesh.cell and detail == 0 and calls == mesh.uploads)
        calls = calls+1
    end
    local ok, err = pcall(function()
        for _, cell in ipairs(cells) do
            mesh.cell = cell
            Scenery.tile(cell, 0)
        end
    end)
    Geometry, Traces.draw = api, draw
    assert(ok, err)
    assert(mesh.uploads == #cells and calls == #cells and builds == #cells)
    return parts
end

return Surfaces
