-- check3d charaktertod. The decision, the end of a figure, the tab of the project leadership and the files of the dead in
-- both window sizes. The pictures go to build/charaktertod.
local test = require("tests.device_client")
local Admin = require("games.linden.admin.menu")
local Scenes = require("tests.render_scenes")
local client, me, step = test.client, test.me, test.step
local hud, inbox, service = client.hud, client.session.inbox, client.world.exchange
local folder, size = "charaktertod/", nil
os.ensureDirectory("build/charaktertod")

-- The pauses of the dialogs and the search pass without waiting.
local now, real = clock.now(), clock.now
clock.now = function() return now end

-- Every picture is one frame later, so that the figure has time to fall.
local render, frames = client.render, 0
function client:render(_, picture)
    frames = frames + 1
    return render(self, 100 + frames / 60, picture)
end

local function wait(seconds)
    now = now + seconds
    step()
end

local function capture(name, options) step(options, folder .. name .. "-" .. size) end
local function press(code) step({key = code}) end
local function click(area) step({x = area.cx, y = area.cy}) end
local function layout() return require("games.linden.ui.panel").layout(#require("games.linden.admin.catalog").tabs, 6) end

local function type(text)
    local chars = {}
    for letter in text:gmatch("[%z\1-\127\194-\195][\128-\191]*") do
        local first, second = letter:byte(1, 2)
        chars[#chars + 1] = second and (first - 192) * 64 + second - 128 or first
    end
    step({chars = chars})
end

-- Some figures, one under the flag and one dead.
local people = {{"Ida", "Ida Lorenzen"}, {"Jan", "Jan Petersen"}, {"Kim", "Kim Matthiesen"}, {"Ben", "Ben Ahlers"}, {"Ole", "Ole Carstensen"}}
for _, names in ipairs(people) do
    service.directory:claim({name = names[1], characterName = names[2], state = {}})
end
local register = service.fates.register
local function note(account, name, deed, reason)
    register:note({figure = account .. ":0", person = name, deed = deed, cause = deed == "died" and "wound" or "", reason = reason or "",
        author = deed == "died" and name or "Ada Behrens", account = deed == "died" and account or "Ada"})
end
note("Jan", "Jan Petersen", "flagged", "Mit dem Spieler vereinbart: Die Figur verlässt die Hafenbande nur über einen Showdown.")
note("Ida", "Ida Lorenzen", "flagged", "Wunsch der Spielerin")
note("Ida", "Ida Lorenzen", "lifted", "Die Geschichte ging anders aus.")
note("Ole", "Ole Carstensen", "flagged", "Bekam im Dezember die dritte Verwarnung wegen Überfällen ohne Rollenspiel. Die Projektleitung hat "
    .. "am 30.12. beschlossen, dass jetzt der Tod droht, Frist 4 Wochen.")
note("Ben", "Ben Ahlers", "flagged", "Mit dem Spieler vereinbart")
note("Ben", "Ben Ahlers", "died")
service.directory.figures["Ben:0"].dead = register:death("Ben:0")
me.teamRoles = {leadership = true}

local function ground()
    me.state.ragdoll = true
    inbox:receive("econ sleep 600 120")
    for _ = 1, 150 do step() end
    capture("bewusstlos")
    press(string.byte("X"))
    capture("frage-gesperrt")
    now = now + 2
    capture("frage")
    press(key.down)
    capture("frage-sterben")
    inbox:receive("fate failed")
    now = now + 2
    capture("frage-fehlgeschlagen")
    press(key.escape)
    inbox:receive("econ sleep 437 doomed")
    capture("frist")
    press(string.byte("X"))
    now = now + 2
    capture("frage-mit-frist")
    inbox:receive("fate dead")
    capture("verstorben-gesperrt")
    now = now + 4
    capture("verstorben")
    inbox.dead = nil
    inbox:receive("econ wake")
    inbox.warning, me.state.ragdoll = nil, nil
    for _ = 1, 90 do step() end
end

local function admin()
    inbox:receive("admin updated 0 off 0 0 12500 2027.01.7")
    hud.device, hud.app = "admin", "admin"
    hud.admin = Admin.new(hud, client.style.view(client))
    hud.admin.pending = nil
    hud.admin:select(6)
    step()
    capture("admin-liste")
    type("en")
    capture("admin-suche")
    wait(0.5)
    capture("admin-suche-ergebnis")
    press(key.enter)
    capture("admin-figur-flag")
    press(key.escape)
    step()
    for _ = 1, 3 do press(key.down) end
    press(key.enter)
    capture("admin-figur")
    press(key.enter)
    capture("admin-ohne-begruendung")
    type("Die Spielerin möchte, dass ihre Figur nach dem Überfall wirklich sterben kann.")
    capture("admin-begruendung")
    press(key.enter)
    capture("admin-bestaetigung")
    press(key.escape)
    press(key.escape)
    for _ = 1, 2 do press(key.backspace) end
    type("ben")
    wait(0.5)
    press(key.enter)
    capture("admin-verstorben")
    press(key.escape)
    click(layout().rows[6])
    capture("admin-protokoll")
    press(key.down)
    press(key.down)
    capture("admin-protokoll-begruendung")
    press(key.f5)
    assert(not hud.admin)
end

-- The tablet asks at most twice a second.
local function settle()
    for _ = 1, 3 do wait(0.6) end
end

-- The police reads about the dead.
local function files()
    test.shift(me, 5)
    service.records.units:update()
    press(string.byte("T"))
    test.button("files")
    settle()
    test.button("@go 3")
    settle()
    capture("akten-personen")
    test.button("@person " .. service.directory.figures["Ben:0"].number)
    settle()
    capture("akten-person")
    press(key.escape)
    test.shift(me)
    service.records.units:update()
    step()
end

client.world.environment = Scenes.climate(client.game, {sky = "sun", hour = 13, x = me.x, z = me.z})
for width, height in pairs({[1280] = 800, [560] = 420}) do
    window.resize(width, height)
    size = width
    ground()
    admin()
    files()
end
clock.now = real
print("PASS charaktertod")
