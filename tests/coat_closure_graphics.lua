local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1200, 820, "Jackenverschlüsse", true)
assert(not window.visible())
window.limit(0)
window.resize(1680, 1260)
local renderer = Renderer.new(1024, require("engine.client.shader"))
for _ = 1, 3 do
    window.begin()
    overlay.clear(0x243b42)
    window.finish()
end

local function outfit(body, slot, cut, shape)
    local look = Look.neutral()
    look.body, look[slot], look.outfit, look.top = body, cut, 8, 33
    look.shoes = 4
    if shape then
        for _, key in ipairs({"build", "fitness", "fullness", "belly", "hipWidth", "chest", "bust", "neckline", "armSize"}) do
            look[key] = shape == "broad" and Look.limits[key] or 1
        end
    end
    return look
end

-- Toggle a moving actor in both directions. Keep the same rig, gait, garment and batch
-- and check the actual hand crosses the chest on its way from the hem to the collar.
local function gesture(body, cut, shape)
    local look = outfit(body, "coat", cut, shape)
    local p = {id = 1, x = 0, z = 0, yaw = 0, speed = 1.4, state = {wave = 0, look = Look.encode(look)}}
    local avatar = Avatar.new()
    avatar:animate(p, 0)
    local batch, motion, pose = avatar.batch, avatar.motion, avatar.pose
    local jacket = avatar.parts[avatar.parts.coat]
    assert(jacket.kind == 15 and jacket.mesh)
    for _, choice in ipairs({2, 1}) do
        look.coatClosure = choice
        p.state.look = Look.encode(look)
        local at = motion.time
        for frame = 1, 84 do
            local t = at + frame / 60
            p.distance, p.z = p.speed * t, -p.speed * t
            avatar:animate(p, t)
            assert(avatar.batch == batch and avatar.motion == motion and avatar.pose == pose)
            if frame == 31 then
                local x, _, z = pose:point("index_03_r", pose:pivot("index_03_r"))
                assert(math.abs(x) < 0.1 and z < -0.10)
                assert(avatar.coat.amount > 0 and avatar.coat.amount < 1 and motion.arms.fastening)
            end
        end
        assert(avatar.coat.done and avatar.coat.amount == choice - 1 and not motion.arms.fastening)
    end
end

local name = "closure-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local w, h = window.renderSize()
local rows, columns = 5, 6
local page = rows * columns

-- Centre the camera on the fastening of each barefoot rig, excluding the height of shoes.
local function capture(items, first, choice, dye)
    Studio.sheet(renderer, name, columns, rows, function(p, i)
        local item = items[first + i - 1] or items[first]
        local look = item.look
        look.coatClosure, look.topColor = choice, dye
        p.id, p.yaw, p.state.look = 1, item.yaw or 0, Look.encode(look)
        p.center = item.offset
        local scale = Stature.scale(look.body, look.height)
        return 5.2 * scale, item.center * scale, 0
    end)
    local file = assert(io.open("build/" .. name, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove("build/" .. name) and #pixels == 4 * w * h)
    return pixels
end

-- Isolate the shirt by swapping its red and blue dyes while keeping the jacket unchanged.
local function difference(a, b, i)
    local cx = ((i - 1) % columns + 0.5) * w / columns
    local cy = (math.floor((i - 1) / columns) + 0.5) * h / rows
    local count = 0
    for y = math.floor(cy - h * 0.006), math.ceil(cy + h * 0.006) do
        for x = math.floor(cx - h * 0.008), math.ceil(cx + h * 0.008) do
            local offset = (y * w + x) * 4 + 1
            local r, _, blue = a:byte(offset, offset + 2)
            local rr, _, bb = b:byte(offset, offset + 2)
            if math.abs(r - rr - blue + bb) > 21 then count = count + 1 end
        end
    end
    return count
end

local items, covered = {}, {}
local folds = {[54] = true, [61] = true, [71] = true, [78] = true, [79] = true,
               [104] = true, [106] = true, [107] = true, [108] = true, [109] = true, [110] = true, [113] = true}
local revier = {114, 115, 117, 118, 119}
for _, cut in ipairs(revier) do folds[cut] = true end
for _, cut in ipairs({120, 125, 127, 130, 133, 135, 138, 141, 144}) do folds[cut] = true end

-- Test the cowl and bow blouses as well as a flat shirt under each kind of fastening.
local function sample(body, slot, cut, shape)
    local look = outfit(body, slot, cut, shape)
    local pattern = Outfit.fastening(look)
    if not pattern then return end
    local shoulder = body == 1 and 1.454 or 1.354
    local center = shoulder - (pattern[1] + pattern[2]) / 2000
    local label = ("Rig %d %s %d %s"):format(body, slot, cut, shape or "neutral")
    items[#items + 1] = {look = look, center = center, label = label}
    if folds[cut] then
        local shirts = cut >= 114 and {31, 44, 57, 63, 64, 65, 66, 67} or cut == 113 and {31, 44, 63, 64} or
                       cut >= 104 and {31, 44, 58, 60, 62} or {31, 44}
        for _, top in ipairs(shirts) do
            local layered = outfit(body, slot, cut, shape)
            layered.top = top
            items[#items + 1] = {look = layered, center = center, label = label .. " top " .. top}
        end
    end
    if not shape and (cut == 5 or cut == 54 or cut == 79 or cut == 120 or cut == 135 or cut == 138) then
        local blouse = outfit(body, slot, cut, shape)
        blouse.top = 31
        local lateral = body == 1 and 0.071 or 0.060
        for _, offset in ipairs({-lateral, lateral}) do
            covered[#covered + 1] = {look = blouse, center = shoulder + 0.083,
                label = label .. " shoulder " .. offset, offset = offset}
        end
    elseif cut == 61 or cut == 71 or cut == 78 or cut == 125 or cut == 133 or cut == 141 then
        covered[#covered + 1] = {look = look, center = shoulder - 0.225,
            label = label .. " side seam", yaw = 1.255, offset = -0.016}
    elseif cut == 96 then
        local layered = outfit(body, slot, cut, shape)
        layered.top = 44
        items[#items + 1] = {look = layered, center = shoulder - 0.430, label = label .. " lower placket"}
    end
end

for body = 1, 2 do
    for _, shape in ipairs({false, "slim", "broad"}) do
        for _, id in ipairs({54, 67, 79, 104, 106, 107, 108, 109, 110, 113}) do gesture(body, id, shape) end
        for _, id in ipairs(revier) do gesture(body, id, shape) end
        for id = 120, 145 do
            if id ~= 128 and id ~= 139 then gesture(body, id, shape) end
        end
        for _, slot in ipairs({"jacket", "coat"}) do
            for cut = 2, Look.limits[slot] do sample(body, slot, cut, shape) end
        end
    end
end

-- Only an open placket exposes the shirt. Shoulders and side seams stay opaque in either position.
local function check(probes, front)
    for first = 1, #probes, page do
        for choice = 1, 2 do
            local a, b = capture(probes, first, choice, 8), capture(probes, first, choice, 12)
            local exposed = front and choice == 1
            for i = 1, math.min(page, #probes - first + 1) do
                local pixels = difference(a, b, i)
                local label = probes[first + i - 1].label
                assert(exposed and pixels > 80 or not exposed and pixels == 0,
                       ("%s closure %d changed %d pixels"):format(label, choice, pixels))
            end
        end
    end
end

check(items, true)
check(covered, false)
assert(not window.visible() and #items > 0)
print(("PASS closure | %d fronts, %d side and shoulder probes, hand motions on both rigs"):format(#items, #covered))
