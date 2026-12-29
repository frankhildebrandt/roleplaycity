local Rules = require("games.linden.social.phone.rules")
local Batch = {}
Batch.__index = Batch

-- One action works on private copies. Publish presence and deliver events only after the commit.
function Batch.new(phone)
    return setmetatable({phone = phone, archive = phone.archive, changes = {}, events = {}}, Batch)
end

function Batch:after(callback)
    self.events[#self.events+1] = callback
end

function Batch:commit()
    if next(self.changes) and not self.archive:write(self.changes) then return "storage" end
    for key, record in pairs(self.changes) do
        local number = key:match("^phone%-(%d+)$")
        local line = number and self.phone.online[number]
        if line then line.book = record end
    end
    for _, publish in ipairs(self.events) do publish() end
end

function Batch:book(number, edit)
    local key = "phone-" .. number
    if self.changes[key] then return self.changes[key] end
    local book = self.archive:get(key)
    if not Rules.book(book) then return end
    local _, current = self.phone:active(number)
    if current and (current.owner ~= book.owner or current.name ~= book.name) then return end
    if edit then self.changes[key] = book end
    return book
end

local function conversation(a, b)
    if Rules.group(b) then return b end
    if b < a then a, b = b, a end
    return "pair-" .. a .. "-" .. b
end

-- Check live recipients against their last committed address books before publishing a room or post.
local function subscribed(phone, id, members)
    for number, member in pairs(members) do
        local player, book = phone:active(number)
        if player and (book.groups[id] ~= true or book.name ~= member.name) then return false end
    end
    return true
end

function Batch:chat(number, id, edit)
    local key = conversation(number, id)
    if self.changes[key] then return self.changes[key] end
    local chat = self.archive:get(key)
    local group = Rules.group(id)
    if not Rules.chat(chat, group) then return end
    if group then
        if not subscribed(self.phone, id, chat.members) then return end
    elseif not chat.members[number] or not chat.members[id] then
        return
    end
    if edit then self.changes[key] = chat end
    return chat
end

function Batch:start(a, b, chat)
    local key = conversation(a, b)
    local previous, err = self.archive:get(key)
    if err or previous and (type(previous) ~= "table" or previous.closed ~= true) then return false end
    self.changes[key] = chat
    return true
end

function Batch:close(a, b)
    self.changes[conversation(a, b)] = {closed = true}
end

-- Counters and their newly allocated targets are committed together. Never reuse a number.
function Batch:issue(key, first, prefix)
    local counter, err = self.archive:get(key)
    if err then return end
    local last = counter == nil and first or type(counter) == "table" and counter.last
    if type(last) ~= "number" or last < first or last % 1 ~= 0 or last >= Rules.last then return end
    local id = tostring(last+1)
    local previous, problem = self.archive:get(prefix .. id)
    if previous ~= nil or problem then return end
    self.changes[key] = {last = last+1}
    return id
end

-- The archive encodes exact account keys for case-insensitive file systems.
function Batch:lookup(owner)
    local key = "owner-" .. owner
    local record, err = self.archive:get(key)
    if err then return nil, "storage" end
    if record == nil then return nil, nil, key end
    if type(record) ~= "table" or not Rules.number(record.number) then return nil, "storage" end
    return record.number
end

function Batch:register(owner, name, key)
    local number = self:issue("numbers", 4100, "phone-")
    if not number then return end
    self.changes[key] = {number = number}
    self.changes["phone-" .. number] = {owner = owner, name = name, contacts = {}, groups = {}, blocked = {}}
    return number
end

return Batch
