local Article = require("games.linden.closet.article")
local Corvane = require("games.linden.character.corvane")
local Harness = require("games.linden.character.harness")
local Houses = require("games.linden.closet.catalog.houses")
local Island = require("games.linden.closet.catalog.island")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Makers = require("games.linden.closet.makers")
local Palette = require("games.linden.palette")
local Prices = require("games.linden.closet.catalog.prices")
local Season = require("games.linden.closet.catalog.season")

-- Finished pieces on sale. Shops share one numbering by id, so a purchase names nothing else.
local Catalog = {articles = {}, shops = {}}

local function number(shop, article)
    local base = ("%s-%s%d"):format(shop, article.kind.key:lower(), article.cut)
    local id, count = base, 1
    while Catalog.articles[id] do
        count = count + 1
        id = base .. "-" .. count
    end
    return id
end

local function stock(shop, maker, name, fields, price, season)
    assert(Season.valid(season), name)
    for _, article in ipairs(Article.list(maker, name, fields, price)) do
        article.id, article.shop, article.season = number(shop, article), shop, season
        Catalog.articles[article.id] = article
        table.insert(Catalog.shops[shop], article)
    end
end

local function shades(colors)
    local ids = {}
    for _, rgb in ipairs(colors) do
        for id, shade in ipairs(Palette.palette) do
            if shade == rgb then ids[#ids + 1] = id break end
        end
    end
    return ids
end

-- Walk through the house colours, so a rail shows more than one of them.
local function collection(shop, maker, line, price, field, color, accent)
    local ids = shades(line.colors)
    for i, label in ipairs(line.models) do
        local shade = ids[(i - 1) % math.max(1, #ids) + 1] or 3
        local fields = {[field] = line.ids and line.ids[i] or line.first + i - 1}
        if color then fields[color] = shade end
        if accent then fields[accent] = ids[i % math.max(1, #ids) + 1] or 17 end
        stock(shop, maker, label, fields, price)
    end
end

local designs = {}
for _, file in ipairs({"tops", "corsets", "outer", "bottoms", "dresses", "shoes", "extras", "underwear", "swim"}) do
    for _, row in ipairs(require("games.linden.character.klint." .. file)) do
        designs[row[2]] = designs[row[2]] or {}
        table.insert(designs[row[2]], row)
    end
end

local libraries = {
    {require("games.linden.brands.jackets"), "coat", "coatColor"},
    {require("games.linden.brands.footwear"), "shoeCut", "shoeColor", "shoeAccent"},
    {require("games.linden.brands.headwear").hats, "headwear", "hatColor"},
    {require("games.linden.brands.headwear").masks, "mask"},
}
local function price(label)
    return function(kind) return Prices.shop(kind, label.level) end
end

-- A label brings its own maker, price tier and occasions to the shop.
local function occasions(site, label)
    for _, occasion in ipairs(label.occasions) do
        for _, row in ipairs(assert(designs[occasion], occasion)) do
            stock(site, label.maker, row[1], row[3], price(label))
        end
    end
end

local function brand(house, maker)
    local found = false
    for _, library in ipairs(libraries) do
        for _, line in ipairs(library[1]) do
            if line.name == Makers[maker] then
                collection(house.site, maker, line, price(house), unpack(library, 2))
                found = true
            end
        end
    end
    assert(found, maker)
end

for _, house in ipairs(Houses) do
    Catalog.shops[house.site], Houses[house.site] = {}, house
    occasions(house.site, house)
    for _, label in ipairs(house.brands or {}) do occasions(house.site, label) end
    Island.each(house.site, function(name, fields) stock(house.site, house.maker, name, fields, price(house)) end)
    for _, maker in ipairs(house.lines) do brand(house, maker) end
end
-- Keep the maker's own colours, patterns and exact prices in cut order.
for _, kind in ipairs(Kinds) do
    local slot = kind.key
    local cuts = Corvane.cuts[slot]
    if cuts then
        for cut = 1, Look.limits[slot] do
            local item = cuts[cut]
            if item then
                local fields = {[slot] = cut, [kind[2]] = item.color, [kind[3]] = item.print}
                stock("corvane", "corvane", item.name, fields, item.price)
            end
        end
    end
end
for cut = 2, #Harness.names do
    local item = Harness.cuts[cut]
    stock("thornbuckle", "thornbuckle", item[1], Harness.design(cut), item.price)
end
for _, item in ipairs(require("games.linden.closet.catalog.cabinet")) do
    stock(item.shop, item.maker, item.name, item.fields, price(Houses[item.shop]))
end
for _, row in ipairs(require("games.linden.closet.catalog.seasonal")) do
    local house = Houses[row[1]]
    stock(house.site, house.maker, row[2], row[3], price(house), row[4])
end

-- What a shop hands out today. The rest of its stock waits for its season.
function Catalog.offers(shop, now)
    local offers = {}
    for _, article in ipairs(Catalog.shops[shop] or {}) do
        if Season.open(article.season, now) then offers[#offers + 1] = article end
    end
    return offers
end

function Catalog.sold(shop, id, now)
    local article = Catalog.articles[id]
    if article and article.shop == shop and Season.open(article.season, now) then return article end
end

return Catalog
