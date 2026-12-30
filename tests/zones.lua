local Commission = require("games.linden.closet.commission")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Piece = require("games.linden.closet.piece")
local Zones = require("games.linden.closet.zones")
local path = "games/linden/closet/zone_table.lua"

-- The server trusts the table, so it has to match the meshes the clients draw.
local source = require("scripts.characters.zones.bake")(require("scripts.characters.zones.cuts")())
if arg and arg[3] == "write" then
    local file = assert(io.open(path, "wb"))
    assert(file:write(source) and file:close())
    print("Wrote " .. path)
    return
end
local file = assert(io.open(path, "rb"))
assert(file:read("*a") == source, "Run: build/roleplaycity test zones write")
file:close()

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
print("PASS zones | table matches both bodies, orders are limited to the zones of each cut")
