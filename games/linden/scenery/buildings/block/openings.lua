-- Shared by the near model and the plain walls in the distance, so nothing moves between them.
local Openings = {
    step = 0.12, plinth = 0.46, cornice = 3.7,
    flat = {w = 1.92, h = 1.68}, door = {w = 2.1, h = 2.56}, back = {w = 1.14, h = 2.2},
}
local sill, tall = 2.33, 1.5

function Openings.storey(p, level)
    return 3.8 + (level - 0.5) * p.step
end

-- Height and size of a window in the raised ground floor. High panes light the laundry on the courtyard side.
function Openings.ground(front, column)
    if column == 0 and not front then return 2.88, 1.2, 0.56 end
    return sill, 1.92, tall
end

function Openings.side()
    return sill, 1.78, tall
end

-- Flat roofs go with one tall strip of glass. Otherwise every landing between two storeys has a window.
function Openings.stairs(p)
    if p.flat then
        local low, high = 4.35, p.eave - 0.95
        return {{y = (low + high) / 2, w = 1.36, h = high - low, strip = true}}
    end
    local list = {}
    for level = 1, p.floors - 1 do list[level] = {y = 3.8 + level * p.step, w = 1.42, h = 1.3} end
    return list
end

-- The tiled picture between the canopy and the first landing.
function Openings.picture(p)
    return not p.flat and {y = 3.8 + 0.44 * p.step, size = 1.5} or nil
end

return Openings
