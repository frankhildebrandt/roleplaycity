local Materials = require("games.linden.scenery.materials")
local min, max = math.min, math.max
local layers = {path = 2, lane = 3, step = 4}
local colors = {
    Materials.flags + 0xc3b297, Materials.pavers + 0xb39779,
    Materials.pavers + 0x9f6952, Materials.pavers + 0x917563,
}

-- Union the outside courses first. In a junction the inset paving wins over any edging.
local function outlines(strips, tile)
    local boxes, cuts = {}, {}
    local function inset(p, rim, layer)
        local x1, x2 = max(p.x1 + rim, tile.x), min(p.x2 - rim, tile.x + tile.size)
        local z1, z2 = max(p.z1 + rim, tile.z), min(p.z2 - rim, tile.z + tile.size)
        if x2 - x1 < 0.0001 or z2 - z1 < 0.0001 then return end
        boxes[#boxes+1] = {x1 = x1, x2 = x2, z1 = z1, z2 = z2, layer = layer}
        cuts[#cuts+1], cuts[#cuts+2] = z1, z2
    end
    for _, p in ipairs(strips) do
        inset(p, 0, 1)
        inset(p, p.kind == "step" and 0.16 or 0.115, layers[p.kind])
    end
    table.sort(cuts)
    return boxes, cuts
end

-- Merge adjoining spans of the same course, including across rows.
local function row(boxes, z1, z2, previous, faces)
    local active, cuts, current = {}, {}, {}
    for _, p in ipairs(boxes) do
        if p.z1 <= z1 and p.z2 >= z2 then
            active[#active+1] = p
            cuts[#cuts+1], cuts[#cuts+2] = p.x1, p.x2
        end
    end
    table.sort(cuts)
    local start, layer = cuts[1], 0
    for i, x in ipairs(cuts) do
        local nextLayer = 0
        if x ~= cuts[i+1] then
            for _, p in ipairs(active) do
                if x >= p.x1 and x < p.x2 then nextLayer = max(nextLayer, p.layer) end
            end
            if layer ~= nextLayer then
                if layer > 0 and x - start > 0.0001 then
                    local face = previous[start]
                    if face and face.x2 == x and face.layer == layer then
                        face.z2 = z2
                    else
                        face = {x1 = start, x2 = x, z1 = z1, z2 = z2, layer = layer, color = colors[layer]}
                        faces[#faces+1] = face
                    end
                    current[start] = face
                end
                start, layer = x, nextLayer
            end
        end
    end
    return current
end

-- No coincident triangles, even where several paths and a landing meet on a stream boundary.
return function(strips, tile)
    local boxes, cuts = outlines(strips, tile)
    local previous, faces = {}, {}
    for i = 2, #cuts do
        local a, b = cuts[i-1], cuts[i]
        if b > a then previous = row(boxes, a, b, previous, faces) end
    end
    return faces
end
