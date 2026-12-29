local Furniture = require("games.linden.housing.furniture")
local Money = require("games.linden.economy.money")
local Homes = require("games.linden.housing.homes")
local notices = require("games.linden.housing.notices")
local Text = require("games.linden.social.text")
local Inbox = {}
Inbox.__index = Inbox
local roles = {free = true, occupied = true, owner = true, key = true, guest = true}
local payments = {rented = true, extended = true, bought = true, sold = true}
local alerts = {rang = true, admitted = true, refused = true, silent = true, expired = true,
    ended = true, received = true, lost = true}

function Inbox.new()
    return setmetatable({homes = {}, dirty = true}, Inbox)
end

local function number(value)
    if value and #value <= 12 and tostring(tonumber(value)) == value then return tonumber(value) end
end

-- A state replaces the entire public snapshot. The following private key list is for the tenant only.
local function receiveState(self, flat, payload)
    local rev, role, term, code = payload:match("^(%d+) (%a+) (p?%d+) ([%a,%-]+)$")
    if not rev then return end
    local paid = Money.read(term:match("^p(%d+)$"))
    local revision, expires = number(rev), paid and 0 or number(term)
    local old = self.homes[flat.id]
    if not revision or not roles[role] or not expires or old and old.revision > revision
        or (role == "owner") ~= (expires > 0 or paid ~= nil) then return end
    local items, count = {}, 0
    for piece in (code .. ","):gmatch("([^,]*),") do
        count = count+1
        if piece ~= "-" then
            if not Furniture.byId[piece] or role == "free" then return end
            items[count] = piece
        end
    end
    if count ~= #flat.slots then return end
    self.homes[flat.id] = {
        role = role, revision = revision, expires = expires, paid = paid, items = items, keys = {},
        rings = old and role == "owner" and old.rings or {},
    }
    self.dirty = true
end

local function notice(self, flat, text, notify)
    self.notice = {id = flat.id, text = text, at = clock.now()}
    if notify then self.alert = {title = flat.title, detail = text} end
end

function Inbox:receive(data)
    if type(data) ~= "string" or #data > 420 then return end
    if data == "unavailable" then
        self.unavailable, self.homes, self.dirty, self.page = true, {}, true, nil
        return
    end
    local verb, id, payload = data:match("^(%a+) ([%w_]+) (.+)$")
    local flat, home = Homes.byId[id], self.homes[id]
    if not flat or self.unavailable then return end
    if verb == "state" then return receiveState(self, flat, payload) end
    if not home then return end
    if verb == "note" and notices[payload] then
        if payments[payload] then self.payment = true end
        return notice(self, flat, notices[payload], alerts[payload])
    end
    if home.role ~= "owner" then return end
    if verb == "gone" then
        for i, ring in ipairs(home.rings) do
            if ring.ticket == payload then table.remove(home.rings, i) return end
        end
    end
    if verb ~= "ring" and verb ~= "key" then return end
    local ticket, name = payload:match("^(%d+) (.+)$")
    if not number(ticket) or ticket == "0" or #name > 64 or not Text.valid(name) then return end
    local list = verb == "ring" and home.rings or home.keys
    if #list >= (verb == "ring" and 128 or Homes.keyLimit) then return end
    for _, item in ipairs(list) do if item.ticket == ticket then return end end
    list[#list+1] = {ticket = ticket, name = name}
    if verb == "key" then table.sort(list, function(a, b) return tonumber(a.ticket) < tonumber(b.ticket) end) end
    if verb == "ring" then notice(self, flat, name .. " klingelt.", true) end
end

-- Reconnecting reuses the scene. Clear the previous world's choices even on a failed archive read.
function Inbox:sync(world, inbox, app)
    if self.payment then
        inbox.credit, self.payment = {kind = "housing"}, nil
    end
    if app ~= "housing" then self.page = nil end
    if world and world.dynamic and (self.dirty or self.applied ~= world.dynamic) then
        for _, flat in ipairs(Homes) do
            local home = self.homes[flat.id]
            Furniture.apply(world, flat, home and home.items or {})
        end
        self.dirty, self.applied = nil, world.dynamic
    end
    if self.alert and app ~= "housing" then
        inbox:notify(self.alert.title, self.alert.detail, "housing")
        inbox.alert.icon = "housing"
    end
    self.alert = nil
end

return Inbox
