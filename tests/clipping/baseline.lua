local Outfits = require("tests.clipping.outfits")
local Scan = require("tests.clipping.scan")
local Baseline = {}

local file = "tests/clipping/known.lua"
local first, outfits = 1, 300
-- Record every spot, but point out only clearly larger ones. Rounding differs a little between machines.
local clear = 2

local function collect(catalogue)
    local spots = {}
    Scan.search(first, catalogue, function(seed, found)
        for _, spot in ipairs(found) do spots[#spots + 1] = spot end
        return seed < first + outfits - 1
    end)
    return spots
end

-- Point out spots of the fixed outfits that are not on the list. They are hints for rework and never fail the check.
-- The catalogue in the file keeps the outfits the same.
function Baseline.check(report)
    local stored, known, fresh = require("tests.clipping.known"), {}, {}
    for _, name in ipairs(stored.spots) do known[name] = true end
    for _, spot in ipairs(collect(stored.catalogue)) do
        if not known[spot.name] and spot.area >= clear then fresh[#fresh + 1] = spot end
        known[spot.name] = nil
    end
    report("clipping-new", fresh)
    local gone = 0
    for name in pairs(known) do
        gone = gone + 1
        print("Fixed: " .. name)
    end
    if gone > 0 then print("Run check3d clipping record to drop the fixed spots from the list.") end
    print(("Clipping | %d outfits, %d new spots, %d known, %d fixed"):format(outfits, #fresh, #stored.spots - gone, gone))
end

function Baseline.record()
    local catalogue, lines = Outfits.catalogue(), {}
    local spots = collect(catalogue)
    for _, slot in ipairs(Outfits.slots) do lines[#lines + 1] = ("%s = %d"):format(slot, catalogue[slot]) end
    local target = assert(io.open(file, "w"))
    target:write("-- Written by check3d clipping record. Each line is a seed and the garment that shows through another.\n")
    target:write("return {\n    catalogue = {", table.concat(lines, ", "), "},\n    spots = {\n")
    for _, spot in ipairs(spots) do target:write(("        %q,\n"):format(spot.name)) end
    target:write("    },\n}\n")
    assert(target:close())
    print(("Recorded %d spots of %d outfits in %s"):format(#spots, outfits, file))
end

return Baseline
