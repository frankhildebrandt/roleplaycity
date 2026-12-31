local paving = require("games.linden.scenery.alleys.paving")
local min, max = math.min, math.max
local layers = {path = 2, lane = 3, step = 4}

-- Union the outside courses first. In a junction the inset paving wins over any edging.
local function outlines(strips, tile)
    local boxes, cuts = {}, {}
    local function inset(p, rim, layer, color)
        local x1, x2 = max(p.x1 + rim, tile.x), min(p.x2 - rim, tile.x + tile.size)
        local z1, z2 = max(p.z1 + rim, tile.z), min(p.z2 - rim, tile.z + tile.size)
        if x2 - x1 < 0.0001 or z2 - z1 < 0.0001 then return end
        boxes[#boxes+1] = {x1 = x1, x2 = x2, z1 = z1, z2 = z2, layer = layer, color = color}
        cuts[#cuts+1], cuts[#cuts+2] = z1, z2
    end
    for _, p in ipairs(strips) do
        local rim, fill = paving(p)
        inset(p, 0, 1, rim)
        inset(p, p.kind == "step" and 0.16 or 0.115, layers[p.kind], fill)
    end
    table.sort(cuts)
    return boxes, cuts
end

-- Where two rims meet, keep the darker damp stone regardless of strip order.
local function surface(active, x)
    local layer, color = 0
    for _, p in ipairs(active) do
        if x >= p.x1 and x < p.x2 then
            if p.layer > layer then layer, color = p.layer, p.color
            elseif p.layer == layer then color = min(color, p.color) end
        end
    end
    return layer, color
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
    local start, layer, color = cuts[1], 0
    for i, x in ipairs(cuts) do
        if x ~= cuts[i+1] then
            local nextLayer, nextColor = surface(active, x)
            if layer ~= nextLayer or color ~= nextColor then
                if layer > 0 and x - start > 0.0001 then
                    local face = previous[start]
                    if face and face.x2 == x and face.layer == layer and face.color == color then
                        face.z2 = z2
                    else
                        face = {x1 = start, x2 = x, z1 = z1, z2 = z2, layer = layer, color = color}
                        faces[#faces+1] = face
                    end
                    current[start] = face
                end
                start, layer, color = x, nextLayer, nextColor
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
