-- Keep destination numbers stable as new groups appear on the map.
local Places = {list = {}, sections = {}, size = 5}

local function section(name, points)
    assert(#points == Places.size, name)
    Places.sections[#Places.sections + 1] = name
    for _, point in ipairs(points) do Places.list[#Places.list + 1] = point end
end

section("Inselleben", require("games.linden.places.stories"))
section("Westhafen", require("games.linden.places.fishery"))
section("Nordkap", require("games.linden.places.cape"))
section("Oststrand", require("games.linden.places.summer"))
section("Marschland", require("games.linden.places.marsh"))
section("Stadtviertel", require("games.linden.places.asphalt"))
section("Westwald", require("games.linden.places.woodland"))
section("Südhafen", require("games.linden.places.docks"))
section("Tauchreviere", require("games.linden.places.dives"))

function Places.page(index)
    return math.floor((index - 1) / Places.size) + 1
end

function Places.first(page)
    return (page - 1) % #Places.sections * Places.size + 1
end

return Places
