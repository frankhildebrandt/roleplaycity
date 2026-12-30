local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local groups = {{20, 47, 50}, {3, 11, 16}, {4, 14, "vest"}, {50, 4, 11, walk = true}}

-- View the pointed bodice from the front and inspect the other hems from behind.
local function extremes(p, look, pose)
    local size = (pose == 1 or pose == 4) and 1 or 9
    look.build, look.fitness = size, size == 1 and 7 or 1
    for _, key in ipairs(Figure.fields) do look[key] = size end
    if pose >= 3 then
        p.state.sitting, p.yaw, p.tilt = true, pose == 4 and math.pi or 2.77, math.rad(-14)
    else
        p.speed, p.lead, p.yaw = 5.8, pose == 2 and 38 or 54, math.pi
    end
    if look.top == 4 then p.yaw = pose == 3 and 0.27 or 0 end
end

local function outfit(p, i, body, tops, cut, dye, shirt)
    local look = Look.neutral()
    local top = tops[math.ceil(i / 4)]
    local pose = (i - 1) % 4 + 1
    look.body, look.hair, look.outfit, look.trousers, look.bra = body, 9, 8, 8, 3
    if top == "vest" then look.vest, look.vestColor = 3, shirt
    else look.top, look.topColor = top, shirt end
    look.briefs, look.briefsColor = cut, dye
    if tops.walk then
        p.yaw, p.speed, p.lead = 0.1, 1.55, 34 + (pose - 1) * 9
    else
        extremes(p, look, pose)
    end
    p.state.look = Look.encode(look)
    local hip = body == 1 and 1.01 or 0.92
    return 5.2, p.state.sitting and hip - 0.47 or hip, 2
end

-- Confirm that the reference shirt itself covers the lower spine, even when seated.
local function back(red, blue, changed)
    local w, h = window.renderSize()
    for column = 1, 4 do
        local x = math.floor((column - 0.5) * w / 4)
        for y = math.floor(2.12 * h / 3), math.floor(2.38 * h / 3) do
            assert(changed(red, blue, 1 + (y * w + x) * 4), "Gap in tied blouse")
        end
    end
end

-- Two shirt rows on either side avoid comparing the antialiased edge of the hem.
local function mask(red, blue, changed)
    local w, h = window.renderSize()
    local step = w * 4
    local function row(i)
        return changed(red, blue, i) and changed(red, blue, i - 4) and changed(red, blue, i + 4)
    end
    local region, seen = {}, {}
    for i = 2 * step + 5, #red - 2 * step - 4, 4 do
        if row(i) and row(i - step) and row(i + step) and row(i - 2 * step) and row(i + 2 * step) then
            local pixel = (i - 1) / 4
            local tile = 1 + math.floor(pixel % w / (w/4)) + math.floor(pixel / w / (h/3)) * 4
            seen[tile] = true
            region[#region + 1] = i
        end
    end
    for i = 1, 12 do assert(seen[i], "Missing shirt reference " .. i) end
    return region
end

local function check(renderer, pixels, changed, body, tops, cuts)
    local function capture(cut, dye, shirt)
        return pixels(renderer, function(p, i)
            return outfit(p, i, body, tops, cut, dye, shirt)
        end)
    end
    local first, second = capture(5, 3, 46), capture(5, 3, 12)
    if tops[3] == 50 then back(first, second, changed) end
    local region = mask(first, second, changed)
    for _, cut in ipairs(cuts) do
        local red, blue = capture(cut, 46, 3), capture(cut, 12, 3)
        for _, pixel in ipairs(region) do
            if changed(red, blue, pixel) then
                local top = tops[math.ceil(3 * pixel / #red)]
                local w = window.renderSize()
                local index = (pixel - 1) / 4
                error(("Rig %d briefs %d through top %s at (%d, %d)"):format(
                    body, cut, top, index % w, math.floor(index / w)))
            end
        end
    end
end

return function(renderer, pixels, changed, cuts)
    for body = 1, 2 do
        for _, tops in ipairs(groups) do check(renderer, pixels, changed, body, tops, cuts) end
    end
    print("PASS briefs | 1632 moving shirt hems over visible briefs")
end
