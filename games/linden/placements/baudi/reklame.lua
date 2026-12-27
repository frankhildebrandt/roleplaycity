-- The two artwork variants alternate on the approaches to the city and ferry.
local boards = {
    {-970, -6530, 153}, {394, -3086, -163}, {-3504, -711, 75}, {3085, -2080, 110},
    {-118, -226, 153}, {228, 23, 110}, {-12, 686, -175}, {483, 2235, 99}, {431, 3379, -25},
}

return function(objects)
    for i, point in ipairs(boards) do
        local model = "baudi_hof_reklame" .. (1 + (i - 1) % 2)
        objects:place(model, {x = point[1], z = point[2], yaw = point[3]})
    end
end
