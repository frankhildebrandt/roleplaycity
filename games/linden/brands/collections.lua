-- A picker can put a late addition next to its siblings without renumbering a saved outfit.
local function index(lines)
    local models, groups = {}, {}
    for _, line in ipairs(lines) do
        local group = {name = line.category, brand = line.name, ids = {}}
        for i, label in ipairs(line.models) do
            local cut = line.ids and line.ids[i] or line.first + i - 1
            assert(not models[cut], line.name)
            models[cut] = {label = label, pack = line.pack}
            group.ids[i] = cut
        end
        groups[#groups + 1] = group
    end
    return {models = models, groups = groups}
end

local headwear = require("games.linden.brands.headwear")
return {
    masks = index(headwear.masks),
    hats = index(headwear.hats),
    shoes = index(require("games.linden.brands.footwear")),
    coats = index(require("games.linden.brands.jackets")),
}
