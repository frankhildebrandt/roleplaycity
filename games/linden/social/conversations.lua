local Rules = require("games.linden.social.phone.rules")
local Text = require("games.linden.social.text")
local Messages = {}

function Messages.owner(self, detail)
    if Rules.name(detail) then self.ownerName = detail end
end

function Messages.buddy(self, detail)
    local number, slot, name = detail:match("^(%d+) (%d+) (.+)$")
    if not Rules.number(number) or not Rules.name(name) or tonumber(slot) > 128 then return end
    local contact = self.contacts[number]
    if not contact then
        if #self.order >= Rules.contacts then return end
        contact = {number = number, name = name, history = {}, unread = 0, saved = true}
        self.contacts[number] = contact
        self:recent(contact)
    end
    contact.slot = tonumber(slot) > 0 and tonumber(slot) or nil
end

local function remove(list, item)
    for i, peer in ipairs(list) do
        if peer == item then table.remove(list, i) return end
    end
end

function Messages.drop(self, number)
    remove(self.order, self.contacts[number])
    self.contacts[number] = nil
    for _, room in ipairs(self.rooms) do
        if room.known then room.known[number], room.outgoing[number] = nil, nil end
    end
    if self.alert and self.alert.number == number then self.alert = nil end
end

function Messages.blocked(self, detail)
    local number, name = detail:match("^(%d+) (.+)$")
    if Rules.number(number) and Rules.name(name) and Rules.count(self.blocked) < Rules.contacts then
        self.blocked[number] = name
    end
end

function Messages.unblocked(self, number)
    self.blocked[number] = nil
end

function Messages.invitation(self, detail)
    local id, event, title, sender = detail:match("^(g%d+) (%a+) ([^\n]+)\n(.+)$")
    if not Rules.group(id) or self.groups[id] or #self.rooms >= Rules.groups then return end
    if not Rules.name(title) or not Rules.name(sender) then return end
    local room = {group = true, number = id, name = title, inviter = sender, unread = 1}
    self.groups[id] = room
    self:recent(room)
    if event == "new" then self:notify(title, "Einladung von " .. sender, "invitation", id) end
end

-- A roster change must preserve the open conversation, draft and unread count.
function Messages.room(self, detail)
    local id, event, title, names = detail:match("^(g%d+) (%a+) ([^\n]+)\n(.+)$")
    if not Rules.group(id) or not Rules.name(title) or not self.groups[id] and #self.rooms >= Rules.groups then return end
    local members = {}
    for name in (names .. "\n"):gmatch("([^\n]*)\n") do
        if not Rules.name(name) or #members == Rules.members then return end
        members[#members+1] = name
    end
    local room = self.groups[id]
    if not room or room.inviter then
        remove(self.rooms, room)
        room = {group = true, saved = true, number = id, name = title, unread = 0, history = {}}
        self.groups[id] = room
        self:recent(room)
    end
    room.members, room.outgoing, room.known = members, {}, {}
    room.memberLabel = #members == 1 and "1 Mitglied" or #members .. " Mitglieder"
    if event == "created" then self.groupDraft, self.creating = nil, nil end
    if event == "created" or event == "joined" then self.openRoom = id end
end

function Messages.inroom(self, detail)
    local id, number = detail:match("^(g%d+) (%d+)$")
    local room = self.groups[id]
    if room and room.known and self.contacts[number] then room.known[number] = true end
end

function Messages.outgoing(self, detail)
    local id, number = detail:match("^(g%d+) (%d+)$")
    local room = self.groups[id]
    if room and room.outgoing and self.contacts[number] then room.outgoing[number] = true end
end

function Messages.sent(self, id)
    local room = self.groups[id]
    if room then self:notify(room.name, "Einladung verschickt", "thread", id) end
end

function Messages.left(self, id)
    remove(self.rooms, self.groups[id])
    self.groups[id] = nil
    if self.alert and self.alert.number == id then self.alert = nil end
end

local function decode(thread, body)
    local time, name, text = body:match("^(%d%d:%d%d) ([^\n]+)\n(.+)$")
    if not time or not Text.valid(text) then return end
    local me = name == "-"
    if not me and (not Rules.name(name) or not thread.group and name ~= thread.name) then return end
    return {text = text, time = time, me = me, author = thread.group and not me and name or nil}
end

function Messages.entry(self, detail)
    local id, count, body = detail:match("^(g?%d+) (%d+) (.+)$")
    local thread = self:thread(id)
    if not thread or not Rules.number(count) or tonumber(count) <= (thread.latest or 0) then return end
    local entry = decode(thread, body)
    if not entry then return end
    thread.latest = tonumber(count)
    if entry.me and thread.pending == entry.text then thread.pending, thread.draft = nil, "" end
    self:post(thread, entry)
end

function Messages.recent(self, detail)
    local id, count, unread, body = detail:match("^(g?%d+) (%d+) (%d+) (.+)$")
    local thread = self:thread(id)
    if not thread or thread.latest or not Rules.number(count) or tonumber(unread) > Rules.history then return end
    local entry = decode(thread, body)
    if not entry then return end
    thread.latest, thread.unread, thread.history[1] = tonumber(count), tonumber(unread), entry
    self:recent(thread)
end

function Messages.older(self, detail)
    local id, body = detail:match("^(g?%d+) (.+)$")
    local thread = self:thread(id)
    if not thread or not thread.latest or #thread.history >= Rules.history then return end
    local entry = decode(thread, body)
    if entry then table.insert(thread.history, 1, entry) end
end

return function(self, action, detail)
    local receive = Messages[action]
    if receive then receive(self, detail) end
end
