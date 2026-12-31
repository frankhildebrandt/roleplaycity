-- Match loose props to the furniture and number plates in the actual placement, independent of order.
local function localPoint(frame, x, z)
    local dx, dz = x-frame.x, z-frame.z
    return dx*frame.c - dz*frame.s, dx*frame.s + dz*frame.c
end

local function roomNumber(plates, support)
    if support.shape.id == "motel_empfang" then return 0 end
    for number, plate in pairs(plates) do
        local x, z = localPoint(plate, support.x, support.z)
        if math.abs(plate.y-support.y-1.56) < .00001 and x > 0 and x < 3.2 and z < 0 and z > -7.2 then
            return number
        end
    end
    error("Unnumbered room")
end

-- Check the whole rotated footprint against the narrowest top, including the distant hexagon.
local function footprint(item, support)
    local b = item.shape.bounds
    local left, right, back, front = math.huge, -math.huge, math.huge, -math.huge
    for _, x in ipairs({b.x-b.w/2, b.x+b.w/2}) do
        for _, z in ipairs({b.z-b.d/2, b.z+b.d/2}) do
            local u, v = localPoint(support, item.x+item.c*x+item.s*z, item.z-item.s*x+item.c*z)
            left, right = math.min(left, u), math.max(right, u)
            back, front = math.min(back, v), math.max(front, v)
            if support.shape.id == "motel_beistelltisch" then
                local edge = math.max(math.abs(v), math.sqrt(.75)*math.abs(u) + .5*math.abs(v))
                assert(edge < .315*math.sqrt(.75), "Overhang on the side table")
            end
        end
    end
    if support.shape.id == "motel_beistelltisch" then
        assert(right < -.094 or front < -.094 or back > .094, "Jug or handle covered")
    elseif support.shape.id == "motel_nachttisch" then
        assert(left > -.256 and right < -.113 and back > -.2225 and front < .2225, "Lamp or edge hit")
    else
        assert(left > -1.706 and right < 1.706 and back > -.416 and front < .462, "Overhang at reception")
    end
    return {left = left, right = right}
end

local function supporting(items, prop)
    for _, support in ipairs(items) do
        local x, z = localPoint(support, prop.x, prop.z)
        local b = support.shape.bounds
        if math.abs(x) < b.w/2 and math.abs(z) < b.d/2 then
            local p = prop.shape.bounds
            if math.abs(prop.y+p.y-p.h/2 - (support.y+b.y+b.h/2)) < .00001 then return support end
        end
    end
    error("No surface contact for " .. prop.shape.id)
end

-- Each ring sits on a separate peg, even after rotating the courtyard around its entrance.
local function keyRack(board, keys)
    local taken = {}
    assert(board and #keys == 20)
    for _, key in ipairs(keys) do
        local x, z = localPoint(board, key.x, key.z)
        local column = math.floor(x/.432 + 2.5)
        local row = math.floor((board.y+.579-key.y)/.36 + .5)
        assert(column >= 0 and column < 5 and row >= 0 and row < 4)
        assert(math.abs(x-(column-2)*.432) < .00001 and math.abs(key.y-board.y-.579+row*.36) < .00001)
        assert(math.abs(z-.122) < .00001 and key.scale == .87 and key.yaw == board.yaw)
        assert(not taken[5*row+column], "Two keys on one peg")
        taken[5*row+column] = true
    end
end

return function(objects, origin)
    local desk, window, bedside = "motel_empfang", "motel_beistelltisch", "motel_nachttisch"
    local expected = {
        motel_gaestebuch = {[0] = desk},
        motel_glocke = {[0] = desk},
        motel_fachschluessel = {[0] = desk},
        motel_inselkarte = {[0] = desk, [5] = window, [17] = window},
        motel_brillenetui = {[8] = window, [11] = bedside},
        motel_vogelfuehrer = {[2] = window, [11] = window},
    }
    local props, tables, plates, counter = {}, {}, {}, {}
    local keys, board = {}
    for _, item in ipairs(objects.all) do
        if (item.x-origin.x)^2 + (item.z-origin.z)^2 < 35^2 then
            local id = item.shape.id
            local number = tonumber(id:match("^motel_nummer_(%d%d)$"))
            if number then plates[number] = item end
            if id == "motel_schluesselbrett" then board = item end
            if id == "motel_schluessel" then keys[#keys+1] = item end
            if id == desk or id == window or id == bedside then tables[#tables+1] = item end
            if expected[id] then props[#props+1] = item end
        end
    end
    keyRack(board, keys)
    for _, item in ipairs(props) do
        local id = item.shape.id
        assert(#item.shape.colliders == 0 and item.range == 32, id)
        for _, level in ipairs(item.shape.levels) do assert(level.batches == 1, id) end
        local support = supporting(tables, item)
        local number = roomNumber(plates, support)
        assert(expected[id][number] == support.shape.id, id .. " in room " .. number)
        expected[id][number] = nil
        local box = footprint(item, support)
        if number == 0 then counter[id] = box end
    end
    for id, rooms in pairs(expected) do assert(not next(rooms), "Missing " .. id) end
    local edge = -1.392 + .158
    for _, id in ipairs({"motel_gaestebuch", "motel_fachschluessel", "motel_glocke", "motel_inselkarte"}) do
        assert(counter[id].left > edge, "Counter overlap at " .. id)
        edge = counter[id].right
    end
end
