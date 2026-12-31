local Atlas = require("games.linden.island.atlas")
local radius = require("games.linden").radius

-- With all doors closed, every standing position must belong to exactly one of five rooms.
local function floorPlan(world, origin)
    local free, stride = {}, 200
    for i = -89, 89 do
        for j = 5, 164 do
            if not world:blocked(origin.x+i/10, origin.z-j/10, radius) then
                free[i+j*stride] = true
            end
        end
    end
    local function fill(x, depth)
        local seed = x*10+depth*10*stride
        assert(free[seed], "Blocked room or leaking divider")
        local queue, head = {}, 1
        local function visit(index)
            if not free[index] then return end
            queue[#queue+1], free[index] = index, nil
        end
        visit(seed)
        while head <= #queue do
            local index = queue[head]
            visit(index-1)
            visit(index+1)
            visit(index-stride)
            visit(index+stride)
            head = head+1
        end
    end
    fill(0, 1)
    fill(-7, 12)
    fill(-3, 12)
    fill(1, 12)
    fill(7, 13)
    local last = next(free)
    if last then
        local x = (last+89)%stride-89
        error(("Isolated floor at %.1f / %.1f"):format(x/10, (last-x)/stride/10))
    end
end

-- The clothes shops and the tailor on Klint borrow some of the furniture.
local function borrowed(item)
    for _, file in ipairs({"stores", "community.stores"}) do
        for _, site in ipairs(require("games.linden.klint." .. file)) do
            local x, z = item.x-site.origin.x, item.z-site.origin.z
            if (site.service or site.id == "klintvane") and math.abs(x) < 9 and z < 0 and z > -12.5 then return true end
        end
    end
end

-- Ruby Rooms keeps a clothes rail in the dressing room behind the stage.
local function dressing(item)
    local club = require("games.linden.klint.clubs.sites")["7 East Cut Avenue"].origin
    local x, z = item.x-club.x, item.z-club.z
    return math.abs(x) < 7 and z < -19 and z > -24
end

local function models(objects, origin)
    local shapes, count = {}, 0
    local triangles = {0, 0, 0}
    for _, item in ipairs(objects.all) do
        if item.shape.id:match("^zweitfaden_") then
            assert(item.fixed and not item.index)
            local localShop = math.abs(item.x-origin.x) < 10 and math.abs(item.z-origin.z) < 17
            local bridal = math.abs(item.x-475)<8 and item.z<11773 and item.z>11755
            assert(localShop or borrowed(item) or dressing(item) or bridal, item.shape.id)
            local levels = item.shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0)
            for i, level in ipairs(levels) do
                assert(level.batches <= 3, item.shape.id)
                if localShop then triangles[i] = triangles[i]+level.triangles end
            end
            if localShop and not shapes[item.shape] then
                count, shapes[item.shape] = count+1, true
            end
        end
    end
    assert(count == 19)
    print(("Zweitfaden · %d models, placed triangles %d / %d / %d"):format(count, unpack(triangles)))
end

return function(world, origin)
    floorPlan(world, origin)
    models(world.objects, origin)
end
