local Layout = {size = 48, extent = 64}

local function solid(cell, x, z, w, d, h)
    local box = {x = cell.x + x, z = cell.z + z, w = w, d = d, h = h}
    cell.solids[#cell.solids + 1] = box
    return box
end

local function shop(cell, index, x, title)
    local door = solid(cell, x, 0, 2, 0.22, 3.2)
    door.id = cell.id * 3 + index
    cell.doors[index] = door
    local room = {door = door, title = title, x = x, index = index}
    cell.shops[index] = room
    solid(cell, x, -11, 12.8, 0.28, 16)
    for _, side in ipairs({-1, 1}) do
        solid(cell, x + side * 6.28, -5.5, 0.24, 11, 16)
        solid(cell, x + side * 3.7, 0, 5.4, 0.28, 16)
    end
    solid(cell, x + 1.5, -7.65, 6.4, 1.1, 1.08)
    for _, z in ipairs({-2.6, -6.5}) do
        solid(cell, x - 3.75, z, 2.45, 1.5, 1.05)
    end
    solid(cell, x + 4.35, -3, 1.9, 1.7, 1.05)
    for _, side in ipairs({-1, 1}) do
        solid(cell, x + side * 4.2, 2.65, 2.35, 1.35, 1.03)
        solid(cell, x + side * 5.75, 0.55, 0.85, 0.85, 1.4)
    end
end

function Layout.generate(cell)
    cell.seed = (cell.i * 13 + cell.j * 17) % 31
    cell.shops = {}
    shop(cell, 1, -12.8, "Atelier")
    shop(cell, 2, 0, "Café Linde")
    shop(cell, 3, 12.8, "Buchladen")
    for _, sign in ipairs({-1, 1}) do
        solid(cell, sign * 7.15, 6.3, 1.9, 1.9, 2.4)
        solid(cell, sign * 17.8, 7.6, 1.9, 1.9, 2.4)
        solid(cell, sign * 10.1, 7.5, 2.65, 0.84, 0.95)
        solid(cell, sign * 4.8, 8.6, 0.36, 0.36, 4)
        solid(cell, sign * 10, -16.9, 1.9, 1.9, 2.4)
    end
    solid(cell, 2.15, 1.25, 0.76, 0.6, 1.05)
    solid(cell, 0, 20.5, 38.6, 6.5, 1)
end

function Layout.room(world, point)
    local cell = world.grid:at(point.x, point.z)
    if not cell or point.z >= cell.z or point.z <= cell.z - 11 then return end
    for _, shop in ipairs(cell.shops) do
        if math.abs(point.x - shop.door.x) < 6.4 then return shop end
    end
end

return Layout
