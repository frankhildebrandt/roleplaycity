local Groups = require("engine.client.object_groups")
local Visibility = require("engine.client.object_visibility")

-- Compare the native batcher with the editor's visible set and hysteresis along the same route.
local function sweep(detail, range, lod)
    local batches, eye = ObjectGroups.new(), {x = 0, z = 0}
    local settings = {detail = detail, range = range, lod = lod, levels = {}}
    local items, slots = {}, {}
    for i = 1, 23 do
        local item = {cx = math.sin(i) * i * 0.53, cz = i * 2.8, radius = i * 0.41, range = 6 * i}
        items[i] = item
        local limit, close, middle = Visibility.limits(settings, item)
        slots[i] = batches:add(i, 2, -1, item.cx, item.cz, item.radius, limit, close, middle, i, 0, i, 0, 1)
    end
    batches:select(slots)
    local function compare(direction, shadow, reflected)
        local camera = {eye = eye, reflected = reflected}
        local count = batches:collect(eye.x, eye.z, 0, direction, shadow or -1, reflected)
        local draw = 0
        for index, item in ipairs(items) do
            local level = Visibility.level(settings, item, camera, 0, direction, shadow)
            if level then
                draw = draw + 1
                assert(batches:shape(draw) == index)
            end
            assert(batches:previous(index) == (settings.levels[item] or -1))
        end
        assert(draw == count)
    end
    for step = 0, 120 do
        eye.z = 3.5 * math.abs(step - 60) - 25
        compare(-1, 64, false)
        compare(1, nil, true)
        compare(step < 60 and -1 or 1, nil, false)
    end
end

-- Keep independent transforms for the very same model used as a door, a prop and a fixed object.
local function movable()
    local shape = {levels = {{}, {}, {}}}
    local function item()
        return {shape = shape, cx = 0, cz = 0, radius = 1, range = 90, x = 0, y = 0, z = 0, yaw = 0, scale = 1}
    end
    local door, prop, chair, stool = item(), item(), item(), item()
    door.door = true
    local scene = {dynamic = {ids = {[prop] = 1}}, nearby = {door, prop, chair, stool},
                   levels = {}, range = 2, detail = 2}
    local groups = Groups.new()
    groups:refresh(scene)
    assert(#groups.mobile == 2 and groups.mobile[1] == door and groups.mobile[2] == prop)
    assert(groups.batches:collect(0, 15, 0, -1, -1, false) == 1)
    groups:remember(scene.levels)
    assert(scene.levels[chair] == 0 and scene.levels[stool] == 0)
    scene.nearby = {door, chair}
    groups:refresh(scene)
    assert(groups.batches:collect(0, 17, 0, -1, -1, false) == 1)
    assert(groups.batches:previous(1) == 0)
    scene.nearby = {prop}
    groups:refresh(scene)
    assert(groups.batches:collect(0, 17, 0, -1, -1, false) == 0)
    assert(#groups.batches:history() == 0)
    scene.nearby = {stool, prop, door, chair}
    groups:refresh(scene)
    assert(groups.batches:history() == "\1\1")
    assert(groups.active[1] == 2 and groups.active[2] == 1)
    assert(not pcall(groups.batches.select, groups.batches, {0}))
end

-- Movement in the same buckets can bring a new prop into range. Reloads own different buckets.
local function regions()
    local fixture = {cx = 96, cz = 60, range = 10, radius = 1}
    local calls = 0
    local index = {size = 192, at = function()
        calls = calls + 1
        return {fixture}
    end}
    local items, region = Visibility.collect(index, {x = 60, z = 60}, 2)
    assert(#items == 0 and calls == 1)
    items, region = Visibility.collect(index, {x = 69, z = 60}, 2, region)
    assert(#items == 1 and items[1] == fixture and calls == 1)
    items, region = Visibility.collect(index, {x = 60, z = 60}, 2, region)
    assert(#items == 0 and calls == 1)
    items, region = Visibility.collect(index, {x = 69, z = 60}, 3, region)
    assert(#items == 1 and items[1] == fixture and calls > 1)
    local replacement = {size = 192, at = function() return {} end}
    items = Visibility.collect(replacement, {x = 69, z = 60}, 3, region)
    assert(#items == 0)
end

-- Only the main view blends. A quick reversal returns to full detail in the time spent fading out.
local function transitions()
    local b = ObjectGroups.new()
    b:select({b:add(1, 2, -1, 0, 0, 1, 100, 16, 56, 0, 0, 0, 0, 1)})
    local function draw(z, time, duration)
        return b:collect(0, z, 0, -1, -1, false, time, duration or 0.32)
    end
    local function tally(...)
        local expected, seen = {...}, {b:tally()}
        for i, value in ipairs(expected) do assert(seen[i] == value) end
    end
    assert(draw(12, 1) == 1)
    tally(1, 1, 0, 0, 0)
    assert(draw(19, 1.05) == 2)
    tally(2, 0, 1, 0, 1)
    assert(b:collect(0, 19, 0, -1, 40, false, 1.10, 0.32) == 1)
    assert(b:collect(0, 19, 0, -1, -1, true, 1.10, 0.32) == 1)
    assert(draw(15, 1.15) == 2)
    tally(2, 0, 1, 0, 1)
    assert(draw(15, 1.26) == 1)
    tally(1, 1, 0, 0, 0)
    assert(draw(60, 2) == 2 and draw(60, 2.33) == 1)
    assert(draw(12, 3, 0) == 1 and draw(12, 3.1) == 1)
    assert(draw(110, 4) == 0 and draw(15, 4.1) == 1)
end

transitions()
regions()
for quality = 1, 3 do
    for range = 1, 3 do
        for _, lod in ipairs({0.75, 1, 1.5, 2}) do sweep(quality, range, lod) end
    end
end
movable()
