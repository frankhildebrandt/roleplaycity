local Bank = require("games.linden.devices.bank")
local Board = require("games.linden.devices.board")
local Package = require("games.linden.packages.menu")
local People = require("games.linden.devices.people")
local Settings = require("games.linden.devices.settings")

-- The first apps of each device fill the dock below the clock, four on the phone and six on the tablet. All others go to
-- the following pages. A screen draws itself and may also offer:
--   open(view, hud, from)   when it appears            leave(hud)          when it disappears
--   press(action, view, hud) for its "@" buttons        launch(view, hud)   instead of appearing
--   field(hud, view)        the text field in use      submit(view, hud)   for Enter in that field
--   type(hud)               its own keyboard input     back(hud, view)     the screen behind it
--   badge(inbox)            the number on its icon     available(view)     whether it is there at all
--   next(view, hud)         for Tab between fields
-- A screen that names a device only appears on that one.
-- Services carry the name and the colours of their company, `kind` says below it what they do.
local Apps = {
    dock = {phone = 4, tablet = 6},
    phone = {"calls", "messages", "contacts", "map", "mail", "airshare", "bank", "cars", "camera", "clock", "weather", "news", "ads", "rescue", "notes",
             "calculator", "homes", "audio", "look"},
    tablet = {"map", "messages", "contacts", "editor", "files", "tuning", "jobs", "audio", "help",
              "mail", "airshare", "bank", "cars", "homes", "camera", "clock", "weather", "news", "ads", "rescue", "notes", "calculator", "look"},
    screens = {
        calls = require("games.linden.devices.calls"),
        contacts = {title = "Kontakte", color = 0x6d5788, draw = People.draw},
        messages = {title = "Nachrichten", color = 0x3a5a96, draw = People.draw,
                    badge = function(inbox) return inbox:unread() end},
        map = {title = "Karte", color = 0xb5622e, device = "tablet"},
        bank = Bank,
        cars = require("games.linden.devices.cars"),
        homes = require("games.linden.devices.homes"),
        camera = require("games.linden.devices.camera"),
        clock = require("games.linden.devices.clock"),
        weather = require("games.linden.devices.weather"),
        news = Board.screen("news", {
            title = "Rooftalk", kind = "Neuigkeiten", icon = "rooftalk", color = 0x3d2c5e, ink = 0xffb454, likes = true,
            action = "Etwas schreiben",
            hint = "Was gibt es Neues?", note = "Alle in der Stadt und auf der Insel lesen mit.",
            empty = "Noch ist es still", invite = "Schreib den ersten Beitrag.",
        }),
        ads = Board.screen("ads", {
            title = "Ledger", kind = "Kleinanzeigen", icon = "ledger", color = 0x462e32, ink = 0xe7d8b8, action = "Anzeige aufgeben",
            hint = "Was suchst oder bietest du?", note = "Mit deiner Nummer, für 14 Tage.",
            empty = "Keine Anzeigen", invite = "Gib die erste auf.",
        }),
        rescue = require("games.linden.devices.rescue"),
        files = require("games.linden.devices.files"),
        tuning = require("games.linden.devices.tuning"),
        jobs = require("games.linden.devices.jobs"),
        notes = require("games.linden.devices.notes"),
        calculator = require("games.linden.devices.calculator"),
        look = require("games.linden.devices.look"),
        audio = {title = "Ton und Hinweise", label = "Ton", color = 0x6f5f91, draw = Settings.audio},
        editor = {title = "Charakter", color = 0x4768a9},
        help = {title = "Handbuch", color = 0x976748, device = "tablet", draw = Settings.help},
        contact = require("games.linden.devices.contact"),
        notices = require("games.linden.devices.notices"),
        announcement = require("games.linden.devices.announcement"),
        mail = require("games.linden.devices.mail"),
        airshare = require("games.linden.devices.airshare"),
        profile = require("games.linden.devices.profile"),
        package = {title = "Vor Ort", draw = Package.draw},
        commands = {title = "Kurzbefehle", draw = Package.commands},
    },
}

-- Whether this player may use a screen now. Most are always there.
function Apps.available(name, view)
    local screen = Apps.screens[name]
    return not screen or not screen.available or screen.available(view)
end

return Apps
