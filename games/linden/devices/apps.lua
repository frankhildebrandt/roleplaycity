local People = require("games.linden.devices.people")
local Settings = require("games.linden.devices.settings")

-- The order on each device is independent. Extra apps create another page automatically.
return {
    phone = {"contacts", "messages", "photos", "map", "audio"},
    tablet = {"map", "messages", "contacts", "housing", "business", "photos", "editor", "help", "audio"},
    screens = {
        photos = require("games.linden.photos.app"),
        contacts = {title = "Kontakte", color = 0x207c76, draw = People.draw},
        messages = {title = "Nachrichten", color = 0x24649b, draw = People.draw},
        map = {title = "Karte", color = 0xc76843},
        audio = {title = "Ton und Hinweise", label = "Ton", color = 0x76629b, draw = Settings.audio},
        editor = {title = "Charakter", color = 0x4768a9},
        help = {title = "Handbuch", color = 0x976748, draw = Settings.help},
        business = require("games.linden.business.app"),
        housing = require("games.linden.housing.app"),
        near = {title = "In deiner Nähe", draw = People.draw},
    },
}
