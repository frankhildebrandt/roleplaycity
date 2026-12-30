local Library = require("scripts.characters.zones.library")
local Look = require("games.linden.character.look")
local Pieces = require("scripts.characters.zones.pieces")
local Places = require("games.linden.closet.places")
local Relief = require("scripts.characters.zones.relief")
local Zoning = require("games.linden.character.zoning")

-- Derive from the finished meshes where the tailor can sew on an applique: smooth cloth on both bodies.
local slots = {"coat", "jacket", "top", "vest", "dress"}
-- "build/roleplaycity test zones write" stores the result as games/linden/closet/place_table.lua.
-- Half the size of the largest emblem at scale one, and the band beside an open front.
local emblem, band = {0.123, 0.121}, {0.006, 0.028, 0.118}
-- A hood, a neckline or a second layer steps more than this between two cells.
local cell, step = 0.0065, 0.008
-- A seam below an emblem and a facing below a trimming may stand up this far. Pockets and zips are thicker.
local seam, facing = 0.0015, 0.0029

-- Draw the cloth and, apart from it, the pockets, zips and badges that stay on the cut.
local function views(garment, name, original, left, bottom, right, top, size)
    local pieces, back = garment.pieces, Places[name].back == true
    local cloth, kept = Relief.new(left, bottom, right, top, size), Relief.new(left, bottom, right, top, size)
    cloth:draw(garment.points, garment.corners, back, function(corner) return not pieces:ornament(corner) end)
    kept:draw(garment.points, garment.corners, back, function(corner)
        return pieces:ornament(corner) and not (original and pieces:within(corner, original, back))
    end)
    return cloth, kept
end

local function free(cloth, kept, column, row, raised)
    local ornament = kept:at(column, row)
    return cloth:smooth(column, row, step) and not (ornament and ornament > cloth:at(column, row) + raised)
end

local function emblemFits(garment, name, body, original)
    local scale, x, y = Places.scale(name, body), Places.middle(name, body)
    local columns, rows = math.ceil(emblem[1] * scale / cell), math.ceil(emblem[2] * scale / cell)
    local width, height = (columns + 1) * cell, (rows + 1) * cell
    local cloth, kept = views(garment, name, original, x - width, y - height, x + width, y + height, cell)
    for row = -rows, rows do
        for column = -columns, columns do
            local round = (column / columns)^2 + (row / rows)^2 <= 1.3
            if round and not free(cloth, kept, column + columns + 1, row + rows + 1, seam) then return false end
        end
    end
    return true
end

-- The front has to stand open along the whole band. A shirt or a buttoned jacket has no free edge.
local function edgeFits(garment, name, body)
    local fine, limit, _, y = 0.004, 0.13, Places.middle(name, body)
    for _, side in ipairs({-1, 1}) do
        local cloth, kept = views(garment, name, nil, math.min(0, side * limit), y - band[3],
                                  math.max(0, side * limit), y + band[3], fine)
        local function column(i) return side > 0 and i or cloth.columns - i end
        for row = 0, cloth.rows, 2 do
            local edge = 0
            while edge <= cloth.columns and not cloth:at(column(edge), row) do edge = edge + 1 end
            if edge < 3 or edge > cloth.columns - 8 then return false end
            for i = edge + math.floor(band[1] / fine), edge + math.ceil(band[2] / fine) do
                if not free(cloth, kept, column(i), row, facing) then return false end
            end
        end
    end
    return true
end

local tests = {{"chestL", 1, emblemFits}, {"chestR", 2, emblemFits}, {"front", 4, edgeFits}, {"back", 8, emblemFits}}

local function garments(meshes, open)
    local list = {}
    for _, mesh in ipairs(meshes or {}) do
        local owned, base = Zoning.owner(mesh.name)
        if owned and base == "main" then
            local points, corners = open(mesh.path):shape(mesh.name)
            list[#list + 1] = {points = points, corners = corners, pieces = Pieces.new(points, corners),
                               body = mesh.path:find("female", 1, true) and 2 or 1}
        end
    end
    return list
end

local function digit(meshes, slot, cut, open)
    local value, worn = 0, garments(meshes, open)
    for _, test in ipairs(#worn > 0 and tests or {}) do
        local fits = true
        for _, garment in ipairs(worn) do
            local original = Places.original(test[1], slot, cut, garment.body)
            fits = fits and test[3](garment, test[1], garment.body, original)
        end
        if fits then value = value + test[2] end
    end
    return ("%x"):format(value)
end

return function(cuts)
    local libraries, lines = {}, {}
    local function open(path)
        libraries[path] = libraries[path] or Library.open(path)
        return libraries[path]
    end
    for _, slot in ipairs(slots) do
        local digits = {}
        for cut = 1, Look.limits[slot] do digits[cut] = digit(cuts[slot][cut], slot, cut, open) end
        lines[#lines + 1] = ('    %s = "%s",\n'):format(slot, table.concat(digits))
    end
    return "-- Written by scripts/characters/zones/places.lua. One digit per cut: 1 left chest, 2 right chest, 4 front edge, 8 back.\n"
        .. "return {\n" .. table.concat(lines) .. "}\n"
end
