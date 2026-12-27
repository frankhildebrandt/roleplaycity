-- Verify the shelf layout in each bay's local coordinates, using the imported product bounds.
local Objects = require("engine.world.objects")
local stock = require("games.linden.placements.shop_stock")
local solids = {
    shop_anbau = 14, shop_buerotuer = 1, shop_wctuer = 1,
    shop_laden = 9, shop_markise = 1, shop_aufsteller = 1, shop_blumenkasten = 1, shop_regalfeld = 1,
    shop_regalblende = 1,
    shop_kuehlregal = 1, shop_kassenmodul = 1, shop_hocker = 1, shop_korbstation = 1, shop_obststand = 1,
}
local boards = {
    shop_regalfeld = {tops = {0.20, 0.54, 0.88, 1.22}, width = 1.1, front = 0.24, back = -0.19},
    shop_kuehlregal = {tops = {0.36, 0.74, 1.12, 1.5}, width = 1.384, front = 0.3915, back = -0.2655},
}
local prices = {
    shop_salz = 149, shop_nudeln = 149, shop_joghurt = 149, shop_beerenjoghurt = 149,
    shop_milch = 149, shop_wasser = 149, shop_apfelsaft = 249, shop_konfituere = 249, shop_tee = 249,
    shop_muesli = 349, shop_kakao = 349, shop_kaffee = 499,
}

local function assets(objects)
    local models = 0
    for id, shape in pairs(objects.library) do
        if id:match("^shop_") then
            local data = require("assets.objects." .. id .. ".manifest")
            assert(data.textures == 1 and #data.levels == 3, id)
            local last = math.huge
            for _, level in ipairs(data.levels) do
                assert(level.batches == 1 and level.triangles > 0 and level.triangles < last, id)
                last = level.triangles
            end
            assert(#shape.colliders == (solids[id] or 0), id)
            models = models + 1
        end
    end
    assert(models == 59)
end

local function verify(bay, top, goods, seen)
    local board = boards[bay.shape.id]
    local tags, amounts, items = {}, {}, {}
    for _, item in ipairs(goods) do
        local dx, dz = item.x - bay.x, item.z - bay.z
        local x, z = dx * bay.c - dz * bay.s, dx * bay.s + dz * bay.c
        local side = x < 0 and 1 or 2
        local id = item.shape.id
        local price = prices[id]
        local level = item.y - bay.y + (price and 0 or 0.057)
        if math.abs(x) < board.width / 2 and z > board.back and z < board.front + 0.02
                and math.abs(top - level) < 0.0001 then
            assert(not seen[item] and math.abs(item.yaw - bay.yaw) < 0.0001, id)
            seen[item] = true
            if price then
                local b = item.shape.bounds
                x, z = x + b.x, z + b.z
                assert(math.abs(b.y - b.h / 2) < 0.0001 and b.h < 0.29, id)
                assert(math.abs(x) + b.w / 2 < board.width / 2, id)
                assert(z - b.d / 2 > board.back and z + b.d / 2 < board.front, id)
                assert(not amounts[side] or amounts[side] == price, id)
                amounts[side] = price
                for _, other in ipairs(items) do
                    assert(math.abs(x - other.x) > (b.w + other.w) / 2
                        or math.abs(z - other.z) > (b.d + other.d) / 2, "Overlapping " .. id)
                end
                items[#items + 1] = {x = x, z = z, w = b.w, d = b.d}
            else
                assert(not tags[side] and z > board.front, id)
                tags[side] = tonumber(id:match("_(%d+)$")) or 149
            end
        end
    end
    for side = 1, 2 do assert(tags[side] and tags[side] == amounts[side], "Wrong or missing shelf price") end
end

local function shelves(objects)
    local bays, goods, seen = {}, {}, {}
    for _, item in ipairs(objects.all) do
        local id = item.shape.id
        if boards[id] then bays[#bays + 1] = item end
        if prices[id] or id:match("^shop_preisschild") then goods[#goods + 1] = item end
    end
    for _, bay in ipairs(bays) do
        for _, top in ipairs(boards[bay.shape.id].tops) do verify(bay, top, goods, seen) end
    end
    return bays, goods, seen
end

local function produce(objects)
    local crates, fruit = {}, {shop_apfel = 0, shop_birne = 0, shop_orange = 0}
    for _, item in ipairs(objects.all) do
        if item.shape.id == "shop_obstkiste" then crates[#crates + 1] = item end
    end
    local contents = {}
    for _, item in ipairs(objects.all) do
        local id = item.shape.id
        if fruit[id] then
            for _, box in ipairs(crates) do
                local lift = item.y - box.y
                if math.abs(item.x - box.x) < 0.25 and math.abs(item.z - box.z) < 0.13
                        and lift > 0.025 and lift < 0.11 then
                    assert(not contents[box] or contents[box] == id)
                    contents[box] = id
                    fruit[id] = fruit[id] + 1
                end
            end
        end
    end
    assert(#crates == 5)
    for id, count in pairs(fruit) do assert(count == 23, id) end
end

return function(objects)
    assets(objects)
    produce(objects)
    local bays, goods, seen = shelves(objects)
    assert(#bays == 16)
    local belt = {shop_milch = true, shop_muesli = true, shop_tee = true}
    local packages, tags = 0, 0
    for _, item in ipairs(goods) do
        if seen[item] then
            if prices[item.shape.id] then packages = packages + 1 else tags = tags + 1 end
        else
            local id = item.shape.id
            assert(belt[id] and math.abs(item.y - bays[1].y - 0.93) < 0.0001, id)
            belt[id] = nil
        end
    end
    assert(not next(belt) and tags == 128 and packages == 704)
    local standalone = Objects.new(48, function() return 7 end)
    for i, id in ipairs({"shop_regalfeld", "shop_kuehlregal"}) do
        local item = standalone:place(id, {x = i * 3.5, z = 2, yaw = -64, lift = 0.275})
        stock.fill(standalone, item)
    end
    local _, results, checked = shelves(standalone)
    for _, item in ipairs(results) do assert(checked[item], item.shape.id) end
    print(("PASS shop_stock • %d packages on 64 boards with %d prices, 3 on belt"):format(packages, tags))
end
