-- In a spacious house the camera needs room behind the figure, and small flats sleep beside the living room.
-- The roof has only a small lobby at the head of the stairs.
local Stock = require("games.linden.klint.homes.stock")
local least = {living=4.2,bed=4.2,corridor=2.2,bath=2.4,kitchen=1.9}
local alcove = 2.5
local houses,open = 0,0

local function check(b,s)
    local niche = s.kind=="bed" and s.unit.form=="Studio"
    local wanted = niche and alcove or least[s.kind]
    local width = math.min(s.x2-s.x1,s.z2-s.z1)
    assert(not wanted or width>=wanted,("%s: %s is only %.2f m wide"):format(b.id,s.kind,width))
    if s.kind=="bed" and s.open then open = open+1 end
end

for _,b in ipairs(Stock.all()) do
    if b.site.spacious then
        houses = houses+1
        for level=0,b.top do
            for _,s in ipairs(b.storeys[level].open and {} or b.plans[level].spaces) do check(b,s) end
        end
    end
end
assert(houses>0 and open>0)
print(("Klint homes · %d spacious houses, %d open sleeping areas"):format(houses,open))
