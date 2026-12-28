local test = require("tests.device_client")
local client, step = test.client, test.step
local settings, mixer = client.settings, audio.effects()
client.sound = require("games.linden.sound").new(mixer)
settings.graphics = nil
settings:apply(client)

-- Exercise the ordinary control and render paths with no physical audio device.
local silence = string.rep("\0", 4096 * 4)
local function audible()
    return mixer:render(4096) ~= silence
end

step()
step()
assert(audible(), "The game started silently")
step({blur = true})
assert(not audible(), "Lost focus with active sound")
step()
assert(audible(), "The island did not resume")
step({key = string.byte("O")})
for _ = 1, 5 do step({key = key.tab}) end
assert(settings.active and settings.page == 6)
step(nil, "ton")
window.resize(560, 420)
step()
step(nil, "ton-klein")
while settings.draft.volume > 1 do step({key = key.left}) end
assert(not audible() and not client.voice.muted)
step({key = key.escape})
assert(not settings.active and audible(), "Cancelling the preview did not restore sound")
client.sound:close()
print("PASS sound | two layouts, focus, live mute, cancel and voice independence")
