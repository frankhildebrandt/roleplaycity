local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Studio = require("tests.studio")
local garments = {{"swim", 11}, {"skirt", 13}, {"skirt", 17}, {"skirt", 18}, {"skirt", 19}, {"skirt", 21},
                  {"skirt", 49}, {"skirt", 50}, {"dress", 57}, {"dress", 119}, {"dress", 120}}
for cut = 2, 55 do garments[#garments + 1] = {"dress", cut} end
local aprons = {{"dress", 56}}
for _, build in ipairs({1, 9}) do
    for _, fitness in ipairs({1, 7}) do
        aprons[#aprons + 1] = {"dress", 56, build, fitness}
    end
end
for _, garment in ipairs(aprons) do garments[#garments + 1] = garment end
local rows = 5

-- The legs show between the hanging fringes by design.
local fringes = 45

-- Materials of the skin and shoes: leather, soles and metal.
local below = {[1] = true, [9] = true, [14] = true, [18] = true}

local poses = {
    stand = {},
    sprint = {speed = 7.6, lead = 92, look = {shoeCut = 29}},
    recover = {speed = 7.6, lead = 84, look = {shoeCut = 29}},
    barefoot = {speed = 7.6, lead = 84, look = {shoes = 4, socks = 4}},
    seat = {sitting = true, yaw = math.pi - 0.75, look = {
        build = 9, belly = 9, fullness = 9, hipWidth = 9, glutes = 9, thighSize = 9, calfSize = 9, armSize = 9,
    }},
}

-- Whiten the outfit and blacken one layer: the hanging cloth, or everything it has to cover.
local function dyed(layer)
    local fit = Wardrobe.fit
    return function(look, ink)
        local pose, parts = fit(look, ink)
        for i, part in ipairs(parts) do
            local cloth = i == parts.skirt or i == parts.border
            local legs = parts.skirt + (look.skirt > 1 and 2 or 3)
            local under = not cloth and (i == parts.skirt + 1 or i == legs or i > legs and below[part.kind])
            if cloth or under then part.color = (cloth and "cloth" or "under") == layer and 0 or 0xffffff end
        end
        return pose, parts
    end
end

local function capture(renderer, page, body, pose, layer)
    local fit, name = Wardrobe.fit, "drape-layers.raw"
    Wardrobe.fit = dyed(layer)
    Studio.sheet(renderer, name, #page / rows, rows, function(p, i)
        local look = Look.neutral()
        look.body = body
        local slot, cut, build, fitness = unpack(page[i])
        look[slot] = cut
        for key, value in pairs(pose.look or {}) do look[key] = value end
        if build then look.build, look.fitness = build, fitness end
        p.id, p.yaw, p.speed, p.lead = 1, pose.yaw or math.pi, pose.speed or 0, pose.lead
        p.state.look, p.state.walk, p.state.sitting = Look.encode(look), 1, pose.sitting
        local scale = body == 1 and 1.11 or 1
        return 9 * scale, (pose.sitting and 0.45 or 0.62) * scale, 3
    end)
    Wardrobe.fit = fit
    local path = "build/" .. name
    local file = assert(io.open(path, "rb"))
    local data = file:read("*a")
    file:close()
    assert(os.remove(path))
    return data
end

-- Compare two captures inside one tile. The lit outside of the cloth differs far more than its dark inside.
local function mask(plain, dark, least, width, left, top, w, h)
    local result = {}
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local offset = ((top + y) * width + left + x) * 4 + 2
            result[y * w + x] = plain:byte(offset) - dark:byte(offset) > least
        end
    end
    return result
end

-- Count covered pixels that shine through: cloth lies close by in all four directions.
local function holes(cloth, under, w, h)
    local count, reach = 0, 9
    for y = reach, h - 1 - reach do
        for x = reach, w - 1 - reach do
            local i = y * w + x
            if under[i] then
                local left, right, up, down
                for step = 1, reach do
                    left, right = left or cloth[i - step], right or cloth[i + step]
                    up, down = up or cloth[i - step * w], down or cloth[i + step * w]
                end
                if left and right and up and down then count = count + 1 end
            end
        end
    end
    return count
end

local cuts = {{"skirt", 13}, {"dress", 5}, {"dress", 8}, {"dress", 20}, {"dress", 38}, {"dress", 37}}

-- Inspect the front crease in profile across the shortest cuts and a longer control.
local function seated(renderer)
    window.resize(1920, 1152)
    for body = 1, 2 do
        Studio.sheet(renderer, "sitzprobe-" .. body, #cuts, 3, function(p, i)
            local look = Look.neutral()
            local garment = cuts[(i - 1) % #cuts + 1]
            look.body, look[garment[1]] = body, garment[2]
            if i > #cuts then
                for key, value in pairs(poses.seat.look) do look[key] = value end
            end
            p.yaw = i > 2 * #cuts and 0.53 or math.pi / 2
            p.center = -0.052 * math.sin(p.yaw)
            p.state.look, p.state.sitting = Look.encode(look), true
            return 7.30, body == 1 and 0.56 or 0.51, 3
        end)
    end
    print("PASS drape | seated profile sheets")
end

return function(renderer, apronOnly)
    if arg[3] == "seat" then return seated(renderer) end
    local page = apronOnly and aprons or garments
    local columns = #page / rows
    poses.lap = {sitting = true, yaw = 0.53, look = poses.seat.look}
    window.resize(columns * 165, rows * 280)
    local width, height = window.renderSize()
    local w, h = math.floor(width / columns), math.floor(height / rows)
    for body = 1, 2 do
        for name, pose in pairs(poses) do
            local plain = capture(renderer, page, body, pose)
            local cloth = capture(renderer, page, body, pose, "cloth")
            local under = capture(renderer, page, body, pose, "under")
            assert(#plain == width * height * 4)
            for i, garment in ipairs(page) do
                local left, top = (i - 1) % columns * w, math.floor((i - 1) / columns) * h
                local outer = mask(plain, cloth, 110, width, left, top, w, h)
                local inner = mask(plain, under, 24, width, left, top, w, h)
                local count = holes(outer, inner, w, h)
                local label = ("Rig %d %s %s"):format(body, table.concat(garment, " "), name)
                -- At the front, intentional gaps between the bridal petals reveal the legs.
                local petals = name == "lap" and (garment[2] == 48 or garment[2] == 50)
                if not petals and garment[2] ~= fringes then
                    assert(count <= 4, label .. " shows the legs through the cloth: " .. count)
                end
            end
        end
    end
    print(("PASS drape | %d fits standing, sprinting barefoot, in heels and seated"):format(#page))
end
