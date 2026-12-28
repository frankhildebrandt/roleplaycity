local Figure = require("tests.animation_figure")
local sole = require("games.linden.character.animation.soles")
local cut = assert(tonumber(arg[4]))

-- Emit only the row of each skinning matrix that turns bind positions into heights above level ground.
local function heightRow(figure, bone)
    local function y(x, y, z)
        local _, h = figure.pose:point(bone, x, y, z)
        return h * figure.motion.scale + figure.motion.offset
    end
    local offset = y(0, 0, 0)
    io.write((" %.9f %.9f %.9f %.9f"):format(y(1, 0, 0)-offset, y(0, 1, 0)-offset, y(0, 0, 1)-offset, offset))
end

local function measure(body, height, style, speed)
    local figure = Figure.new(body, {walk = style}, nil, height, sole(body, cut))
    figure:run(0.25, 60)
    figure.player.speed = speed
    figure:run(1.25, 60)
    for frame = 1, 96 do
        figure:step(1/60)
        for i, side in ipairs({"l", "r"}) do
            io.write(body, " ", height, " ", style, " ", speed, " ", frame, " ", i, " ",
                     figure.motion.gait.feet[i].planted and 1 or 0)
            for _, name in ipairs({"calf_", "foot_", "ball_"}) do heightRow(figure, name .. side) end
            io.write("\n")
        end
    end
end

-- Send both sole profiles first so the test can compare them with the exported contact points.
for body = 1, 2 do
    local profile = sole(body, cut)
    io.write(profile.heel, " ", profile.tip, " ", profile.spring, " ", profile.thickness, " ",
             profile.pitch, " ", profile.rise, "\n")
end
for body = 1, 2 do
    for _, height in ipairs({1, 5, 9}) do
        for style = 1, 6 do
            for _, speed in ipairs({1.55, 3.25, 5.8, 7.6}) do measure(body, height, style, speed) end
        end
    end
end
