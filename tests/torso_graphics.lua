local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1344, 1024, "Passform", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- Reproduce the slim athletic fitting with the original denim and the patterned plunge cut.
local function fitting(body)
    local look = Look.neutral()
    look.body, look.height, look.build, look.fitness = body, 9, 1, 7
    look.hair, look.skin, look.outfit, look.trousers = 9, 2, 8, 2
    look.bra, look.braColor, look.braPrint = 15, 7, 12
    look.chest, look.bust, look.neckline = 5, 7, 1
    return look
end

-- Preserve the surrounding HUD when a zoomed avatar extends beyond its tile.
local function clipTest()
    local player = {id = 1, speed = 0, yaw = 0, x = 0, z = 0, state = {wave = 0, look = Look.encode(fitting(2))}}
    local w, h = window.size()
    window.begin()
    overlay.clear(0x243b42)
    local avatar = Avatar.new()
    avatar:studioShadow(renderer, player, 0, 1.24, 2.6)
    overlay.clip(w/4, h/4, w/2, h/2)
    renderer:studio(1.95, 1.24, 26, w/2, h/2, true)
    avatar:draw(renderer, player, 0)
    renderer:finish()
    overlay.unclip()
    local path = "build/torso-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    assert(window.screenshot(path))
    window.finish()
    local f = assert(io.open(path, "rb"))
    local pixels = f:read("*a")
    f:close()
    assert(os.remove(path))
    w, h = window.renderSize()
    local clear, inside, outside = pixels:sub(1, 3), 0, 0
    for y = 0, h-1, 4 do
        for x = 0, w-1, 4 do
            local i = (w*y+x)*4+1
            if pixels:sub(i, i+2) ~= clear then
                if x < w/4-1 or x > 3*w/4+1 or y < h/4-1 or y > 3*h/4+1 then
                    outside = outside + 1
                else
                    inside = inside + 1
                end
            end
        end
    end
    print(("Studio clip: %d samples inside, %d outside"):format(inside, outside))
    assert(inside > 500 and outside == 0, "Avatar outside the selected studio tile")
end

local function fabric(look)
    local _, parts = Wardrobe.fit(Look.decode(Look.encode(look)))
    for _, part in ipairs(parts) do
        if part.kind == 15 then return part.mesh end
    end
    error("Expected fitted fabric")
end

local function variants(look, column)
    if column == 2 then look.neckline = 5 end
    if column == 3 then look.bustL, look.liftL, look.bustR, look.liftR = 5, 1, 1, 5 end
    if column == 4 then look.bustL, look.liftL, look.bustR, look.liftR = 1, 5, 5, 1 end
end

-- A cache miss is required only when the shape changes. Retain the original for the return trip.
local function check(look)
    local original = fabric(look)
    for _, key in ipairs({"liftL", "liftR", "bustL", "bustR", "neckline", "cleavage"}) do
        look[key] = look[key] + 1
        assert(fabric(look) ~= original, key)
        look[key] = look[key] - 1
    end
    assert(fabric(look) == original)
end

-- Compare the old maximum and intermediate sizes across four layers at the same camera distance.
local function extended(body)
    local sizes, clothes = {4, 6.5, 7, 7.5, 8.25, 9}, {{"top", 20}, {"bra", 15}, {"dress", 21}, {"coat", 51}}
    Studio.sheet(renderer, "brustumfang-" .. body, #sizes, #clothes, function(p, i)
        local look = fitting(body)
        local row = math.ceil(i / #sizes)
        local slot, cut = unpack(clothes[row])
        look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, 9, 1
        look.chest, look.bust = sizes[(i - 1) % #sizes + 1], sizes[(i - 1) % #sizes + 1]
        look.neckline, look.cleavage = 2.5, 3.125
        if slot == "coat" then look.top = 20 end
        p.id, p.yaw, p.state.look = 1, row == 3 and 0.6 or -1.32, Look.encode(look)
        local scale = Stature.scale(body, look.height)
        return 4.8 * scale, (body == 1 and 1.28 or 1.19) * scale, 0
    end)
end

-- Show all five steps of the fold on a top, a dress, a bra and a bikini.
local function folds(body)
    local garments = {{"top", 22}, {"dress", 23}, {"bra", 15}, {"swim", 5}}
    Studio.sheet(renderer, "falte-" .. body, 5, #garments, function(p, i)
        local look = fitting(body)
        local slot, cut = unpack(garments[math.ceil(i / 5)])
        look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, 9, 1
        look.chest, look.neckline, look.cleavage = 4, 3, (i - 1) % 5 + 1
        p.id, p.yaw, p.state.look = 1, 0.3, Look.encode(look)
        local scale = Stature.scale(body, look.height)
        return 3.9 * scale, (body == 1 and 1.31 or 1.22) * scale, 0
    end)
end

clipTest()
local angles = {0, 0.35, -1.32, 2.77}
for body = 1, 2 do
    folds(body)
    extended(body)
    Studio.sheet(renderer, "passform-" .. body, 4, 3, function(p, i)
        local look = fitting(body)
        local column = (i - 1) % 4 + 1
        if i > 4 then look.top, look.topColor = 20, 14 end
        if i > 8 then look.dress, look.dressColor = 4, 9 end
        if column == 1 then check(look) end
        variants(look, column)
        p.id, p.yaw, p.state.look = 1, 0, Look.encode(look)
        local scale = Stature.scale(body, look.height)
        return 5.7 * scale, (body == 1 and 1.25 or 1.17) * scale, 0
    end)
    Studio.sheet(renderer, "jeans-" .. body, 4, 3, function(p, i)
        local look = fitting(body)
        p.id, p.yaw, p.state.look = 1, angles[(i-1)%4+1], Look.encode(look)
        local scale = Stature.scale(body, look.height)
        local focus = (body == 1 and 1.12 or 1.04) * scale
        if i > 8 then
            p.state.sitting = true
            focus = focus - Stature.seatDrop(body, scale) * scale
        elseif i > 4 then
            p.speed, p.distance = 3.25, 0.76
        end
        return 5.8 * scale, focus, 0
    end)
end
print("PASS torso | select, return, clip, both rigs, folds, denim in motion and seated")
