local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

local cuts = {22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 117, 118, 119, 120, 121, 122}

-- Each outer layer must be independent of both the hidden cut and its dye.
local covers = {
    {"trousers", 2}, {"bottom", 5}, {"skirt", 8}, {"shorts", 2},
    {"dress", 6}, {"costume", 2}, {"swimBottom", 5}, {"stockings", 22},
    {"trousers", 7}, {"skirt", 2}, {"bottom", 14}, {"swim", 21},
}

-- Covered pieces must be absent from the batch even at angles outside the camera.
local function fitted(look, covered)
    local code = Look.encode(look)
    local restored = Look.decode(code)
    assert(restored.briefs == look.briefs and restored.briefsColor == look.briefsColor)
    local _, parts = Wardrobe.fit(restored)
    local count = 0
    for _, part in ipairs(parts) do
        if part.kind == 15 and part.color == Fabrics.palette[look.briefsColor] then count = count + 1 end
    end
    assert(count == (covered and 0 or 1), look.briefs)
    return code
end

local function pixels(renderer, setup)
    local name = "briefs-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    Studio.sheet(renderer, name, 4, 3, setup)
    local path = "build/" .. name
    local file = assert(io.open(path, "rb"))
    local raw = file:read("*a")
    file:close()
    local w, h = window.renderSize()
    assert(os.remove(path) and #raw == w * h * 4)
    return raw
end

local function capture(renderer, body, pose, shift, dye)
    return pixels(renderer, function(p, i)
        local look = Look.neutral()
        look.outfit, look.bra, look.trousers, look.body = 8, 3, 8, body
        look.briefs, look.briefsColor = cuts[1 + (i - 1 + (shift or 0)) % #cuts], dye
        if shift then
            local slot, id = unpack(covers[i])
            look[slot] = id
        end
        if pose == "seat" then
            look.build, look.fitness, look.fullness, look.hipWidth, look.glutes = 9, 1, 9, 9, 9
            p.state.sitting, p.yaw, p.tilt = true, 0.52, math.rad(-20)
        else
            look.build, look.fitness, look.thighGap = 1, 7, 9
            p.speed, p.lead, p.yaw = 5.8, 37 + i, 2.85
        end
        p.state.look = fitted(look, shift ~= nil)
        return 6.4, p.state.sitting and 0.53 or body == 1 and 0.98 or 0.89, 2
    end)
end

-- The red dye raises red and lowers blue. A brighter shadow edge can raise both channels.
local function changed(red, blue, offset)
    local r, _, b = red:byte(offset, offset + 2)
    local rr, _, bb = blue:byte(offset, offset + 2)
    return r > rr and bb > b and r - rr + bb - b > 21
end

local function compare(red, blue, visible, label)
    local w, h = window.renderSize()
    local hits = {}
    for offset = 1, #red, 4 do
        if changed(red, blue, offset) then
            local pixel = (offset - 1) / 4
            local tile = 1 + math.floor(pixel % w / (w/4)) + math.floor(pixel / w / (h/3)) * 4
            hits[tile] = (hits[tile] or 0) + 1
        end
    end
    for i, layer in ipairs(covers) do
        local count = hits[i] or 0
        assert(visible and count > 100 or not visible and count == 0,
            ("%s, %s %d, %d changed pixels"):format(label, layer[1], layer[2], count))
    end
end

return function(renderer)
    for body = 1, 2 do
        local red = capture(renderer, body, "sprint", nil, 46)
        compare(red, capture(renderer, body, "sprint", nil, 12), true, "Uncovered rig " .. body)
        for _, pose in ipairs({"sprint", "seat"}) do
            local covered = capture(renderer, body, pose, 0, 12)
            for shift = 0, #cuts - 1 do
                local label = ("Rig %d %s, rotation %d"):format(body, pose, shift)
                compare(capture(renderer, body, pose, shift, 46), covered, false, label)
            end
        end
    end
    print("PASS briefs | 816 covered cuts in motion and 24 positive controls")
    require("tests.briefs_tops")(renderer, pixels, changed, cuts)
end
