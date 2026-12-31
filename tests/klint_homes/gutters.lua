local Gutters = require("games.linden.klint.homes.facade.gutters")
local Stock = require("games.linden.klint.homes.stock")

-- Every pitched roof drains on both sides, clear of windows, doors and the corners of its house.
local houses = 0
for _,b in ipairs(Stock.all()) do
    if b.layout=="cottage" then
        for side=-1,1,2 do
            local x = assert(Gutters.position(b,side),b.id.." has no wall for a downpipe")
            assert(math.abs(x)+Gutters.pipe<b.w/2,b.id)
            for level=0,b.top do
                for _,o in ipairs(b.plans[level].openings) do
                    local same = o.face==(side>0 and "front" or "rear")
                    assert(not same or math.abs(o.at-x)>o.width/2+Gutters.pipe,b.id.." hides a window")
                end
            end
        end
        houses = houses+1
    end
end
assert(houses>0)
print(("Klint housing · gutters and clear downpipes on %d pitched roofs"):format(houses))
