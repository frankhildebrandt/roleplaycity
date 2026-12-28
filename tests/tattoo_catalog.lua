local symbols = require("games.linden.symbols")
local Layer = require("games.linden.tattoos.layer")
local Catalog = require("games.linden.tattoos.catalog")

assert(#Catalog.groups == 28 and #Catalog.names == 264 and #Catalog.bands == 16)
local index, wraps = 0, 0
for page, group in ipairs(Catalog.groups) do
    assert(#group.ids == (page <= 8 and 8 or 10))
    for _, id in ipairs(group.ids) do
        index = index + 1
        assert(id == index and Catalog.pages[id] == page and #Catalog.names[id] > 0)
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
assert(index == 264 and wraps == 16)
local data = {motif=33, face=41051, u=274, v=3203, body=1, size=105, dye=9, angle=0}
assert(Layer.encode(data) == "W91f001A1R4Io3")
for field, bad in pairs({strength=0, dye=11, size=351, angle=360, wrap=true, motif=265}) do
    local prev = data[field]
    data[field] = bad
    assert(not Layer.valid(Layer.encode(data)))
    data[field] = prev
end
data.motif, data.size, data.wrap = 244, 1001, true
assert(not Layer.valid(Layer.encode(data)))
print("PASS tattoo catalog | 264 designs, 16 bands, 10 inks and 20 strengths for both rigs")
