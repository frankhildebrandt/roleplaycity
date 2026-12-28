local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Skirts = require("games.linden.character.skirts")
local Panel = require("games.linden.ui.panel")

local actions = {"Gehen", "Drehen", "Sprint", "Abbremsen", "Sitzen"}
local rows = {{2, 1, 12}, {1, 5, 10}, {2, 9, 14}, {1, 1, 19}}

local function pose(look, action)
    local p = {id = 1, x = 0, z = 0, distance = 0, state = {walk = 1, wave = 0, look = Look.encode(look)}}
    p.state.sitting = action == 5
    p.avatar = Avatar.new()
    for frame = 0, 90 do
        p.speed = action == 1 and 1.55 or (action == 3 or action == 4 and frame < 84) and 7.6 or 0
        p.yaw = action == 3 and 1.19 or 0.53
        if action == 2 then p.yaw = p.yaw - math.max(0, math.min(30, 86 - frame)) / 15 end
        p.distance = p.distance + p.speed / 60
        p.avatar:animate(p, 1.5 + frame / 60)
    end
    return p
end

local function actors(outfit)
    local players = {}
    for row, values in ipairs(rows) do
        local body, build, cut = unpack(values)
        local look = outfit(body, build)
        look.skirt, look.skirtPrint = cut, row == 1 and 71 or 1
        if row > 1 then
            look.skirtColor, look.stockings, look.stockingsColor = ({10, 10, 14, 8})[row], 22, 3
            look.belt, look.shoeCut = 1, 1
        end
        players[row] = {}
        for column = 1, #actions do players[row][column] = pose(look, column) end
    end
    return players
end

-- Draw the same skeleton twice. Only the free cloth is allowed to change between the two frames.
local function sheet(renderer, font, players, still)
    local w, h = window.size()
    local width, height = w / #actions, h / #rows
    window.begin()
    overlay.clear(0x243b42)
    for row, values in ipairs(rows) do
        local body, _, cut = unpack(values)
        for column, action in ipairs(actions) do
            local p = players[row][column]
            local avatar = p.avatar
            if still then avatar.batch:drape(avatar.parts.skirt, 0, 0, 0) end
            local x, y = (column - 0.5) * width, (row - 0.5) * height
            local scale = body == 1 and 1.11 or 1
            local distance = (row == 4 and 11.6 or row == 3 and 9.6 or 7.5) * scale
            local target = (row == 4 and 0.51 or 0.68) * scale
            if p.state.sitting then target, distance, p.tilt = 0.40, 10.5 * scale, math.rad(-19) end
            if column == 3 then distance = distance * 1.14 end
            overlay.clip(x - width / 2 + 1, y - height / 2 + 1, width - 2, height - 31)
            renderer:studio(distance, target, 26, x + (column == 3 and 16 or 0), y - 16, false, p.tilt)
            avatar:draw(renderer, p, 3)
            renderer:finish()
            overlay.unclip()
            Panel.label(font, Skirts.names[cut] .. " · " .. action, x, y + height / 2 - 15, 15, 0xfff9ee, width, "center")
        end
    end
    if not still then assert(window.screenshot("build/skirts-actions.png")) end
    local path = "build/skirts-actions.raw"
    assert(window.screenshot(path))
    window.finish()
    local file = assert(io.open(path, "rb"))
    local data = file:read("*a")
    file:close()
    assert(os.remove(path))
    return data
end

return function(renderer, font, outfit)
    window.resize(1800, 1280)
    local players = actors(outfit)
    local moving = sheet(renderer, font, players, false)
    local still = sheet(renderer, font, players, true)
    local w, h = window.renderSize()
    local width, height = w / #actions, h / #rows
    assert(#moving == w * h * 4 and #still == #moving)
    for row = 1, #rows do
        for col, action in ipairs(actions) do
            local changed = 0
            for y = (row - 1) * height, row * height - 1 do
                local start = 1 + 4 * (y * w + (col - 1) * width)
                for pos = start, start + 4 * (width - 1), 4 do
                    if math.abs(still:byte(pos) - moving:byte(pos)) > 4 then changed = changed + 1 end
                end
            end
            local label = action .. " " .. row .. " " .. changed
            if col == 5 then
                local avatar = players[row][col].avatar
                assert(avatar.motion.seated == 1 and not avatar.hem.endTime, label)
                assert(changed <= 4, label)
            else
                assert(changed > 100, label)
            end
        end
    end
    print("PASS skirts | rendered sway, turns, sprint, braking and a still lap")
end
