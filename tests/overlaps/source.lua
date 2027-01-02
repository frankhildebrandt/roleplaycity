-- The scenery that players see, as plain faces. Every part remembers the lines of Lua that have drawn it.
local Scenery = require("games.linden.scenery")
local Source = {}
local drawing = {"box", "tube", "oval", "triangle", "stamp", "grid", "plant", "card", "grass", "fern", "joint"}

local starts, stacks, rooted
-- Templates are geometries of their own. Only what reaches the mesh of the cell counts, so the stamp is the source.
for _, name in ipairs(drawing) do
    local draw = Geometry[name]
    Geometry[name] = function(g, ...)
        if starts and g == starts.mesh and not rooted then
            local n = #starts + 1
            starts[n], stacks[n] = g:vertexCount(), debug.traceback("", 2)
            -- A plant is one part, whether it grows from single triangles or comes back from the cache of prototypes.
            rooted = name == "plant"
        end
        return draw(g, ...)
    end
end
local still = Geometry.still
function Geometry:still()
    if starts and self == starts.mesh then rooted = false end
    return still(self)
end

-- From the outside in, without the frames of this tool and of the scenery's entry.
local function frames(stack)
    local list = {}
    for line in stack:gmatch("\n\t([^\n]+)") do
        local place = line:match("^%.?/?([%w_/%.]+%.lua:%d+)")
        if place and place:find("^games/linden/scenery/init%.lua:") then
            table.insert(list, 1, place)
            break
        end
        if place then table.insert(list, 1, place) end
    end
    return list
end

local function drawn(draw)
    local g = nil
    local new = Geometry.new
    starts, stacks = {}, {}
    -- The first geometry is the one that the scenery returns.
    Geometry.new = function()
        local fresh = new()
        if not g then g, starts.mesh = fresh, fresh end
        return fresh
    end
    local ok, err = pcall(draw)
    Geometry.new = new
    local first, traces = starts, stacks
    starts, stacks, rooted = nil, nil, nil
    if not ok then error(err, 0) end
    local mesh = scan.mesh(g, first)
    return {mesh = mesh, trace = function(part)
        local stack = traces[part]
        if type(stack) == "string" then
            stack = frames(stack)
            traces[part] = stack
        end
        return stack or {}
    end}
end

function Source.tile(cell, detail)
    return drawn(function() return Scenery.tile(cell, detail) end)
end

local models = {}
function Source.model(shape)
    local model = models[shape]
    if model then return model end
    local label = {"Modell " .. shape.id}
    if shape.levels then
        model = {mesh = scan.model(shape.file)}
    else
        model = drawn(function()
            local g = Geometry.new()
            if shape.sketch then return shape.sketch(g, 1) end
            for _, b in ipairs(shape.blocks) do g:box(b.x, b.y, b.z, b.w, b.h, b.d, b.color) end
        end)
    end
    model.id, model.trace = shape.id, function() return label end
    models[shape] = model
    return model
end

return Source
