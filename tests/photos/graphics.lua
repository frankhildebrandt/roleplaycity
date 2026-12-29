local Environment = require("games.linden.environment")
local Wire = require("games.linden.photos.wire")
local files = {}
storage.readAlbum = function(key) return files[key] or "" end
storage.writeAlbum = function(key, bytes) files[key] = bytes return true end

local test = require("tests.device_client")
local step, click = test.step, test.button
local client, me, guest = test.client, test.me, test.guest
local session, hud = client.session, client.hud
local state, peer = session.inbox.photos, test.peer.photos
local backend = window.backend and window.backend() or "opengl"
local function shot(name) return "inselgram-" .. backend .. "-" .. name end
me.characterAge, me.characterName = 48, "Henrik Strand"
guest.characterAge, guest.characterName = 34, "Elif West"
local function scene(hour)
    local frame = Environment.preview(hour)
    frame.stamp = 20652 * 86400 + frame.stamp
    client.world.environment = frame
end
test.sim.environment = {timestamp = function() return client.world.environment.stamp end}
scene(17)
assert(not window.visible() and not client.voice.mic)

local actions, action = {}, session.action
function session:action(data)
    if data:sub(1,11) == "app photos " then
        assert(#data <= 420)
        actions[#actions+1] = data
    end
    action(self, data)
end

local function open(device)
    step({key = device})
    for i, app in ipairs(require("games.linden.devices.apps")[hud.device]) do
        if app == "photos" then
            local page = math.ceil(i / (hud.device == "phone" and 4 or 6))
            if page > 1 then click("page " .. page) end
            click("photos")
            return assert(hud.app == "photos" and state.ready)
        end
    end
    error("Inselgram missing from home screen")
end

-- Only test images of the two fully clothed adult presets from the device fixture.
step()
local previous = client.camera.yaw
open(key.f2)
test.remote("photos open")
assert(#actions == 1 and not next(state.items) and not state.album)
click("@camera", shot("kamera"))
assert(state.camera.ready)
click("@zoom")
assert(state.camera:zoom() == 1.5)
step({wheel = -1})
assert(state.camera:zoom() == 1)
click("@shoot", shot("album"))
local day = state.album.items[1].pixels
assert(#day == Wire.bytes and state.mode == "album" and not state.camera)
assert(state.album.items[1].stamp == client.world.environment.stamp)
scene(23)
click("@camera", shot("nacht"))
step({key = key.enter})
assert(state.album.items[1].pixels ~= day)
scene(17)
click("@camera")
click("@flip", shot("selfie"))
assert(state.camera.ready and state.camera.selfie)
local wall = {trace = function() return 0.3 end}
local camera = state.camera
assert(not camera:place(wall, client.camera, client.scene.avatars[me.id]))
camera.trigger = true
camera:expose()
assert(camera.blocked and not camera.ready and #state.album.items == 2)
local mouse, delta = input.mouse, input.delta
input.mouse = function(button) return button == 1 end
input.delta = function() return -13, 9 end
step()
assert(camera.ready and camera.turn < 0 and camera.tilt > 0)
input.mouse, input.delta = mouse, delta
click("@flip")
click("@flip")
step({hold = key.right})
assert(state.camera.turn > 0)
step({key = key.enter}, shot("portraet"))
local face = state.album.items[1].pixels
assert(face ~= day and client.camera.yaw == previous and #state.album.items == 3)
assert(#actions == 1 and #peer.items == 0 and not peer.picture)
click("@gallery", shot("galerie"))
click("@photo 1")
click("@share")
click("@cancel")
assert(#actions == 1 and not next(peer.items))
click("@share")
step({key = string.byte("P"), chars = {80, 84, 72, 32, 220, 223}, hold = string.byte("V")})
assert(state.draft == "PTH Üß" and not client.voice.mic and hud.app == "photos")
step({key = key.backspace})
assert(state.draft == "PTH Ü")
state.draft = "Feierabend am Lindenkai!"
step({key = key.enter}, shot("entwurf"))
assert(#actions == 1 and #peer.items == 0)
click("@publish", shot("feed"))
assert(state.mode == "feed" and not state.pending and #peer.items == 1 and not peer.picture)
local item = peer.items[1]
assert(item.caption == "Feierabend am Lindenkai!" and item.name == me.characterName)
assert(item.stamp == client.world.environment.stamp)
peer.loading = {id = item.id}
test.remote("photos image " .. item.id)
assert(peer.picture.pixels == face and #actions == 2 + math.ceil(Wire.bytes/Wire.upload))
state.picture = nil
click("@feed")
assert(actions[#actions] == "app photos image 1" and state.picture.pixels == face)
test.remote("photos like 1 1")
test.remote("photos comment 1 Morgen wieder am Kai?")
step(nil, shot("beitrag"))
click("@notes 1")
assert(state.thread.notes[1].text == "Morgen wieder am Kai?")
step({chars = {74, 97, 33}})
step({key = key.enter}, shot("kommentare"))
assert(state.draft == "" and state.thread.notes[2].mine)
click("@erase 1 2")
click("@no")
assert(state.thread.notes[2].mine)
click("@erase 1 2")
click("@yes")
assert(#state.thread.notes == 1)
click("@feed")
click("@like 1 1")
assert(state.items[1].likes == 2 and state.items[1].liked)
click("@like 1 0")
click("@enlarge 1", shot("gross"))
click("@feed")
test.remote("photos post Wer kommt heute mit zum See?")
step()
click("@prev", shot("text"))
click("@follow " .. peer.me .. " 1")
click("@subscriptions")
click("@following")
assert(state.filter == "following" and state.selected == 2)
click("@subscriptions")
click("@follow " .. peer.me .. " 0")
assert(not state.follows[peer.me])
click("@all")
click("@mine")
step({key = key.f4})
assert(hud.device == "tablet")
step({key = key.escape})
open(key.f4)
step(nil, shot("tablet"))
click("@camera", shot("tablet-kamera"))
click("@album")
click("@photo 1")
click("@delete")
click("@yes")
assert(#state.album.items == 2 and peer:find(1))
click("@feed")
click("@remove 1")
click("@yes")
assert(not peer:find(1) and not peer.picture and not state.picture)
click("@write")
step({chars = {77, 111, 105, 110, 33}, key = key.enter})
assert(#peer.items == 1 and state.draft == "Moin!")
click("@publish")
assert(#peer.items == 2 and not peer.items[1].photo and peer.items[1].caption == "Moin!")
click("@notes 3")
test.remote("photos notes 3")
test.remote("photos comment 3 Willkommen!")
assert(#state.thread.notes == 1)
click("@feed")
click("@remove 3")
click("@yes")
assert(not peer:find(3) and not peer.thread)
click("close")
window.resize(560, 420)
open(key.f2)
click("@all", shot("klein"))
click("@notes 2")
test.remote("photos remove 2")
click("@older")
assert(state.mode == "feed" and not state.thread)
click("@camera", shot("klein-kamera"))
state.camera.preview = {frame = function() error("Closed camera performed a blit") end}
step({key = key.escape})
step()
assert(not hud.device and not client.voice.mic and client.camera.yaw == previous)
print("PASS photos graphics | " .. backend .. " | private album, shutter, selfie, draft, feed, two viewers, revocation")
