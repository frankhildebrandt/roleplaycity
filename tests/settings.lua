local Client = require("engine.client")
local Camera = require("engine.client.camera")
local Voice = require("engine.voice")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local Settings = require("games.linden.settings")
local controls = require("games.linden.controls")
local originalInput, originalWindow, originalStorage = input, window, storage
local event, changes, stored, failed = {}, {}, {}
window = {
    focused = function() return not event.blur end, limit = function() end,
    size = function() return 560, 420 end, headroom = function() return event.headroom or 1 end,
}
storage = {
    read = function(k) return stored[k] end,
    write = function(k, v) if failed then return false end stored[k] = v return true end,
}
input = {
    captured = function() return changes[#changes] == true and not event.dropped end,
    capture = function(locked)
        changes[#changes+1] = locked and not event.refused
        return not event.refused
    end,
    pressed = function(k) return k == event.press end,
    down = function(k) return event.key == k end,
    position = function() return 0, 0 end, clicked = function() return false end,
    delta = function() return event.dx or 0, 0 end,
    wheel = function() return 0 end, mouse = function() return false end,
}
local device = require("tests.devices").new(32)
local config = {name = "Local"}
local me = {id = 1}
local session = {id = 1, players = {me}, host = {flush = function() end}, move = function() end}
function session:voice(packet)
    assert(opus.valid(packet))
    self.sent = true
end
local style = {controls = controls, pushToTalk = function() return input.down(string.byte("V")) end}
local client = setmetatable({
    voice = Voice.new(device), camera = Camera.new(), style = style, session = session,
    game = {voice = true}, settings = Settings.new(config, {}), scene = {
        configure = function(self, values) self.applied = values end,
    },
}, Client)
client.dispatch = function(key) client:action(key) end
local settings, camera, voice = client.settings, client.camera, client.voice
settings:apply(client)
local function step(press, extra)
    event = extra or {}
    event.press = type(press) == "string" and string.byte(press) or press
    client:control(1/60)
end
assert(not voice.threshold and not camera.locked and not voice.mic)
step("O")
step(key.right)
assert(settings.active and client.scene.applied.range == 3)
step(key.right)
local ultra = client.scene.applied
assert(Presets.index(settings.draft) == 4 and ultra.range == 5 and ultra.detail == 4)
assert(ultra.shadowSize == 4096 and ultra.lod == 2.75 and ultra.grain == 2048 and ultra.mirror == 1920 and ultra.rays == 3)
assert(ultra.film.fineBloom and ultra.film.fineShafts and ultra.film.hdr)
step(key.down)
step(key.left)
assert(Presets.index(settings.draft) == 5 and client.scene.applied.range == 4)
step(key.up)
step(key.left)
assert(Presets.index(settings.draft) == 4)
step(key.escape)
assert(not settings.active and client.scene.applied.range == 2 and not client.quit)
step(key.f3)
for _ = 1, 4 do step(key.tab) end
step(key.right)
step(key.tab)
step(key.right)
assert(settings.page == 6 and settings.draft.voice == 2)
assert(not voice.threshold and not voice.mic and not camera.captured)
failed = true
step(key.enter)
assert(settings.active and settings.failure and not voice.mic)
failed = false
step(key.enter)
assert(not settings.active and camera.captured and voice.threshold and not voice.mic)
step(nil, {dx = 300})
assert(camera.yaw == 0 and voice.mic)
step(nil, {dx = 20})
assert(camera.yaw > 0.02 and #changes == 1 and session.sent)
step(nil, {blur = true})
assert(not camera.captured and not voice.mic)
step()
assert(camera.captured and voice.mic)
-- A complete blur and refocus can happen between two client frames.
local previous = camera.yaw
step(nil, {dropped = true, refused = true, dx = 320})
assert(camera.locked and not camera.captured)
step(nil, {dx = 450})
assert(camera.captured and camera.yaw == previous)
step(nil, {dx = 450})
assert(camera.yaw == previous)
step(nil, {dx = 10})
assert(camera.yaw > previous)
step("B")
assert(client.silenced and not voice.mic)
step("B")
assert(not client.silenced and voice.mic)
step(key.escape)
assert(not camera.captured and not camera.locked and not client.quit)
step("L", {refused = true})
assert(camera.locked and not camera.captured)
step(key.escape)
assert(not camera.locked and not client.quit)
step("L")
assert(camera.captured)
step("O")
assert(not voice.mic and not camera.captured)
assert(Settings.new(config, {}).values.voice == 2)
assert(Options.read(stored[settings.key] .. "1").voice == 1 and Options.read("bad").capture == 1)
-- A profile saved before the light effects keeps every choice, including a muted microphone.
local old = Options.read("3125121312135")
assert(old.range == 3 and old.limit == 1 and old.capture == 1 and old.sensitivity == 2 and old.voice == 3)
assert(old.threshold == 5 and old.hdr == 2 and old.glow == 3 and #Options.pack(old) == 26)
assert(Options.read(Options.pack(old)).voice == 3 and Options.read("31251213121351").voice == 1)
assert(Options.graphics(Options.read("3125521312135")).limit == 0, "Preserve unlimited frame rates")
local values = Options.read()
values.capture, values.vision, values.motion, values.focus, values.voice = 2, 1, 1, 5, 3
values.fov, values.limit, values.volume = 9, 8, 2
for i = 1, 4 do
    Presets.apply(values, i)
    local restored = Options.read(Options.pack(values))
    assert(Presets.index(restored) == i and restored.voice == 3 and restored.capture == 2)
    assert(restored.volume == 2 and restored.vision == 1 and restored.focus == 5 and restored.motion == 1)
    assert(Options.graphics(restored).fov == 88 and Options.graphics(restored).limit == 240)
end
local high = Options.pack(values)
assert(high:sub(1,1) == "U" and Options.read(high:sub(1,28)).voice == 3)
assert(Options.read(high:sub(1,28)).shadow == 2 and Options.read(high).shadow == 4)
local shaded = Options.read(high:sub(1,29))
assert(shaded.shadow == 4 and shaded.occlusion == 2 and shaded.clouds == 2)
assert(Options.read(high:sub(1,27)).voice == 1 and Options.read(high .. "0").voice == 1)
assert(Options.read(high:sub(1,-2) .. "x").voice == 1)
for _, page in ipairs(Options.pages) do
    for _, row in ipairs(page) do
        if row[1] ~= "profile" then
            local sample = Options.read()
            for n = 1, #row[3] do
                sample[row[1]] = n
                assert(Options.read(Options.pack(sample))[row[1]] == n, row[1])
            end
        end
    end
end
assert(Options.read("3125121392135").voice == 1, "A damaged old profile must not change the microphone")
local previous = Options.pack(old):sub(1, 23)
local restored = Options.read(previous)
assert(Options.pack(restored) == previous .. "232" and restored.voice == 3)
assert(Options.graphics(restored).lod == 1 and Options.graphics(restored).transition == 0.32)
for distance = 1, 6 do
    for fade = 1, 4 do
        local code = previous .. distance .. fade
        local profile = Options.read(code)
        assert(profile.voice == old.voice and Options.pack(profile) == code .. "2")
        local graphics = Options.graphics(profile)
        assert(graphics.lod == (distance + 2)/4 and (graphics.transition > 0) == (fade > 1))
    end
end
assert(Options.read(previous .. "3").voice == 1 and Options.read(previous .. "72").voice == 1)
local beforeSound = Options.read(Options.pack(old):sub(1, 18))
assert(beforeSound.voice == old.voice and beforeSound.volume == 7 and beforeSound.ambience == 6)
assert(Options.read(Options.pack(old):sub(1, 22)).voice == 1)
local mix = Options.read(Options.pack(old):sub(1, 18) .. "19328")
assert(mix.volume == 1 and mix.ambience == 9 and mix.footsteps == 3 and mix.traffic == 2 and mix.interaction == 8)
assert(mix.vision == 2 and mix.voice == old.voice and not Options.graphics(mix).calm)
mix.vision = 1
assert(Options.pack(mix):sub(-8) == "19328231" and Options.graphics(Options.read(Options.pack(mix))).calm)
-- A profile saved before the ambient shadows keeps its choices and starts with both new shadows.
local beforeShade = Options.read(Options.pack(mix):sub(1, 26))
assert(beforeShade.vision == 1 and beforeShade.voice == old.voice)
assert(beforeShade.occlusion == 2 and beforeShade.clouds == 2)
beforeShade.occlusion, beforeShade.clouds = 1, 1
local bare = Options.graphics(Options.read(Options.pack(beforeShade))).film
assert(not bare.occlusion and not bare.clouds and bare.hdr)
-- A profile saved before the edge filters keeps FXAA and draws every pixel.
local beforeEdges = Options.read(Options.pack(beforeShade):sub(1, 31))
assert(beforeEdges.occlusion == 1 and beforeEdges.clouds == 1)
local plain = Options.graphics(beforeEdges)
assert(plain.antialias == 1 and plain.scale == 1)
beforeEdges.antialias, beforeEdges.scale = 4, 1
local upscaled = Options.graphics(Options.read(Options.pack(beforeEdges)))
assert(upscaled.antialias == 3 and upscaled.scale == 0.67)
-- A profile saved before the light in the skin starts with it and can turn it off.
local beforeSkin = Options.read(Options.pack(beforeEdges):sub(1, 33))
assert(beforeSkin.antialias == 4 and beforeSkin.skin == 2)
beforeSkin.skin = 1
assert(not Options.graphics(Options.read(Options.pack(beforeSkin))).film.scatter)
-- The same holds for coloured light from nearby surfaces.
local beforeBounce = Options.read(Options.pack(beforeSkin):sub(1, 34))
assert(beforeBounce.skin == 1 and beforeBounce.bounce == 2)
beforeBounce.bounce = 1
assert(not Options.graphics(Options.read(Options.pack(beforeBounce))).film.bounce)
-- And for what glass and paint mirror, and for the lights of distant towns.
local beforeMirrors = Options.read(Options.pack(beforeBounce):sub(1, 35))
assert(beforeMirrors.bounce == 1 and beforeMirrors.mirrors == 2)
beforeMirrors.mirrors = 1
assert(not Options.graphics(Options.read(Options.pack(beforeMirrors))).film.mirrors)
local beforeSkyline = Options.read(Options.pack(beforeMirrors):sub(1, 36))
assert(beforeSkyline.mirrors == 1 and beforeSkyline.skyline == 2)
-- And for the smoke above the roofs and for the exposure of an eye.
beforeSkyline.skyline = 1
local beforeSteam = Options.read(Options.pack(beforeSkyline):sub(1, 37))
assert(beforeSteam.skyline == 1 and beforeSteam.steam == 2)
beforeSteam.steam = 1
assert(not Options.graphics(Options.read(Options.pack(beforeSteam))).film.steam)
local beforeIris = Options.read(Options.pack(beforeSteam):sub(1, 38))
assert(beforeIris.steam == 1 and beforeIris.iris == 2)
beforeIris.iris = 1
assert(not Options.graphics(Options.read(Options.pack(beforeIris))).film.iris)
-- And for the height of the clouds.
local beforeBillows = Options.read(Options.pack(beforeIris):sub(1, 39))
assert(beforeBillows.iris == 1 and beforeBillows.billows == 2)
beforeBillows.billows = 1
assert(not Options.graphics(Options.read(Options.pack(beforeBillows))).film.billows)
-- And for the rays of the sun.
local beforeRays = Options.read(Options.pack(beforeBillows):sub(1, 40))
assert(beforeRays.billows == 1 and beforeRays.sunrays == 2)
beforeRays.sunrays = 1
assert(not Options.graphics(Options.read(Options.pack(beforeRays))).film.sunrays)
-- And for flashes, which stay calm once somebody asked for it.
local beforeFlashes = Options.read(Options.pack(beforeRays):sub(1, 41))
assert(beforeFlashes.sunrays == 1 and not Options.graphics(beforeFlashes).dim)
beforeFlashes.flashes = 1
assert(Options.graphics(Options.read(Options.pack(beforeFlashes))).dim)
-- And for the dense grass.
local beforeGrass = Options.read(Options.pack(beforeFlashes):sub(1, 42))
assert(beforeGrass.flashes == 1 and Options.graphics(beforeGrass).grass)
beforeGrass.grass = 1
assert(not Options.graphics(Options.read(Options.pack(beforeGrass))).grass)
-- And for the depth of stones and joints.
local beforeRelief = Options.read(Options.pack(beforeGrass):sub(1, 43))
assert(beforeRelief.grass == 1 and beforeRelief.relief == 2)
beforeRelief.relief = 1
assert(not Options.graphics(Options.read(Options.pack(beforeRelief))).film.relief)
-- And for footprints.
local beforeTracks = Options.read(Options.pack(beforeRelief):sub(1, 44))
assert(beforeTracks.relief == 1 and beforeTracks.tracks == 2)
beforeTracks.tracks = 1
assert(not Options.graphics(Options.read(Options.pack(beforeTracks))).film.tracks)
-- Light beyond white stays off until somebody asks for it on a display that can show it.
local beforeHighlights = Options.read(Options.pack(beforeTracks):sub(1, 45))
assert(beforeHighlights.tracks == 1 and not Options.graphics(beforeHighlights).film.highlights)
beforeHighlights.highlights = 2
assert(Options.graphics(Options.read(Options.pack(beforeHighlights))).film.highlights)
settings.page, settings.row = 3, 2
step(key.right)
assert(settings.draft.highlights == 1 and settings.row == 2, "An ordinary display cannot switch it on")
step(key.right, {headroom = 4})
assert(settings.draft.highlights == 2 and client.scene.applied.film.highlights)
step(key.escape)
step("L")
step(key.escape)
assert(client.quit and not voice.mic)
voice:close()
input, window, storage = originalInput, originalWindow, originalStorage
