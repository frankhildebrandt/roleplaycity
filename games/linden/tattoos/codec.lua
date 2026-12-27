local symbols = require("games.linden.symbols")
local regions = require("games.linden.tattoos.regions")
local motifs = require("games.linden.tattoos.motifs")
local Ink = {regions = regions, motifs = motifs}
Ink.colors = {"Blaugrau", "Schwarz", "Petrol", "Blau", "Weinrot", "Schiefer", "Violett", "Siena"}
Ink.dyes = {0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32}
local fields = {"motif", "dye", "size", "angle", "x", "y"}
local low, high = {1,1,1,0,0,0}, {#motifs,#Ink.colors,9,23,16,16}

function Ink.default()
    return {motif = 1, dye = 1, size = 5, angle = 0, x = 8, y = 8}
end

-- Seven printable symbols per tattoo. One canonical order avoids redundant texture uploads.
function Ink.encode(designs)
    local parts = {}
    for region = 1, #regions do
        local design = designs[region]
        if design then
            local code = symbols[region]
            for i, field in ipairs(fields) do
                local n = design[field]
                if not symbols[n] or n < low[i] or n > high[i] then return end
                code = code .. symbols[n]
            end
            parts[#parts+1] = code
        end
    end
    return table.concat(parts)
end

function Ink.decode(code)
    if type(code) ~= "string" or #code > #regions*7 or #code % 7 ~= 0 then return end
    local designs, last = {}, 0
    for start = 1, #code, 7 do
        local region = symbols.index[code:byte(start)]
        if not regions[region] or region <= last then return end
        local design = {}
        for i, field in ipairs(fields) do
            local n = symbols.index[code:byte(start+i)]
            if not n or n < low[i] or n > high[i] then return end
            design[field] = n
        end
        designs[region], last = design, region
    end
    return designs
end

function Ink.valid(code)
    return code == "" or Ink.decode(code) ~= nil
end

return Ink
