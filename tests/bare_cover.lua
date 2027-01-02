-- Fit every bare upper-body mode with the real models, beside the frames and at once. Only the default mode covers the
-- second body, with a texture of its own.
local Fitting = require("games.linden.character.fitting")
local Look = require("games.linden.character.look")
local Underwear = require("games.linden.character.underwear")
local usual = Underwear.bareMode

window.open(200, 200, "Abdeckung", true)

local function look(body)
    local result = Look.neutral()
    result.body, result.bra, result.briefs, result.outfit, result.trousers = body, 17, 5, 8, 8
    return result
end

local function patiently(fitting)
    local start, time = clock.now(), 0
    repeat
        time = time + 1
        Surface.load()
        assert(clock.now() - start < 10, "The figure did not get ready")
    until fitting:step(time)
end

local function cover(fitting)
    for _, part in ipairs(fitting.parts) do
        if part.variant == -128 then return part end
    end
end

for _, fit in ipairs({patiently, Fitting.finish}) do
    for mode = 1, 3 do
        Underwear.bareMode = mode
        for body = 1, 2 do
            local fitting = Fitting.new(look(body))
            fit(fitting)
            local covered = cover(fitting)
            assert((covered ~= nil) == (mode == 2 and body == 2), "Wrong cover in mode " .. mode)
            assert(not covered or covered.texture ~= fitting.parts[1].texture, "The cover is missing on the skin")
        end
    end
    collectgarbage()
end
Underwear.bareMode = usual
print("Bare upper body: three modes on two bodies, patient and at once")
