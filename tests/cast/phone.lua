local Protocol = require("engine.protocol")
local Scene = require("tests.cast.scene")
-- Every figure has a phone profile, messages and a mail address of its own, and nothing others receive tells that two of
-- them belong to the same account.
local s = Scene.new()
local seen = {}
local peer = s:player(2).number

local function told(id)
    for _, entry in ipairs(s.f.sent) do
        if entry[1] == id then seen[#seen + 1] = entry[2] end
    end
end

-- The pause between two mails or changes of the profile has passed.
local function send(id, request)
    s.sim.tick = s.sim.tick + 20 * 60
    s:ask(id, request)
    told(2)
end

local function texts(id, number)
    local list, contact = {}, s:inbox(id).contacts[number]
    for i, entry in ipairs(contact and contact.history or {}) do list[i] = entry.text end
    return table.concat(list, "|")
end

local function subjects(id)
    s:ask(id, "mail list in")
    local list = {}
    for i, mail in ipairs(s:inbox(id).mail.answers["list in"]) do list[i] = mail.subject end
    return table.concat(list, "|")
end

local first = s:player(1).number
send(1, "profile Käpten")
send(1, "mail claim kutter")
send(1, ("text %s Moin"):format(peer))
send(2, "mail claim gewitter")

-- The other figure starts with an empty phone and the name from its own papers.
local second = s:create("Mila Sand", 41).number
told(2)
assert(second ~= first and s:inbox(1).number == second and s:inbox(1).profile == "Mila Sand")
assert(s:inbox(1).mail.address == false and not s:inbox(1).contacts[peer])
send(1, "mail claim kutter")
assert(s:inbox(1).mail.address == false)
send(1, "mail claim moewe")
send(1, ("text %s Ahoi"):format(peer))
send(1, "mail send gewitter\tGruß\nVon Mila")
assert(texts(2, first) == "Moin" and texts(2, second) == "Ahoi" and subjects(2) == "Gruß")

-- What reaches the absent figure waits for it and stays off the phone of the present one.
send(2, ("text %s Bist du da?"):format(first))
send(2, "mail send kutter\tFrage\nFür den Käpten")
assert(texts(1, peer) == "Ahoi" and subjects(1) == "")
assert(s:figure("play 1") == nil)
told(2)
local phone = s:inbox(1)
assert(phone.number == first and phone.profile == "Käpten" and phone.mail.address == "kutter")
assert(phone.contacts[peer].unread == 1 and texts(1, peer) == "Bist du da?" and subjects(1) == "Frage")
assert(s:figure("play 2") == nil)
assert(s:inbox(1).profile == "Mila Sand" and s:inbox(1).mail.address == "moewe" and texts(1, peer) == "Ahoi")

-- A guest role keeps its conversations to itself, and the own phone comes back unchanged.
s:grant(1, {team = true, gamemaster = true})
s:direct(("run role 52 %s Jonte Ahlers"):format(s:player(2).state.look), "started")
local third = s:player(1).number
send(2, ("text %s Herr Ahlers?"):format(third))
assert(third ~= second and texts(1, peer) == "Herr Ahlers?" and s:inbox(1).mail.address == false)
s:direct("stop role", "ended")
assert(s:inbox(1).number == second and texts(1, peer) == "Ahoi" and s:inbox(1).mail.address == "moewe")
told(2)

-- Neither the account nor the key of a figure reaches another player.
seen[#seen + 1] = Protocol.snapshot(s.sim, s:player(2))
local data = table.concat(seen, "\n")
assert(data:find(" Figur%-%d+ ") and not data:find("neben-", 1, true) and not data:find("gast-", 1, true))
for _, name in ipairs({s:player(1).account, s:player(1).name}) do
    for line in data:gmatch("[^\n]+") do assert(not line:find(name, 1, true), line) end
end
