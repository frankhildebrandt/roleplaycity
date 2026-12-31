local symbols = require("games.linden.symbols")
local Layer = require("games.linden.tattoos.layer")
local Catalog = require("games.linden.tattoos.catalog")

local sheets = {
    atelier = {offset=64, count=100, perPage=10},
    abgrund = {offset=164, count=100, perPage=10},
    schicht = {offset=264, count=32, perPage=8},
    betrieb = {offset=296, count=12, perPage=4},
    revier = {offset=308, count=12, perPage=4},
    kupferstille = {offset=320, count=60, perPage=10},
}
assert(#Catalog.groups == 44 and #Catalog.names == 380 and #Catalog.bands == 24)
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
                    local high = symbols.index[code:byte(5)]
                    local block = math.floor(high/16)*320
                    assert(symbols.index[code:byte(1)] + math.floor(pigment/12)*64+1+block == id and pigment%12 == dye)
                    assert(symbols.index[code:byte(7)] == rig+3*(100-strength)/5)
                    assert((high%16 >= 8) == d.wrap and block == (id > 320 and 320 or 0))
                end
            end
        end
    end
end
assert(index == Layer.count and wraps == 24)
assert(Catalog.names[264] == "Keine Reue" and Catalog.names[265] == "Last am Haken")
assert(Catalog.names[296] == "Kaiserpfau")
assert(Catalog.names[297] == "Klammerherz" and Catalog.names[308] == "Fingerhutstrauß")
assert(Catalog.names[321] == "Gezeitenkönigin" and Catalog.names[380] == "Mastbein")
assert(Catalog.names[309] == "Los 07" and Catalog.names[320] == "Blindfracht")
local data = {motif=33, face=41051, u=274, v=3203, body=1, size=105, dye=9, angle=0}
assert(Layer.encode(data) == "W91f001A1R4Io3")
for field, bad in pairs({strength=0, dye=11, size=351, angle=360, wrap=true}) do
    local prev = data[field]
    data[field] = bad
    assert(not Layer.valid(Layer.encode(data)))
    data[field] = prev
end
for _, id in ipairs({0, 381, 641}) do
    data.motif = id
    assert(not Layer.encode(data))
end
-- Only 60 of 64 values in the second digit fit complete banks of ten inks.
for bank = 60, 63 do
    for cell = 0, 63 do
        assert(not Layer.valid(symbols[cell] .. symbols[bank] .. "1f001A1R4Io3"))
    end
end
-- The first ID of the next block repeats the first two symbols of design 1 and differs in the angle pair.
data.motif, data.size, data.angle = 1, 105, 7
local first = Layer.encode(data)
data.motif = 321
local next = Layer.encode(data)
assert(first:sub(1,4) == next:sub(1,4) and first:sub(5,6) == "07" and next:sub(5,6) == "G7" and first:sub(7) == next:sub(7))
for id = 381, 640 do
    local bank = symbols[math.floor((id-321)/64)*12+9]
    assert(not Layer.valid(symbols[(id-321)%64] .. bank .. "1fG01A1R4Io3"))
end
for _, block in ipairs({"W", "m"}) do assert(not Layer.valid("091f" .. block .. "01A1R4Io3")) end
data.motif, data.size, data.wrap = 348, 1000, true
assert(Layer.valid(Layer.encode(data)))
data.motif = 349
assert(not Layer.valid(Layer.encode(data)))
data.motif, data.size, data.wrap = 244, 1001, true
assert(not Layer.valid(Layer.encode(data)))
print("PASS tattoo catalog | 380 designs, 24 bands, 10 inks and 20 strengths for both rigs")
