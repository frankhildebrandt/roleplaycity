-- Pipe the actual sewn outer panels to mask_clearance.py without opening a graphics context.
package.path = "./?/init.lua;" .. package.path
local Look = require("games.linden.character.look")
local faces = require("tests.mask_faces")
local Panel = require("games.linden.character.accessories.mask_panel")
local fit = require("games.linden.character.accessories.mask_fit")
local cuts = require("games.linden.character.accessories.mask_patterns")
local rigid = {
    [20] = require("games.linden.character.accessories.mask_leaves"),
    [22] = require("games.linden.character.accessories.kaizeug.domino"),
    [24] = require("games.linden.character.accessories.kaizeug.cage"),
    [25] = require("games.linden.character.accessories.kaizeug.shield"),
    [27] = require("games.linden.character.accessories.kaizeug.snorkel"),
}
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

-- Sample the rims, steel bars, glass and outer nose pocket. The soft seals intentionally touch skin.
local function shell(look, far, id, build)
    local probe = {oval = skip, triangle = skip}
    local function point(p)
        if math.abs(p[1]) < (nose and 16 or 68) and p[3] < -95 then
            io.write(("%d 1 %d %.4f %.4f %.4f\n"):format(id, far and 1 or 0, unpack(p)))
        end
    end
    function probe:strip(a, b)
        if id ~= 20 and id ~= 22 then return end
        for i, p in ipairs(a) do
            point(p)
            point(b[i])
        end
    end
    function probe:tube(a, b, radius)
        if id ~= 24 or radius > 5 then return end
        point({a[1], a[2], a[3]+radius})
        point({b[1], b[2], b[3]+radius})
    end
    function probe:box(x, y, z, w, h, d)
        if id ~= 25 or w < 100 then return end
        for i = -4, 4 do
            for j = -4, 4 do point({x+i*w/8, y+j*h/8, z+d/2}) end
        end
    end
    function probe:loft(rows, n, shape)
        assert(id == 27)
        for _, row in ipairs(rows) do
            local y, w, d = unpack(row)
            for i = -math.floor(n/4), math.floor(n/4) do
                local a = 2*math.pi*i/n
                point(shape(w*math.sin(a), y, -d*math.cos(a), a))
            end
        end
    end
    build(probe, look, far)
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
    for _, far in ipairs({false, true}) do
        for id, build in pairs(rigid) do shell(look, far, id, build) end
    end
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
