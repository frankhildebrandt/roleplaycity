local Lookout = require("games.linden.island.lookout")
local Alleys = require("games.linden.island.alleys")
local terrain = require("games.linden.island.terrain").sampler(true)
local Kit = require("games.linden.scenery.buildings.kit")
local Materials = require("games.linden.scenery.materials")
local Rural = require("games.linden.scenery.buildings.rural")
local Probe = require("tests.coastline_probe")
local limits = {lookout = {4400, 792, 504, 376}, barn = {520, 168, 54, 44}}

-- Check the complete walking surface at each collision height and the front of each timber.
local function surfaces(b)
    local faces, steps = {}, 0
    local function front(x, z, w, h, sill)
        faces[#faces+1] = {x=x, z=z, w=w, area=w*h, sill=sill}
    end
    if b.kind == "lookout" then
        local sill
        Lookout.parts(b, function(kind, x, y, z, w, h, d)
            if kind == "tread" then
                faces[#faces+1] = {x=x, y=y+h/2, z=z, w=w, d=d, area=w*d}
                steps = steps+1
            elseif kind == "foot" then
                sill = y+h/2
            elseif kind == "post" or kind == "leg" then
                front(x, z+d/2, w*0.85, h, kind == "leg" and sill)
            end
        end)
        assert(steps == 64, "Missing steps at Adlerhöhe")
    else
        local gate, height, z = b.w*0.95*0.28, b.h*0.59*0.82, b.d*0.46
        front(0, z+0.095, gate, height)
        for i = -1, 1 do front(i*gate/2, z+0.215, 0.22*0.85, height) end
        for s = -1, 1, 2 do front(s*b.w*0.95*0.487, z+0.14, 0.25*0.85, b.h*0.59) end
    end
    return faces
end

-- The apron stops short of the corner posts where the ground falls away.
local function contact(b, face)
    for s = -1, 1, 2 do
        local x, z = b.x+b.facing*(face.x+s*face.w/2), b.z+b.facing*face.z
        local ground = terrain(x, z) + (Alleys.near(x, z, 0) and 0.006 or 0)
        assert(b.y+face.base <= ground+1e-6, "Floating barn timber")
    end
end

-- Measure in the local frame before the kit turns the building to face the approach.
local function near(k, b)
    local faces = surfaces(b)
    function k:tri(x,y,z, u,v,w, a,h,c, color)
        Kit.tri(self, x,y,z, u,v,w, a,h,c, color)
        local up = (w-z)*(a-x)-(u-x)*(c-z)
        local forward = (u-x)*(h-y)-(v-y)*(a-x)
        local peak = math.max(y,v,h)
        for _, face in ipairs(faces) do
            local area
            if face.y then
                if y == face.y and v == y and h == y then
                    assert(math.max(math.abs(z-face.z), math.abs(w-face.z), math.abs(c-face.z)) <= face.d/2+1e-6)
                    area = up
                elseif peak == face.y and up > 1e-5 and forward*face.x < -1e-5 then
                    face.nose = true
                end
            elseif z == w and w == c and math.abs(z-face.z) < 1e-6 and math.abs((x+u+a)/3-face.x) < face.w/2 then
                area = forward
            end
            if area then
                assert(area > 0, "Inward timber face")
                assert(color-color%0x1000000 == Materials.planks, "Missing wood grain")
                assert(math.max(math.abs(x-face.x), math.abs(u-face.x), math.abs(a-face.x)) <= face.w/2+1e-6)
                face.area = face.area - area/2
                face.base = math.min(face.base or y, y, v, h)
                if not face.sill or peak > face.sill then
                    face.first = face.first or color
                    face.worn = face.worn or color ~= face.first
                end
            end
        end
    end
    Rural[b.kind](k, b)
    for _, face in ipairs(faces) do
        assert(math.abs(face.area) < 1e-6, "Gap or overlap in timber surface")
        assert(face.worn, "Missing wear on timber")
        if face.y then assert(face.nose, "Missing downhill chamfer") end
        if b.kind == "barn" then contact(b, face) end
    end
end

return function(b)
    local previous = math.huge
    for detail = 0, 3 do
        local g = Probe.new(b, detail, true)
        local k = Kit.new(g, b, detail)
        if detail == 0 then near(k, b) else Rural[b.kind](k, b) end
        assert(g.count > 0 and g.count < previous, "Missing rural detail reduction")
        assert(g.count <= limits[b.kind][detail+1], "Rural mesh exceeded triangle budget")
        previous = g.count
    end
end
