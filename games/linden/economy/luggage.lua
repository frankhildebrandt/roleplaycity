-- Everything that holds something. "columns" × "rows" fields and "load" in grams bound the content. A bag fits only into
-- a container of a higher "rank", so bags can neither contain themselves nor nest deeper than the ranks go.
--
-- The bags are articles as well: "grams", "w" and "h" are their own weight and the room they take in another container,
-- "place" is where they are worn instead of in a hand and "takes" limits the content to one sort of article. A new
-- bag goes to the end of this list and to the end of goods.lua, whose order is part of the saved profiles.
local Luggage = {
    {id = "pack", name = "Rucksack", price = 2500, grams = 900, w = 6, h = 6,
     columns = 12, rows = 8, load = 48000, rank = 4, place = "back"},
    {id = "suitcase", name = "Koffer", price = 6900, grams = 3200, w = 6, h = 6,
     columns = 12, rows = 6, load = 36000, rank = 4},
    {id = "briefcase", name = "Aktentasche", price = 8900, grams = 1100, w = 5, h = 4,
     columns = 8, rows = 4, load = 10000, rank = 3},
    {id = "sports", name = "Sporttasche", price = 3900, grams = 800, w = 6, h = 5,
     columns = 12, rows = 5, load = 30000, rank = 4},
    {id = "shopping", name = "Einkaufstüte", price = 30, grams = 40, w = 3, h = 4,
     columns = 6, rows = 4, load = 10000, rank = 2},
    {id = "holster", name = "Waffenholster", price = 4500, grams = 250, w = 2, h = 2,
     columns = 2, rows = 2, load = 2000, rank = 1, place = "hip", takes = "sidearm"},
    {id = "food", name = "Lebensmitteltüte", price = 15, grams = 30, w = 2, h = 3,
     columns = 4, rows = 3, load = 4000, rank = 1, takes = "meal"},
    -- A parcel for somebody else. Nothing goes in, nobody opens it and it is worth nothing without its order.
    {id = "parcel", name = "Paket", price = 0, grams = 4000, w = 6, h = 4,
     columns = 1, rows = 1, load = 0, rank = 3, takes = "nothing", sealed = true},
    -- The most units of one stackable article in a field.
    stack = 8,
    -- The fields of the worn container in their order.
    places = {"back", "hip", "left", "right"},
}

for _, bag in ipairs(Luggage) do Luggage[bag.id] = bag end
for index, place in ipairs(Luggage.places) do Luggage.places[place] = index end

-- Containers that belong to the figure or the building and can never be moved themselves.
Luggage.pocket = {name = "Hosentaschen", columns = 8, rows = 4, load = 8000, rank = 0}
Luggage.locker = {name = "Schließfach", columns = 16, rows = 8, load = 96000, rank = 5, price = 1500}
Luggage.cupboard = {id = "cupboard", name = "Schrank", columns = 16, rows = 8, load = 96000, rank = 5}
Luggage.worn = {name = "Am Körper", columns = #Luggage.places, rows = 1, load = math.huge, rank = 6}

return Luggage
