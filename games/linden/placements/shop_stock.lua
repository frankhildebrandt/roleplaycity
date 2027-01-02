-- Two facings per board. Prices and assortment can change without rebuilding a shelf.
local stock = {}
local basic, red = "shop_preisschild", "shop_preisschild_249"
local green, blue = "shop_preisschild_349", "shop_preisschild_499"
local prices = {
    muesli = green, kakao = green, tee = red, kaffee = blue, nudeln = basic, salz = basic,
    konfituere = red, milch = basic, wasser = basic, apfelsaft = red, joghurt = basic, beerenjoghurt = basic,
}

local dry = {
    {{"nudeln", "salz"}, {"kaffee", "kakao"}, {"muesli", "muesli"}, {"tee", "konfituere"}},
    {{"kakao", "kaffee"}, {"konfituere", "tee"}, {"salz", "nudeln"}, {"muesli", "kakao"}},
    {{"muesli", "tee"}, {"nudeln", "nudeln"}, {"kaffee", "salz"}, {"konfituere", "tee"}},
}
local cold = {
    {{"wasser", "apfelsaft"}, {"milch", "milch"}, {"joghurt", "beerenjoghurt"}, {"apfelsaft", "wasser"}},
    {{"milch", "wasser"}, {"joghurt", "beerenjoghurt"}, {"wasser", "apfelsaft"}, {"milch", "milch"}},
}

local shelf = {assortment = dry, floors = {0.20, 0.54, 0.88, 1.22}, width = 0.55, lip = 0.254}
local cooler = {assortment = cold, floors = {0.36, 0.74, 1.12, 1.50}, width = 0.692, lip = 0.404}

local units = {shop_regalfeld = shelf, shop_kuehlregal = cooler, shop_kuehlregal_en = cooler}

-- Klint prints the same tags in English.
local function facing(bay, unit, product, side, top, refill)
    local price = assert(prices[product], "Unknown product " .. product) .. (bay.z > 10000 and "_en" or "")
    local id = "shop_" .. product
    local shape = bay.world.library[id] or bay.world:define(id, {range = 42})
    local count = math.floor(unit.width / (shape.bounds.w + 0.008))
    local step = unit.width / count
    local x = side * unit.width / 2
    local start = x - step * (count - 1) / 2
    bay:row(id, {x = start, z = unit.lip - 0.107, lift = top, count = count, dx = step})
    if refill then
        bay:row(id, {x = start, z = unit.lip - 0.262, lift = top, count = count, dx = step})
    end
    bay:place(price, {x = x, z = unit.lip, lift = top - 0.057})
end

-- Anchor local stock rows to the actual transform of the placed bay.
function stock.fill(objects, item, selection)
    local unit = assert(units[item.shape.id], "Expected a shop bay")
    assert(item.scale == 1, "Use a full-sized bay for stocking")
    local bay = objects:group({x = item.x, z = item.z, yaw = math.deg(item.yaw)})
    local lift = item.y - objects.height(item.x, item.z)
    for level, pair in ipairs(selection or unit.assortment[1]) do
        local top = unit.floors[level] + lift
        facing(bay, unit, pair[1], -1, top, level == 4 or unit == cooler and level == 2)
        facing(bay, unit, pair[2], 1, top, level == 3 or unit == cooler and level == 4)
    end
end

function stock.aisles(site)
    for number, side in ipairs({-1, 1}) do
        for _, endSide in ipairs({-1, 1}) do
            local x, z = side * 1.99, -5.5 + endSide * 1.828
            local yaw = endSide == 1 and 0 or 180
            local poster = side == endSide and "shop_plakat_kaffee" or "shop_plakat_apfel"
            site:place("shop_regalblende", {x = x, z = z, lift = 0.01, yaw = yaw})
            site:place(poster, {x = x, z = z + endSide * 0.026, lift = 0.319, yaw = yaw})
        end
        for _, face in ipairs({-1, 1}) do
            for i = 0, 2 do
                local item = site:place("shop_regalfeld", {
                    x = side * 1.99 + face * 0.24, z = -4.3 - i * 1.2, yaw = face * 90, lift = 0.01,
                })
                stock.fill(site.world, item, dry[(i + number - 1 + face) % #dry + 1])
            end
        end
        for i = 0, 1 do
            local item = site:place("shop_kuehlregal", {x = side * (2.31 + i * 1.56), z = -9.45, lift = 0.01})
            stock.fill(site.world, item, cold[(i + number - 1) % #cold + 1])
        end
    end
end

function stock.produce(site,center,z)
    site:place("shop_obststand", {x = center, z = z, lift = 0.01})
    site:row("shop_obstkiste", {x = center - 0.36, z = z, lift = 0.204, count = 2, dx = 0.72})
    for i, fruit in ipairs({"shop_apfel", "shop_birne", "shop_orange"}) do
        local x = center + (i-2)*0.718
        site:place("shop_obstkiste", {x = x, z = z, lift = 0.81})
        site:place("shop_kilopreis_en", {x = x, z = z + 0.23, lift = 0.9})
        for row = -1, 1 do
            site:row(fruit, {x = x-0.238, z = z+row*0.119, lift = 0.836,
                             count = 5, dx = 0.119, yaw = 71*row})
        end
    end
end

return stock
