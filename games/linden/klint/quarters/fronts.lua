-- The decorated houses by address. Each entry draws what its shopkeepers added to the front.
local fronts = {}
for _,name in ipairs({"china","italy","ireland","mexico","east","moscow"}) do
    for address,draw in pairs(require("games.linden.klint.quarters."..name)) do
        assert(not fronts[address],address)
        fronts[address] = draw
    end
end

return fronts
