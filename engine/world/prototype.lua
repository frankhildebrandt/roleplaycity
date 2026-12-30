local Prototype = {}

local function validSize(box)
    return box.w and box.w > 0 and box.h and box.h > 0 and box.d and box.d > 0
end

-- A draft may be one solid box or several walls with an actual entrance.
local function draft(blocks)
    local bounds = {x = 0, y = 0, z = 0, w = 0, h = 0, d = 0}
    local parts = {}
    for _, block in ipairs(blocks) do
        assert(validSize(block), "Draft boxes need positive w, h and d")
        local x, y, z = block.x or 0, block.y or block.h / 2, block.z or 0
        parts[#parts + 1] = {
            x = x, y = y, z = z, w = block.w, h = block.h, d = block.d, color = block.color or 0x9cadb1,
        }
        bounds.w = math.max(bounds.w, math.abs(x) * 2 + block.w)
        bounds.h = math.max(bounds.h, y + block.h / 2)
        bounds.d = math.max(bounds.d, math.abs(z) * 2 + block.d)
    end
    bounds.y = bounds.h / 2
    assert(validSize(bounds), "Empty draft")
    return {bounds = bounds, colliders = parts, blocks = parts}
end

-- Model files are client-only. The server needs just the generated placement manifest. A draft that grows is
-- drawn with its cell, see Objects:planted.
function Prototype.load(id, config)
    assert(id:match("^[a-z][a-z0-9_]*$"), "Invalid object name " .. id)
    local path = "assets/objects/" .. id .. "/"
    local file = io.open(path .. "manifest.lua", "rb")
    local data
    if file then
        file:close()
        data = require("assets.objects." .. id .. ".manifest")
        assert(data.levels and #data.levels > 0 and validSize(data.bounds), "Invalid object " .. id)
    else
        assert(config.draft, "Missing " .. id .. ". Import a GLB or define a draft")
        data = draft(config.draft)
    end
    local drawn = not data.levels and config or {}
    return {
        grow = drawn.grow, sketch = drawn.sketch,
        id = id, file = path .. "model.glb", levels = data.levels, blocks = data.blocks,
        bounds = drawn.bounds or data.bounds, colliders = data.colliders, seats = config.seats, range = config.range, cloth = config.cloth,
    }
end

return Prototype
