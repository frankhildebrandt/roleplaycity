local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Picture = require("tests.picture")
local Studio = require("tests.studio")

-- Use one pose for both samples. Pin just one attachment the second time.
local function capture(renderer, p)
    local w, h = window.size()
    window.begin()
    overlay.clear(0x243b42)
    renderer:studio(4.5, 0.88, 26, w / 2, h / 2, false)
    p.avatar:draw(renderer, p, 2)
    renderer:finish()
    return Picture.take("build").pixels
end

-- Count visible displacements, ignoring sub-pixel colour noise between readbacks.
local function difference(before, after)
    assert(#before == #after)
    local count = 0
    for i = 1, #before, 4 do
        if math.abs(before:byte(i) - after:byte(i)) > 6 then count = count + 1 end
    end
    return count
end

local function motion(renderer, body, pose)
    local look = Look.neutral()
    look.body, look.top, look.bottom, look.outfit, look.trousers = body, 16, 60, 8, 8
    if pose.tails then look.costume = 11 end
    look.coat, look.coatClosure = pose.coat or 1, pose.closed and 2 or 1
    local p = {id = 1, x = 0, z = 0, distance = 0, yaw = 0.64, avatar = Avatar.new(),
        state = {walk = 1, wave = 0, sitting = pose.seated, look = Look.encode(look)}}
    for frame = 0, 120 do
        p.speed = frame < 115 and 5.8 or 0
        p.distance = p.distance + p.speed / 60
        p.avatar:animate(p, frame / 60)
    end
    local avatar = p.avatar
    local loose = avatar.hem.loose
    if pose.tails then
        assert(not loose and avatar.motion.skirt == "costume")
        loose = {assert(avatar.hem.index), assert(avatar.hem.border)}
    elseif pose.coat then
        assert(#loose == 2 and avatar.coat.index == loose[2])
        assert(avatar.coat.amount == (pose.closed and 1 or 0))
        for _, lining in ipairs(avatar.coat.inner) do assert(lining ~= loose[1] and lining ~= loose[2]) end
    else
        assert(#loose == 2)
    end
    local before = capture(renderer, p)
    for _, index in ipairs(loose) do
        avatar.batch:drape(index, 0, 0, 0)
        local after = capture(renderer, p)
        local count = difference(before, after)
        assert(pose.seated and count <= 4 or not pose.seated and count > 40,
            ("Body %d, coat %d, part %d, changed pixels %d"):format(body, look.coat, index, count))
        before = after
    end
    if pose.closed then
        local jacket = avatar.coat
        avatar.batch:fasten(jacket.index, jacket.amount, jacket.top, jacket.bottom)
        local changed = difference(before, capture(renderer, p))
        assert(changed <= 4, "Pinning cloth changed the closure at " .. changed .. " pixels")
        avatar.batch:fasten(jacket.index, 0, 0, 0)
        assert(difference(before, capture(renderer, p)) > 1000, "Opening the jacket must reveal the shirt")
    end
end

-- Inspect the dark fabric between the jacket and the hem from behind and at the side seam.
local function waistbands(renderer, jacket)
    local cuts = jacket and {26, 33, 127, 175} or {33, 75, 127, 175}
    Studio.resize(1200, 1000)
    local picture = Studio.sheet(renderer, nil, 4, 4, function(p, i)
        local look = Look.neutral()
        local row = math.floor((i - 1) / 4)
        look.body, look.hair, look.trousers = row < 2 and 1 or 2, 59, 8
        look.bottom, look.topColor, look.shirtColor, look.bottomColor = cuts[(i - 1) % 4 + 1], 30, 31, 17
        if jacket then
            local size = row % 2 == 0 and 1 or 9
            look.build, look.fullness, look.armSize = size, size, size
            look.hipWidth, look.glutes, look.thighSize, look.belly = size, size, size, size
            look.top, look.outfit, look.coat, look.coatColor = 20, 8, 61, 42
            p.yaw, p.tilt = 2.35, math.rad(18)
        else
            look.top, look.outfit = row % 2 == 0 and 1 or 20, row % 2 == 0 and 4 or 8
            p.yaw = math.pi
        end
        p.id, p.state.walk, p.state.look = 1, 1, Look.encode(look)
        return jacket and 3.2 or 3.65, (look.body == 1 and 0.984 or 0.892) + 0.054, 3
    end)
    assert(picture.width == 1200 and picture.height == 1000)
    for row = 0, 3 do
        local left, top, right, bottom = 70, 55, 229, 100
        if jacket then
            local seam = row % 2 == 0 and 68 or 29
            left, top, right, bottom = 117, seam, 219, seam + 23
        end
        for col, cut in ipairs(cuts) do
            local start = row * 250 * picture.width + (col - 1) * 300
            local function red(x, y)
                return picture.pixels:byte(4 * (start + y * picture.width + x) + 1)
            end
            assert(red(150, 195) > 60, "Missing trousers in the waist sample")
            for y = top, bottom do
                for x = left, right do
                    if red(x, y) > 50 then
                        error(("Exposed waist on bottom %d, row %d, %s at %d,%d")
                            :format(cut, row, jacket and "side" or "back", x, y))
                    end
                end
            end
        end
    end
end

-- A dye change beneath a solid blazer must not colour its back, even at the widest hip setting.
local function blazer(renderer)
    Studio.resize(900, 900)
    local vests = {2, 4, 5, 6, 7, 8, 9, 11, 12}
    local function sample(dye)
        return Studio.sheet(renderer, nil, 3, 3, function(p, i)
            local look = Look.neutral()
            look.body, look.hair, look.outfit, look.trousers = 2, 59, 8, 8
            look.jacket, look.bottom, look.vest, look.vestColor = 3, 55, vests[i], dye
            look.build, look.fullness, look.armSize = 9, 9, 9
            look.hipWidth, look.glutes, look.thighSize, look.calfSize, look.belly = 9, 9, 9, 9, 9
            p.yaw, p.id, p.state.walk, p.state.look = math.pi, 1, 1, Look.encode(look)
            return 3.2, 0.892 - 0.063, 3
        end).pixels
    end
    local light, dark = sample(17), sample(30)
    for i, vest in ipairs(vests) do
        local start = math.floor((i - 1) / 3) * 300 * 900 + (i - 1) % 3 * 300
        for y = 0, 128 do
            for x = 7, 292 do
                local offset = 4 * (start + y * 900 + x) + 1
                if math.abs(light:byte(offset) - dark:byte(offset)) > 12 then
                    error(("Vest %d shows through the blazer at %d,%d"):format(vest, x, y))
                end
            end
        end
    end
end

return function(renderer)
    Studio.resize(720, 800)
    for body = 1, 2 do
        motion(renderer, body, {})
        motion(renderer, body, {seated = true})
        motion(renderer, body, {coat = 31})
        motion(renderer, body, {coat = 31, closed = true})
        motion(renderer, body, {tails = true})
    end
    waistbands(renderer, false)
    waistbands(renderer, true)
    blazer(renderer)
    print("PASS cloth | sleeves, hems, tails, seated rest, jacket fastening, covered waistbands and blazer lining")
end
