local Commission = require("games.linden.closet.commission")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Piece = require("games.linden.closet.piece")
local Zones = require("games.linden.closet.zones")
-- The server trusts both tables, so they have to match the meshes the clients draw.
local cuts = require("scripts.characters.zones.cuts")()
local tables = {
    ["games/linden/closet/zone_table.lua"] = require("scripts.characters.zones.bake")(cuts),
    ["games/linden/closet/place_table.lua"] = require("scripts.characters.zones.places")(cuts),
}
local write = arg and arg[3] == "write"
for path, source in pairs(tables) do
    local file = assert(io.open(path, write and "wb" or "rb"))
    if write then
        assert(file:write(source))
    else
        local text = file:read("*a"):gsub("\r\n", "\n")
        assert(text == source, path .. " is out of date. Run: build/roleplaycity test zones write")
    end
    file:close()
end
if write then return end

local function commission(slot, cut, finish)
    local kind = Kinds.byField[slot]
    return Commission.price(Piece.encode(kind, {[slot] = cut, [Finish.field[slot]] = finish and Finish.encode(finish)}))
end

-- Only zones the cut really has can be ordered, and each one costs the same surcharge.
assert(Zones.has("coat", 49, "trim") and Zones.has("coat", 49, "metal") and not Zones.has("vest", 2, "main"))
local plain = commission("coat", 49)
local steel = {metal = {color = 0, cloth = 21}}
assert(commission("coat", 49, steel) == plain + 1500)
assert(commission("coat", 49, {trim = {color = 9, cloth = 18}, metal = steel.metal}) == plain + 3000)
local bare
for cut = 2, #require("games.linden.closet.zone_table").bra do
    if Zones.has("bra", cut, "main") and not Zones.has("bra", cut, "metal") then bare = cut break end
end
assert(commission("bra", bare) and not commission("bra", bare, steel))

-- An original can be left off or exchanged. A bare place takes an emblem, but there is nothing to leave off.
local Motifs = require("games.linden.closet.motifs")
local function sewn(slot, cut, place, motif)
    local worn = motif ~= "none"
    return commission(slot, cut, {[place] = {motif = Motifs.index[motif], color = worn and 9 or 0, cloth = worn and 18 or 1}})
end
for _, place in ipairs({"chestL", "chestR", "back"}) do
    assert(sewn("coat", 49, place, "none") == plain + 1500 and sewn("coat", 49, place, "fox") == plain + 1500, place)
end
for _, place in ipairs({"chestL", "chestR"}) do assert(sewn("coat", 163, place, "none") and sewn("coat", 163, place, "star")) end
assert(sewn("coat", 163, "back", "raven") and not sewn("coat", 163, "back", "none"))
assert(sewn("coat", 163, "front", "studs") and not sewn("coat", 163, "front", "none"))
assert(sewn("dress", 104, "back", "none") and not sewn("dress", 20, "back", "fox"))
assert(not sewn("bottom", 40, "back", "fox") and not sewn("top", 20, "front", "studs"))
print("PASS zones | tables match both bodies, orders are limited to the zones of each cut")
