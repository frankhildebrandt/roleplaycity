local symbols = require("games.linden.symbols")
local Layer = require("games.linden.tattoos.layer")
local Catalog = require("games.linden.tattoos.catalog")

local sheets = {
    atelier = {offset=64, count=100, perPage=10},
    abgrund = {offset=164, count=100, perPage=10},
    schicht = {offset=264, count=32, perPage=8},
    betrieb = {offset=296, count=12, perPage=4},
    revier = {offset=308, count=12, perPage=4},
}
assert(#Catalog.groups == 38 and #Catalog.names == 320 and #Catalog.bands == 16)
local index, wraps = 0, 0
for page, group in ipairs(Catalog.groups) do
    local sheet = group.sheet
    local expected = sheet and sheets[sheet.name]
    assert(#group.ids == (expected and expected.perPage or 8))
    for _, id in ipairs(group.ids) do
        index = index + 1
        assert(id == index and Catalog.pages[id] == page and #Catalog.names[id] > 0)
        if id > 64 then
            assert(expected and sheet.count == expected.count and sheet.offset == expected.offset)
            assert(id > expected.offset and id <= expected.offset+expected.count)
        end
        if Layer.canWrap(id) then
            wraps = wraps + 1
            assert(Catalog.bands[wraps] == id)
        end
        local size = Catalog.sizes[id] or Layer.maximum(id)
        assert(size <= Layer.maximum(id) and (id <= 164 or Catalog.sizes[id]))
        for rig = 1, 2 do
            local d = {motif=id, face=40202, u=4094, v=1, size=size, body=rig, angle=359, wrap=Layer.canWrap(id)}
            for dye = 1, 10 do
                d.dye = dye
                for strength = 5, 100, 5 do
                    d.strength = strength
                    local code = Layer.encode(d)
                    assert(#code == 14 and Layer.valid(code,rig) and not Layer.valid(code,3-rig))
                    local pigment = symbols.index[code:byte(2)]
                    assert(symbols.index[code:byte(1)] + math.floor(pigment/12)*64+1 == id and pigment%12 == dye)
                    assert(symbols.index[code:byte(7)] == rig+3*(100-strength)/5)
                    assert((symbols.index[code:byte(5)] >= 8) == d.wrap)
                end
            end
        end
    end
end
assert(index == Layer.count and wraps == 16)
assert(Catalog.names[264] == "Keine Reue" and Catalog.names[265] == "Last am Haken")
assert(Catalog.names[296] == "Kaiserpfau")
assert(Catalog.names[297] == "Klammerherz" and Catalog.names[308] == "Fingerhutstrauß")
assert(Catalog.names[309] == "Los 07" and Catalog.names[320] == "Blindfracht")
local data = {motif=33, face=41051, u=274, v=3203, body=1, size=105, dye=9, angle=0}
assert(Layer.encode(data) == "W91f001A1R4Io3")
for field, bad in pairs({strength=0, dye=11, size=351, angle=360, wrap=true}) do
    local prev = data[field]
    data[field] = bad
    assert(not Layer.valid(Layer.encode(data)))
    data[field] = prev
end
for _, id in ipairs({0, 321, 384}) do
    data.motif = id
    assert(not Layer.encode(data))
end
-- Only 60 of 64 values in the second digit fit complete banks of ten inks.
for bank = 60, 63 do
    for cell = 0, 63 do
        assert(not Layer.valid(symbols[cell] .. symbols[bank] .. "1f001A1R4Io3"))
    end
end
data.motif, data.size, data.wrap = 244, 1001, true
assert(not Layer.valid(Layer.encode(data)))
print("PASS tattoo catalog | 320 designs, 16 bands, 10 inks and 20 strengths for both rigs")
