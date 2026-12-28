local Visibility = require("engine.client.object_visibility")

-- Project two visibility updates ahead, inside the existing 24 m padding. Ignore placement edits and jumps.
return function(objects, player)
    if not objects.x or objects.onerror then return {} end
    local dx, dz = player.x - objects.x, player.z - objects.z
    local length = math.sqrt(dx*dx + dz*dz)
    if length < 8 or length > 32 then return {} end
    local sx, sz = dx / length, dz / length
    local eye = {x = player.x + sx * 16, z = player.z + sz * 16}
    local view = {eye = eye, prediction = true}
    local queue, files, seen = {}, {}, {[0] = {}, [1] = {}, [2] = {}}
    for _, item in ipairs(objects.nearby) do
        local shape = item.shape
        local x, z = item.cx - eye.x, item.cz - eye.z
        local ahead = x*sx + z*sz + item.radius
        local approach = ahead > math.abs(x*sz - z*sx) * 0.5
        local level = shape.levels and approach and Visibility.level(objects, item, view, sx, sz)
        if level then
            level = math.min(level, #shape.levels - 1)
            local asset = objects.cache[shape]
            if not seen[level][shape] and not (asset and asset.prepared[level]) then
                seen[level][shape], files[shape] = true, true
                queue[#queue + 1] = {shape = shape, level = level, distance = x*x + z*z}
            end
        end
    end
    -- Distant lamps can request a whole group on its first frame in the padded list.
    -- Read those GLBs from the existing bucket ahead of time, without uploading their materials.
    for _, item in ipairs(objects.overview) do
        local shape = item.shape
        if shape.levels and not objects.cache[shape] and not files[shape] then
            local x, z = item.cx - eye.x, item.cz - eye.z
            if x*sx + z*sz + item.radius > 0 and Visibility.near(item, eye.x, eye.z, objects.range) then
                files[shape] = true
                queue[#queue + 1] = {shape = shape, distance = x*x + z*z}
            end
        end
    end
    table.sort(queue, function(a, b) return a.distance > b.distance end)
    return queue
end
