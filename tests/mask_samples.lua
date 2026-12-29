-- Pipe the actual sewn outer panels to mask_clearance.py without opening a graphics context.
package.path = "./?/init.lua;" .. package.path
local Look = require("games.linden.character.look")
local faces = require("tests.mask_faces")
local Panel = require("games.linden.character.accessories.mask_panel")
local fit = require("games.linden.character.accessories.mask_fit")
local cuts = require("games.linden.character.accessories.mask_patterns")
local leaves = require("games.linden.character.accessories.mask_leaves")
local function skip() end
local mesh = {tube = skip, oval = skip, strip = skip, loft = skip}
local nose = arg[1] == "--nose"
local rows, half, du, dv = 28, 10, 1/12, 1/28

-- Cross the two cheek widths with all endpoint combinations of the five nasal targets.
if nose then
    local variants = {}
    rows, half, du, dv = 16, 4, 1/18, 1/40
    for _, base in ipairs({faces.broad, faces.narrow}) do
        for bits = 0, 31 do
            local variant = {}
            for name, value in pairs(base) do variant[name] = value end
            for i, name in ipairs({"tip", "bridge", "nose", "depth", "noseLength"}) do
                variant[name] = bit.band(bits, 2^(i-1)) == 0 and 1 or Look.limits[name]
            end
            variants[#variants+1] = variant
        end
    end
    faces = variants
end

local function sample(look, far)
    local lines, shape = fit(look)
    local p = Panel.new(mesh, lines, shape, far)
    cuts[look.mask](p)
    for i = 0, rows do
        for j = -half, half do
            local q = p:at(j*du, i*dv)
            io.write(("%d %d %d %.4f %.4f %.4f\n"):format(look.mask, look.eyewear, far and 1 or 0, unpack(q)))
        end
    end
end

-- This rigid eye mask has no sewn panel. Sample the carved rims and the bend over the nose.
local function eyeMask(look, far)
    local probe = {tube = skip, oval = skip}
    local function point(p)
        if math.abs(p[1]) < (nose and 16 or 68) and p[3] < -95 then
            io.write(("20 1 %d %.4f %.4f %.4f\n"):format(far and 1 or 0, unpack(p)))
        end
    end
    function probe:strip(a, b)
        for i, p in ipairs(a) do
            point(p)
            point(b[i])
        end
    end
    leaves(probe, look, far)
end

-- Pass the corresponding GLB targets along with each group of sample coordinates.
local function sweep(body, profile, face)
    local look = Look.neutral()
    look.body, look.profile = body, profile
    for key, value in pairs(face) do look[key] = value end
    io.write("#", body)
    if profile > 1 then io.write(" profile", profile) end
    if face.shape then io.write(face.shape == 1 and " round" or " square") end
    if face.age then io.write(" age") end
    for _, key in ipairs(Look.morphs) do
        if face[key] then
            assert(face[key] == 1 or face[key] == Look.limits[key])
            io.write(" ", key, face[key] == 1 and "-decr" or "-incr")
        end
    end
    io.write("\n")
    eyeMask(look, false)
    eyeMask(look, true)
    for _, frame in ipairs({1, 32, 38, 39, 40, 41}) do
        look.eyewear = frame
        for id = frame >= 38 and 17 or 5, Look.limits.mask do
            if cuts[id] then
                look.mask = id
                sample(look, false)
                sample(look, true)
            end
        end
    end
end

for body = 1, 2 do
    for profile = 1, 3 do
        for _, face in pairs(faces) do sweep(body, profile, face) end
    end
end
