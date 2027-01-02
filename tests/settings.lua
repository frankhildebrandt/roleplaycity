local Client = require("engine.client")
local Camera = require("engine.client.camera")
local Voice = require("engine.voice")
local Options = require("games.linden.settings.options")
local Pause = require("games.linden.pause")
local Presets = require("games.linden.settings.presets")
local Settings = require("games.linden.settings")
local Underwear = require("games.linden.character.underwear")
local controls = require("games.linden.controls")
local originalInput, originalWindow, originalStorage = input, window, storage
local event, changes, stored, failed = {}, {}, {}
local width, height = 560, 420
window = {
    focused = function() return not event.blur end, limit = function() end,
    size = function() return width, height end, headroom = function() return event.headroom or 1 end,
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
    position = function() return event.x or 0, event.y or 0 end, clicked = function() return event.x ~= nil end,
    delta = function() return event.dx or 0, 0 end,
    wheel = function() return 0 end, mouse = function() return false end,
}
local device = require("tests.devices").new(32)
local config = {name = "Local"}
local me = {id = 1, x = 0, z = 0, state = {}}
local session = {id = 1, players = {me}, host = {flush = function() end}, move = function() end}
function session:voice(packet)
    assert(opus.valid(packet))
    self.sent = true
end
local style = {controls = controls, pushToTalk = function() return input.down(string.byte("V")) end}
local client = setmetatable({
    voice = Voice.new(device), camera = Camera.new(), style = style, session = session,
    game = {voice = true, location = function() return "Lindenkai" end}, world = {}, settings = Settings.new(config, {}), scene = {
        avatars = {},
        configure = function(self, values) self.applied = values end,
    },
}, Client)
client.dispatch = function(key) client:action(key) end
client.pause = Pause.new({}, client.dispatch)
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
assert(ultra.film.fineBloom and ultra.film.shafts and ultra.film.hdr)
step(key.down)
step(key.left)
assert(Presets.index(settings.draft) == 5 and client.scene.applied.range == 4)
step(key.up)
step(key.left)
assert(Presets.index(settings.draft) == 4)
step(key.escape)
assert(not settings.active and client.scene.applied.range == 2 and not client.quit)
-- Both halves of a short light panel must address the same controls after resizing.
step(key.f3)
step(key.tab)
step(key.tab)
local first = settings:layout()
assert(first.offset == 0 and #first.rows == 8 and first.rows[1].h >= 20)
local function click(area)
    step(nil, {x = area.x + area.w - 8, y = area.cy})
end
click(first.sections[2])
local second = settings:layout()
assert(second.offset == 8 and #second.rows == 6 and settings.row == 9)
click(second.rows[6])
assert(settings.row == 14 and settings.draft.shadow == 3 and settings.draft.glow == 3)
width, height = 1440, 900
local full = settings:layout()
assert(full.offset == 0 and #full.rows == 14 and not full.sections)
click(full.rows[14])
assert(settings.row == 14 and settings.draft.shadow == 4)
width, height = 560, 420
assert(settings:layout().offset == 8)
click(settings:layout().sections[1])
step(key.up)
assert(settings.row == 14 and settings:layout().offset == 8)
step(key.down)
assert(settings.row == 1 and settings:layout().offset == 0)
step(key.tab)
step(key.tab)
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
-- The pause menu frees the mouse and gives it back.
step(key.escape)
assert(client.pause.page and not camera.captured and camera.locked and not voice.mic and not client.quit)
step(key.escape)
step()
assert(not client.pause.page and camera.captured and not client.quit)
step(key.f7)
assert(not camera.locked and not camera.captured)
step(key.f7, {refused = true})
assert(camera.locked and not camera.captured)
step()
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
local beforeSpatial = Options.read(Options.pack(beforeBounce):sub(1, 35))
assert(beforeSpatial.spatial == 1 and beforeSpatial.bounce == 1)
beforeSpatial.spatial = 2
local speakers = Options.read(Options.pack(beforeSpatial))
assert(speakers.spatial == 2 and speakers.voice == beforeSpatial.voice and speakers.bounce == 1)
-- Preserve the audio digit at the end of a real 2026.12.45 profile.
local low45 = Options.read("U11132121131331211176767122111123112")
assert(Presets.index(low45) == 1 and low45.voice == 3 and low45.spatial == 2)
local quality = require("games.linden.photos.quality")
local original = Options.pack(low45)
local finder = quality({values = low45})
local photo = quality({values = low45}, true)
assert(photo.film.mirrors and photo.film.skyline and photo.film.steam and photo.film.iris and photo.film.billows)
-- The spatial grid supplies the extra resolution. Each ray needs a full, unjittered render target.
assert(finder.antialias == 3 and photo.antialias == 0 and photo.scale == 1 and photo.motion == 0)
assert(photo.range == 5 and photo.shadowSize == 4096 and photo.grain == 2048 and photo.moods)
assert(Options.pack(low45) == original and Presets.index(low45) == 1 and low45.spatial == 2)
-- The same holds for effects that came after 2026.12.50.
local low50 = Options.read("U1113212113133121117676712211112311211111")
assert(Presets.index(low50) == 1 and low50.grass == 1 and low50.tracks == 1 and low50.flashes == 2)
for i, page in ipairs(Options.pages) do assert(#page <= 16, Options.tabs[i] .. " does not fit into two sections") end
local ultra45 = "U54432421131332423276767942142223222"
local migrated = Options.read(ultra45)
assert(Presets.index(migrated) == 4 and migrated.voice == 3 and migrated.spatial == 2)
-- Its light cones at full size now simply stay on.
assert(migrated.shafts == 2 and Options.graphics(migrated).film.shafts)
local code = ultra45:sub(1, 17) .. "2" .. ultra45:sub(19)
assert(Options.pack(migrated) == code .. "22222222221992222222222222222222")
for _, effect in ipairs({"mirrors", "skyline", "steam", "iris", "billows"}) do
    local v = Options.read(code)
    assert(v[effect] == 2 and Options.graphics(v).film[effect], effect)
    code = code .. "1"
    v = Options.read(code)
    assert(v[effect] == 1 and not Options.graphics(v).film[effect], effect)
    assert(v.spatial == 2 and v.voice == 3 and v.bounce == 2)
end
assert(Options.pack(Options.read(code)):sub(1, #code) == code)
-- And for the rays of the sun.
local beforeRays = Options.read(code)
assert(beforeRays.billows == 1 and beforeRays.spatial == 2 and beforeRays.sunrays == 2)
beforeRays.sunrays = 1
assert(not Options.graphics(Options.read(Options.pack(beforeRays))).film.sunrays)
-- And for flashes, which stay calm once somebody asked for it.
local beforeFlashes = Options.read(Options.pack(beforeRays):sub(1, 42))
assert(beforeFlashes.sunrays == 1 and not Options.graphics(beforeFlashes).dim)
beforeFlashes.flashes = 1
assert(Options.graphics(Options.read(Options.pack(beforeFlashes))).dim)
-- And for the dense grass.
local beforeGrass = Options.read(Options.pack(beforeFlashes):sub(1, 43))
assert(beforeGrass.flashes == 1 and Options.graphics(beforeGrass).grass)
beforeGrass.grass = 1
assert(not Options.graphics(Options.read(Options.pack(beforeGrass))).grass)
-- And for the depth of stones and joints.
local beforeRelief = Options.read(Options.pack(beforeGrass):sub(1, 44))
assert(beforeRelief.grass == 1 and beforeRelief.relief == 2)
beforeRelief.relief = 1
assert(not Options.graphics(Options.read(Options.pack(beforeRelief))).film.relief)
-- And for footprints.
local beforeTracks = Options.read(Options.pack(beforeRelief):sub(1, 45))
assert(beforeTracks.relief == 1 and beforeTracks.tracks == 2)
beforeTracks.tracks = 1
assert(not Options.graphics(Options.read(Options.pack(beforeTracks))).film.tracks)
-- Light beyond white stays off until somebody asks for it on a display that can show it.
local beforeHighlights = Options.read(Options.pack(beforeTracks):sub(1, 46))
assert(beforeHighlights.tracks == 1 and not Options.graphics(beforeHighlights).film.highlights)
beforeHighlights.highlights = 2
assert(Options.graphics(Options.read(Options.pack(beforeHighlights))).film.highlights)
settings.page, settings.row = 3, 2
step(key.right)
assert(settings.draft.highlights == 1 and settings.row == 2, "An ordinary display cannot switch it on")
step(key.right, {headroom = 4})
assert(settings.draft.highlights == 2 and client.scene.applied.film.highlights)
step(key.escape)
-- Older profiles keep the original voice mix, including the low graphics preset.
local previousMix = Options.read(Options.pack(beforeHighlights):sub(1, 47))
assert(previousMix.highlights == 2 and previousMix.nearVolume == 9 and previousMix.callVolume == 9)
assert(low50.nearVolume == 9 and low50.callVolume == 9)
step("O")
step("Q")
assert(Options.tabs[settings.page] == "Ton" and voice.nearVolume == 1 and voice.callVolume == 1)
click(settings:layout().rows[6])
assert(voice.nearVolume == 0 and voice.callVolume == 1 and not voice.muted)
step(key.down)
step(key.left)
assert(voice.nearVolume == 0 and voice.callVolume == 0.875 and not voice.mic)
step(key.escape)
assert(voice.nearVolume == 1 and voice.callVolume == 1)
step("O")
step("Q")
click(settings:layout().rows[7])
step(key.up)
step(key.left)
step(key.enter)
local savedMix = Settings.new(config, {}).values
assert(savedMix.nearVolume == 8 and savedMix.callVolume == 1 and savedMix.voice == 2)
assert(voice.nearVolume == 0.875 and voice.callVolume == 0 and not voice.muted)
-- Profiles from before the drifting weather see it from afar as well, except those with the low preset.
local beforeFronts = Options.read(Options.pack(savedMix):sub(1, 49))
assert(beforeFronts.callVolume == 1 and Options.graphics(beforeFronts).fronts)
beforeFronts.fronts = 1
assert(not Options.graphics(Options.read(Options.pack(beforeFronts))).fronts and low50.fronts == 1)
-- The same goes for worn stone.
local beforeChipped = Options.read(Options.pack(beforeFronts):sub(1, 50))
assert(beforeChipped.fronts == 1 and Options.graphics(beforeChipped).film.chipped)
beforeChipped.chipped = 1
assert(not Options.graphics(Options.read(Options.pack(beforeChipped))).film.chipped and low50.chipped == 1)
-- And for the light that changes from day to day. It costs next to nothing, so the low preset has it too.
local beforeMoods = Options.read(Options.pack(beforeChipped):sub(1, 51))
assert(beforeMoods.chipped == 1 and Options.graphics(beforeMoods).moods and low50.moods == 2)
beforeMoods.moods = 1
assert(not Options.graphics(Options.read(Options.pack(beforeMoods))).moods and Presets.index(low50) == 1)
-- Soft shadows cost time again.
local beforePenumbra = Options.read(Options.pack(beforeMoods):sub(1, 52))
assert(beforePenumbra.moods == 1 and Options.graphics(beforePenumbra).film.penumbra)
beforePenumbra.penumbra = 1
assert(not Options.graphics(Options.read(Options.pack(beforePenumbra))).film.penumbra and low50.penumbra == 1)
-- And so does light from windows.
local beforeWindows = Options.read(Options.pack(beforePenumbra):sub(1, 53))
assert(beforeWindows.penumbra == 1 and Options.graphics(beforeWindows).film.windows)
beforeWindows.windows = 1
assert(not Options.graphics(Options.read(Options.pack(beforeWindows))).film.windows and low50.windows == 1)
-- So does the rain on every car.
local beforeGrime = Options.read(Options.pack(beforeWindows):sub(1, 54))
assert(beforeGrime.windows == 1 and Options.graphics(beforeGrime).grime)
beforeGrime.grime = 1
assert(not Options.graphics(Options.read(Options.pack(beforeGrime))).grime and low50.grime == 1)
-- The rainbow is on in older profiles too.
local beforeRainbow = Options.read(Options.pack(beforeGrime):sub(1, 55))
assert(beforeRainbow.grime == 1 and Options.graphics(beforeRainbow).rainbow)
beforeRainbow.rainbow = 1
assert(not Options.graphics(Options.read(Options.pack(beforeRainbow))).rainbow and low50.rainbow == 1)
-- And so is the Milky Way.
local beforeMilky = Options.read(Options.pack(beforeRainbow):sub(1, 56))
assert(beforeMilky.rainbow == 1 and Options.graphics(beforeMilky).milkyway)
beforeMilky.milkyway = 1
assert(not Options.graphics(Options.read(Options.pack(beforeMilky))).milkyway and low50.milkyway == 1)
-- And the drops on the panes.
local beforeDrops = Options.read(Options.pack(beforeMilky):sub(1, 57))
assert(beforeDrops.milkyway == 1 and Options.graphics(beforeDrops).film.raindrops)
beforeDrops.raindrops = 1
assert(not Options.graphics(Options.read(Options.pack(beforeDrops))).film.raindrops and low50.raindrops == 1)
-- Leaves and pollen in the air are seen like grass.
local beforeDrift = Options.read(Options.pack(beforeDrops):sub(1, 58))
assert(beforeDrift.raindrops == 1 and Options.graphics(beforeDrift).drift)
beforeDrift.drift = 1
assert(not Options.graphics(Options.read(Options.pack(beforeDrift))).drift and low50.drift == 1)
-- Shimmering air is off on low, and everybody else can switch it off alone.
local beforeHeat = Options.read(Options.pack(beforeDrift):sub(1, 59))
assert(beforeHeat.drift == 1 and Options.graphics(beforeHeat).heat)
beforeHeat.heat = 1
assert(not Options.graphics(Options.read(Options.pack(beforeHeat))).heat and low50.heat == 1)
-- Daylight in rooms is on in older profiles as well.
local beforeDaylight = Options.read(Options.pack(beforeHeat):sub(1, 60))
assert(beforeDaylight.heat == 1 and Options.graphics(beforeDaylight).film.daylight)
beforeDaylight.daylight = 1
assert(not Options.graphics(Options.read(Options.pack(beforeDaylight))).film.daylight and low50.daylight == 1)
-- Profiles from before the folds in cloth show them.
local beforeFolds = Options.read(Options.pack(beforeDaylight):sub(1, 61))
assert(beforeFolds.daylight == 1 and Options.graphics(beforeFolds).film.folds)
beforeFolds.folds = 1
assert(not Options.graphics(Options.read(Options.pack(beforeFolds))).film.folds and low50.folds == 1)
-- So are the rings around swimmers.
local beforeWakes = Options.read(Options.pack(beforeFolds):sub(1, 62))
assert(beforeWakes.folds == 1 and Options.graphics(beforeWakes).wakes)
beforeWakes.wakes = 1
assert(not Options.graphics(Options.read(Options.pack(beforeWakes))).wakes and low50.wakes == 1)
-- Rain runs off the roofs in older profiles as well.
local beforeRunoff = Options.read(Options.pack(beforeWakes):sub(1, 63))
assert(beforeRunoff.wakes == 1 and Options.graphics(beforeRunoff).runoff)
beforeRunoff.runoff = 1
assert(not Options.graphics(Options.read(Options.pack(beforeRunoff))).runoff and low50.runoff == 1)
-- The picture eases off at the wheel only, as far as the player allows, and comes back in full afterwards.
local beforeDriving = Options.read(Options.pack(beforeRunoff):sub(1, 64))
assert(beforeDriving.runoff == 1 and beforeDriving.driving == 2)
local beforeRumble = Options.read(Options.pack(beforeDriving):sub(1, 65))
assert(beforeRumble.runoff == 1 and beforeRumble.driving == 2 and beforeRumble.rumble == 2)
local beforeCasts = Options.read(Options.pack(beforeRumble):sub(1, 66))
assert(beforeCasts.rumble == 2 and Options.graphics(beforeCasts).casts)
beforeCasts.casts = 1
assert(not Options.graphics(Options.read(Options.pack(beforeCasts))).casts and low50.casts == 1)
-- Older profiles keep the default bare-torso mode, including the low graphics preset.
local beforeBare = Options.read(Options.pack(beforeCasts):sub(1, 67))
assert(beforeBare.casts == 1 and beforeBare.bareTorso == 2 and low50.bareTorso == 2)
for mode = 1, 3 do
    beforeBare.bareTorso = mode
    assert(Options.read(Options.pack(beforeBare)).bareTorso == mode)
end
assert(Underwear.bareMode == 2)
step("O")
settings.page, settings.row = 1, 11
step(key.right)
assert(settings.draft.bareTorso == 3 and Underwear.bareMode == 3)
step(key.escape)
assert(settings.values.bareTorso == 2 and Underwear.bareMode == 2)
step("O")
settings.page, settings.row = 1, 11
step(key.left)
assert(settings.draft.bareTorso == 1 and Underwear.bareMode == 1)
step(key.enter)
assert(Settings.new(config, {}).values.bareTorso == 1 and Underwear.bareMode == 1)
settings.values.bareTorso, settings.graphics = 2, nil
settings:apply(client)
assert(Underwear.bareMode == 2)
local full = Options.graphics(settings.values)
for level, scale in ipairs({full.scale, 0.77, 0.67}) do
    settings.values.driving, settings.graphics = level, nil
    me.state = {}
    settings:apply(client)
    assert(client.scene.applied.scale == full.scale and client.scene.applied.film.relief == full.film.relief)
    me.state.car = 3
    settings:apply(client)
    local eased = client.scene.applied
    assert(eased.scale == scale and eased.reflections == (full.reflections and level < 3))
    assert(eased.range == full.range and eased.detail == full.detail and eased.grain == full.grain)
end
me.state = nil
settings:apply(client)
assert(client.scene.applied.scale == full.scale)
step(key.f7)
step(key.escape)
assert(client.quit and not voice.mic)
voice:close()
input, window, storage = originalInput, originalWindow, originalStorage
