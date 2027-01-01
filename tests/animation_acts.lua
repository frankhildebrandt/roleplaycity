local Catalog = require("games.linden.gestures.catalog")
local Emotes = require("games.linden.character.animation.emotes")
local Walks = require("games.linden.character.animation.walks")
local Figure = require("tests.animation_figure")
local min, abs, sqrt, deg, asin, acos = math.min, math.abs, math.sqrt, math.deg, math.asin, math.acos

-- Position of one joint against another one, to the right, up and ahead.
local function offset(figure, joint, base)
    local ax, ay, az = figure:near(joint)
    local bx, by, bz = figure:near(base)
    return {ax - bx, ay - by, az - bz}
end

local function dot(a, b)
    return a[1]*b[1] + a[2]*b[2] + a[3]*b[3]
end

local function unit(a, sign)
    local length = (sign or 1) * sqrt(dot(a, a))
    return {a[1] / length, a[2] / length, a[3] / length}
end

local function cross(a, b)
    return {a[2]*b[3] - a[3]*b[2], a[3]*b[1] - a[1]*b[3], a[1]*b[2] - a[2]*b[1]}
end

local function fingers(figure, side)
    return unit(offset(figure, "middle_01_" .. side, "hand_" .. side))
end

-- Direction a palm faces, in the same axes.
local function palm(figure, side)
    local knuckles = offset(figure, "pinky_01_" .. side, "index_01_" .. side)
    return unit(cross(knuckles, fingers(figure, side)), side == "r" and 1 or -1)
end

-- Bend of a wrist in degrees: towards the thumb alone, and altogether.
local function wrist(figure, side)
    local hand, forearm = fingers(figure, side), unit(offset(figure, "hand_" .. side, "lowerarm_" .. side))
    local thumb = unit(cross(palm(figure, side), hand), side == "r" and 1 or -1)
    return -deg(asin(dot(forearm, thumb))), deg(acos(min(1, dot(forearm, hand))))
end

local function face(figure)
    local ax, ay = figure:near("head")
    local bx, by = figure:near("head", nil, -0.1)
    return {(bx - ax) * 10, (by - ay) * 10}
end

local function gap(a, b)
    return sqrt((a[1] - b[1])^2 + (a[2] - b[2])^2 + (a[3] - b[3])^2)
end

-- Measure a gesture on both bodies while it is held.
local function follow(emote, measure, visit)
    for body = 1, 2 do
        local figure = Figure.new(body):run(0.5)
        figure.player.state.wave, figure.player.state.emote = 2, emote
        figure:run(0.5)
        for _ = 1, 60 do
            figure:step(1 / 60)
            visit(measure(figure), body)
        end
    end
end

local function stays(emote, low, high, measure)
    follow(emote, measure, function(value, body)
        assert(value > low and value < high, ("%s: %.3f on body %d"):format(Emotes[emote].label, value, body))
    end)
end

-- Expect a movement to pass from below the lower to above the upper limit or back at least as often as given.
local function sweeps(emote, low, high, times, measure)
    local count, above = {0, 0}, {}
    follow(emote, measure, function(value, body)
        local now = above[body]
        if value < low then now = false elseif value > high then now = true end
        if above[body] ~= nil and now ~= above[body] then count[body] = count[body] + 1 end
        above[body] = now
    end)
    assert(min(count[1], count[2]) >= times, Emotes[emote].label .. " hardly moves")
end

-- The raised hand swings beside the head above a quiet elbow and shows its palm.
local function wave(id)
    sweeps(id, -0.10, 0, 2, function(f) return offset(f, "middle_03_l", "lowerarm_l")[1] end)
    stays(id, -0.42, -0.33, function(f) return (f:near("lowerarm_l")) end)
    stays(id, 0, 0.10, function(f) return offset(f, "middle_03_l", "eye_l")[2] end)
    stays(id, 0.9, 1.01, function(f) return palm(f, "l")[3] end)
end

local function nod(id)
    sweeps(id, -0.15, -0.02, 3, function(f) return face(f)[2] end)
    stays(id, -0.05, 0.05, function(f) return face(f)[1] end)
end

local function shake(id)
    sweeps(id, -0.15, 0.15, 3, function(f) return face(f)[1] end)
    stays(id, -0.10, 0.02, function(f) return face(f)[2] end)
end

-- The thumb stands above a closed fist in front of the chest.
local function thumb(id)
    stays(id, 0.04, 0.08, function(f) return offset(f, "thumb_03_r", "index_01_r")[2] end)
    stays(id, 0, 0.055, function(f) return gap({f:tip("index", "r")}, {f:tip("pinky", "r")}) end)
    stays(id, 0.8, 1.05, function(f) return f:distance("index_03_r", "hand_r") / f:distance("index_01_r", "hand_r") end)
    stays(id, 0.28, 0.40, function(f) return offset(f, "hand_r", "upperarm_r")[3] end)
end

-- Only the index stays straight on an arm stretched out at shoulder height.
local function point(id)
    stays(id, 0.035, 0.06, function(f) return offset(f, "index_03_r", "index_01_r")[3] end)
    stays(id, -0.05, -0.01, function(f) return offset(f, "middle_03_r", "middle_01_r")[3] end)
    stays(id, 0.40, 0.52, function(f) return offset(f, "hand_r", "upperarm_r")[3] end)
    stays(id, -0.08, 0.02, function(f) return offset(f, "hand_r", "upperarm_r")[2] end)
end

-- Raised shoulders above open palms, which spread to both sides and sink again.
local function shrug(id)
    for _, side in ipairs({"l", "r"}) do
        stays(id, 0.85, 1.01, function(f) return palm(f, side)[2] end)
        stays(id, -0.05, 0.16, function(f)
            local shoulder = offset(f, "upperarm_" .. side, "clavicle_" .. side)
            return shoulder[2] / abs(shoulder[1])
        end)
        sweeps(id, -0.21, -0.14, 1, function(f) return offset(f, "hand_" .. side, "upperarm_" .. side)[2] end)
    end
    stays(id, 0.60, 0.95, function(f) return offset(f, "hand_r", "hand_l")[1] end)
end

-- The trunk bends down and up again from the hips, with one hand at the chest.
local function bow(id)
    sweeps(id, 0.20, 0.42, 1, function(f) return offset(f, "head", "pelvis")[3] end)
    sweeps(id, -0.75, -0.30, 1, function(f) return face(f)[2] end)
    stays(id, 0.20, 0.30, function(f) return f:distance("hand_r", "spine_03") end)
end

-- The fingertips touch the brow and the elbow stands out at shoulder height.
local function salute(id)
    stays(id, 0, 0.05, function(f) return gap({f:tip("middle", "r")}, {f:near("eye_r")}) end)
    stays(id, -0.05, 0.08, function(f) return offset(f, "lowerarm_r", "upperarm_r")[2] end)
    stays(id, 0.2, 0.3, function(f) return offset(f, "lowerarm_r", "upperarm_r")[1] end)
end

-- Both palms face each other and meet crosswise.
local function clap(id)
    sweeps(id, 0.09, 0.15, 5, function(f) return f:distance("middle_01_l", "middle_01_r") end)
    stays(id, -1.01, -0.98, function(f) return dot(palm(f, "l"), palm(f, "r")) end)
    stays(id, 30, 45, function(f) return deg(acos(dot(fingers(f, "l"), fingers(f, "r")))) end)
end

local function surrender(id)
    for _, side in ipairs({"l", "r"}) do
        stays(id, 0.09, 0.20, function(f) return offset(f, "hand_" .. side, "eye_" .. side)[2] end)
        stays(id, 0.95, 1.01, function(f) return palm(f, side)[3] end)
    end
end

-- A flat hand shades both eyes while they search the horizon.
local function shade(id)
    stays(id, 0.02, 0.05, function(f) return offset(f, "index_01_r", "eye_r")[2] end)
    stays(id, 0.01, 0.04, function(f) return offset(f, "index_02_r", "eye_r")[3] end)
    stays(id, -1.01, -0.9, function(f) return palm(f, "r")[2] end)
    sweeps(id, -0.15, 0.05, 1, function(f) return face(f)[1] end)
end

-- Both hands close the outline: index fingers above, thumbs below and the knuckles apart.
local function heart(id)
    for _, finger in ipairs({"index", "thumb"}) do
        stays(id, 0, 0.015, function(f) return gap({f:tip(finger, "l")}, {f:tip(finger, "r")}) end)
    end
    stays(id, 0.09, 0.13, function(f) return offset(f, "index_01_r", "index_01_l")[1] end)
    stays(id, 0.06, 0.10, function(f) return offset(f, "index_02_r", "thumb_03_r")[2] end)
end

-- The hands trade height as the weight shifts. The supporting arm stays comfortably bent.
local function dance(id)
    sweeps(id, 0.06, 0.14, 2, function(f) return offset(f, "hand_l", "hand_r")[2] end)
    for _, side in ipairs({"l", "r"}) do
        stays(id, 0.15, 0.48, function(f) return offset(f, "hand_" .. side, "pelvis")[3] end)
    end
end

local checks = {wave, nod, shake, thumb, point, shrug, bow, salute, clap, surrender, shade, heart, dance}
assert(#checks == #Catalog.emote + 1 and #Walks == #Catalog.walk)
for id, check in ipairs(checks) do
    assert(id > #Catalog.emote or Emotes[id].label == Catalog.emote[id])
    check(id)
end
for id, walk in ipairs(Walks) do assert(walk.label == Catalog.walk[id]) end

-- No gesture bends a wrist further than a person can.
for id = 1, #Emotes do
    for _, side in ipairs({"l", "r"}) do
        stays(id, -30, 22, function(f) return (wrist(f, side)) end)
        stays(id, -1, 60, function(f) return select(2, wrist(f, side)) end)
    end
end

-- Every gesture ends where it began, compared with a twin that never moved an arm.
for body = 1, 2 do
    local twin = Figure.new(body):run(2.6)
    for id = 1, #Emotes do
        local figure = Figure.new(body):run(0.5)
        figure.player.state.wave, figure.player.state.emote = 2, id
        figure:run(1.5)
        if Emotes[id].sustain then figure.player.state.wave = 0 end
        figure:run(0.6)
        for _, joint in ipairs({"hand_l", "hand_r", "index_03_r", "upperarm_l", "head"}) do
            local rest = offset(figure, joint, "pelvis")
            assert(gap(rest, offset(twin, joint, "pelvis")) < 0.002, Emotes[id].label .. " leaves a trace")
        end
    end
end
