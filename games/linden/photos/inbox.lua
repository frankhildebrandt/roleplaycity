local Wire = require("games.linden.photos.wire")
local Inbox = {}
Inbox.__index = Inbox

local errors = {
    invalid = "Ungültiger Beitrag", unavailable = "Telefon nicht verfügbar", wait = "Bitte kurz warten",
    store = "Speichern oder Laden fehlgeschlagen", denied = "Nur eigene Beiträge sind löschbar",
    full = "Kein freier Platz", gone = "Nicht mehr verfügbar",
}

function Inbox.new()
    return setmetatable({items = {}, follows = {}, mode = "feed", filter = "all", index = 1}, Inbox)
end

function Inbox:notice(text)
    self.message, self.untilTime = text, clock.now() + 3
end

function Inbox:find(id)
    for i, item in ipairs(self.items) do
        if item.id == id then return item, i end
    end
end

function Inbox:load(hud, id)
    local item = self:find(id)
    if not item or not item.photo then return end
    if self.picture and self.picture.id == id then
        self.loading = nil
        return
    end
    if self.loading and self.loading.id == id then return end
    self.loading = {id = id, at = clock.now()}
    hud:send("photos image " .. id)
end

-- A reconnect or a new character can never carry a private album or a draft across accounts.
local function hello(self, value)
    local id, scope = value:match("^(%d+) ([0-9a-f]+)$")
    if not Wire.id(id) or #scope ~= 22 then return end
    if self.key then
        for field in pairs(self) do self[field] = nil end
        for field, initial in pairs(Inbox.new()) do self[field] = initial end
    end
    self.key, self.me, self.fetch = scope .. "-" .. id, tonumber(id), true
    self.opening = clock.now()
end

local function row(self, value)
    local id, author, stamp, photo, likes, liked, count, name, caption =
        value:match("^(%d+) (%d+) (%d+) ([01]) (%d+) ([01]) (%d+) ([^\t]+)\t(.*)$")
    id, author = Wire.id(id), Wire.id(author)
    if not id or not author or not Wire.text(name, 32) or #stamp > 10 or tonumber(likes) > Wire.likes
        or tonumber(count) > Wire.comments or self:find(id) or #self.items >= Wire.posts then return end
    if not (photo == "1" and caption == "") and not Wire.text(caption, Wire.caption) then return end
    table.insert(self.items, 1, {id = id, author = author, stamp = tonumber(stamp), photo = photo == "1",
        likes = tonumber(likes), liked = liked == "1", count = tonumber(count), name = name, caption = caption})
end

local function follow(self, value)
    local id, name = value:match("^(%d+) (.*)$")
    id = Wire.id(id)
    if not id then return end
    if name == "" then self.follows[id] = nil
    elseif Wire.text(name, 32) and Wire.count(self.follows) < Wire.follows then self.follows[id] = name end
end

-- Retain just the selected public picture. A revoked or superseded download loses its partial bytes.
local function part(self, value)
    local id, n, start = value:match("^(%d+) (%d+) ()")
    local parts = self.loading
    if not parts or Wire.id(id) ~= parts.id then return end
    local result = Wire.append(parts, Wire.id(n), value:sub(start), Wire.download)
    if result == true then return end
    self.loading = nil
    if result and self:find(parts.id) then self.picture = {id = parts.id, pixels = result} end
end

local function gone(self, id)
    local _, index = self:find(id)
    if not index then return end
    table.remove(self.items, index)
    if self.picture and self.picture.id == id then
        self.picture = nil
        if self.mode == "enlarge" then self.mode = "feed" end
    end
    if self.loading and self.loading.id == id then self.loading = nil end
    if self.selected == id then self.selected = nil end
    if self.ask == "remove " .. id then self.ask = nil end
    if self.thread and self.thread.id == id then
        self.thread, self.pending, self.draft, self.ask, self.mode = nil, nil, nil, nil, "feed"
    end
end

local function discussion(self, action, value)
    local id, body = value:match("^(%d+) ?(.*)$")
    local item = self:find(Wire.id(id))
    if not item then return end
    if action == "stats" then
        local likes, liked, count = body:match("^(%d+) ([01]) (%d+)$")
        if count and tonumber(likes) <= Wire.likes and tonumber(count) <= Wire.comments then
            item.likes, item.liked, item.count = tonumber(likes), liked == "1", tonumber(count)
        end
        return
    end
    local thread = self.thread
    if not thread or thread.id ~= item.id then return end
    if action == "clear" then thread.notes = {}
    elseif action == "end" then thread.ready = true
    elseif action == "commented" then self.pending, self.draft, thread.scroll = nil, "", 0
    elseif action == "note" and #thread.notes < Wire.comments then
        local number, mine, name, text = body:match("^(%d+) ([01]) ([^\t]+)\t(.+)$")
        if not Wire.id(number) or not Wire.text(name, 32) or not Wire.text(text, Wire.comment) then return end
        local last = thread.notes[#thread.notes]
        if not last or last.id < tonumber(number) then
            thread.notes[#thread.notes+1] = {id = tonumber(number), mine = mine == "1", name = name, text = text}
        end
    elseif action == "erased" then
        for i, note in ipairs(thread.notes) do
            if note.id == Wire.id(body) then table.remove(thread.notes, i) break end
        end
    end
end

function Inbox:receive(payload)
    if #payload > Wire.download + 32 then return end
    local action, value = payload:match("^(%a+) ?(.*)$")
    if action == "error" then
        local request, reason = value:match("^(%a+) (%a+)$")
        if request == "image" then self.loading = nil end
        if request == "open" then self.opening, self.failed = nil, true end
        if request == "notes" and self.thread and not self.thread.ready then
            self.thread, self.draft, self.mode = nil, nil, "feed"
        end
        if request == self.pending then self.pending = nil end
        self:notice(errors[reason] or "Nicht verfügbar")
    elseif action == "hello" then hello(self, value)
    elseif not self.me then return
    elseif action == "ready" then self.ready, self.opening, self.failed = true, nil, nil
    elseif action == "row" then row(self, value)
    elseif action == "follow" then follow(self, value)
    elseif action == "part" then part(self, value)
    elseif action == "gone" then gone(self, Wire.id(value))
    elseif action == "published" then
        local id = Wire.id(value)
        if not self:find(id) or self.pending ~= "publish" and self.pending ~= "post" then return end
        if self.attachment then self.picture = {id = id, pixels = self.attachment.pixels} end
        self.mode, self.selected, self.filter = "feed", id, "all"
        self.pending, self.draft, self.attachment = nil, nil, nil
        self:notice("Auf Inselgram veröffentlicht")
    else discussion(self, action, value) end
end

return Inbox
