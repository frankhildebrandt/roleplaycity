local Emotes = require("games.linden.character.animation.emotes")
local Figure = require("tests.animation_figure")

-- A frame of a quarter of a second or more skips all blending. Only a dance sets the pace of the walk in it.
local function hitch(body, id, speed, wave)
    local figure = Figure.new(body, {}, nil, 5):run(0.2, 30)
    local player, gait = figure.player, figure.motion.gait
    player.state.emote, player.state.wave, player.speed = id, 1.5, speed
    figure:run(0.1, 30)
    player.state.wave = wave
    figure:step(0.25)
    local beat = Emotes[id].feet ~= nil and wave > 0 and speed > 0
    assert((gait.beat ~= nil) == beat and gait.roamed == (beat and 1 or 0), Emotes[id].label .. " mistakes its walk")
    figure:run(0.1, 30)
end

for body = 1, 2 do
    for id, emote in ipairs(Emotes) do
        if not emote.pole then
            for _, speed in ipairs({0, 0.8}) do
                hitch(body, id, speed, 1.4)
                hitch(body, id, speed, 0)
            end
        end
    end
end
print("PASS gesture hitch")
