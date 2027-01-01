local Models = {}
local loaded, steps = {}, {9, 34}

-- Every figure and every bag on the ground shares the same meshes.
local function load(path)
    local model = loaded[path]
    if not model then
        model = {asset = StaticModel.new(path), ready = {}}
        loaded[path] = model
    end
    return model
end

-- Read the given models while the loading screen is up, so the first bag in sight does not hold up a frame.
function Models.warm(paths)
    for _, path in ipairs(paths) do
        local model = load(path)
        for detail = 0, #steps do model.ready[detail] = model.asset:prepare(detail, false) end
    end
end

local function level(distance)
    return (distance or 0) < steps[1] and 0 or distance < steps[2] and 1 or 2
end

-- Draw one model at a row of Turns.place.
function Models.draw(renderer, path, row, distance)
    local model, detail = load(path), level(distance)
    if not model.ready[detail] then model.ready[detail] = model.asset:prepare(detail, false) end
    renderer:objects(model.asset, detail, row, true)
end

return Models
