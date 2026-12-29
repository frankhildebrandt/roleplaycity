local Local = require("engine.packages.local_source")
local Models = {}

local function box(b)
    for _, key in ipairs({"x", "y", "z", "w", "h", "d"}) do
        assert(type(b[key]) == "number" and math.abs(b[key]) < 10000, "Ungültige Modellgrenzen")
    end
    assert(b.w > 0 and b.h > 0 and b.d > 0 and math.abs(b.yaw or 0) <= 360, "Ungültiger Kollisionskörper")
end

local function prepare(asset, shape)
    for i, level in ipairs(shape.levels) do
        assert(asset.model:matches(i-1, #shape.levels, level.batches, level.triangles),
               "Modell und Manifest passen nicht zusammen. Beide neu importieren.")
        assert(asset.model:prepare(i-1, false), "Modell ist noch nicht bereit")
    end
end

-- Load every LOD and texture before replacing any live reference, even if the prop is off camera.
function Models.open(root, id, original)
    local shape = Local.read(root .. "/manifest.lua", {}, 512 * 1024)
    assert(#shape.levels > 0 and #shape.levels <= 3 and #shape.colliders <= 4096, "Ungültiges Manifest")
    shape.file, shape.id, shape.range = root .. "/model.glb", id, original and original.range
    box(shape.bounds)
    for _, collider in ipairs(shape.colliders) do box(collider) end
    local asset = {shape=shape, model=StaticModel.new(shape.file), drafts={}, batches={}, prepared={}}
    local ok, err = pcall(prepare, asset, shape)
    if not ok then
        asset.model:release()
        error(err, 0)
    end
    return asset
end

return Models
