-- A slab with an iron or wooden railing. Farther away a single panel stands in for the bars.
return function(k, x, y, z, width, depth, color)
    k:box(x, y, z + depth / 2, width, 0.19, depth, color)
    if k.detail > 0 then
        k:panel(x, y + 0.48, z + depth, width, 0.9, color)
        return
    end
    k:box(x, y + 0.89, z + depth, width, 0.15, 0.13, color)
    for s = -1, 1, 2 do
        k:box(x + s * (width / 2 - 0.06), y + 0.89, z + depth / 2, 0.12, 0.13, depth, color)
    end
    local count = math.ceil(width / 0.48)
    for i = 0, count do
        k:box(x + (i / count - 0.5) * (width - 0.14), y + 0.47, z + depth, 0.1, 0.87, 0.1, color)
    end
end
