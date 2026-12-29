local Text = require("games.linden.social.text")
local Rules = {contacts = 32, groups = 8, members = 12, title = 32, history = 64, last = 999999999}

function Rules.count(items)
    local n = 0
    for _ in pairs(items) do n = n + 1 end
    return n
end

function Rules.number(value)
    return type(value) == "string" and #value <= 9 and value:match("^[1-9]%d*$") ~= nil
end

function Rules.group(value)
    return type(value) == "string" and value:sub(1,1) == "g" and Rules.number(value:sub(2))
end

function Rules.name(value)
    return type(value) == "string" and #value <= 64 and Text.valid(value) and Text.length(value) <= Rules.title
end

local function integer(value, limit)
    return type(value) == "number" and value >= 0 and value <= limit and value % 1 == 0
end

local function map(items, limit, check)
    if type(items) ~= "table" or Rules.count(items) > limit then return false end
    for k, v in pairs(items) do
        if not check(k, v) then return false end
    end
    return true
end

-- Reject malformed records before any action can publish a replacement.
function Rules.book(book)
    return type(book) == "table" and type(book.owner) == "string" and Rules.name(book.name)
        and map(book.contacts, Rules.contacts, function(n, v) return Rules.number(n) and v == true end)
        and map(book.blocked, Rules.contacts, function(n, v) return Rules.number(n) and Rules.name(v) end)
        and map(book.groups, Rules.groups, function(g, v) return Rules.group(g) and (v == true or Rules.number(v)) end)
end

function Rules.chat(chat, group)
    if type(chat) ~= "table" or not integer(chat.count, Rules.last) or type(chat.updated) ~= "number" then return false end
    local function member(n, info)
        return Rules.number(n) and type(info) == "table" and Rules.name(info.name)
            and integer(info.seen, chat.count) and integer(info.since, info.seen)
    end
    if not map(chat.members, Rules.members, member) then return false end
    if group then
        local function pending(n, sender)
            return Rules.number(n) and not chat.members[n] and chat.members[sender]
        end
        local size = Rules.count(chat.members)
        if size == 0 or not Rules.name(chat.title) or not map(chat.invited, Rules.members-size, pending) then return false end
    elseif chat.title or chat.invited or Rules.count(chat.members) ~= 2 then
        return false
    end
    local length = math.min(chat.count, Rules.history)
    if type(chat.posts) ~= "table" or Rules.count(chat.posts) ~= length then return false end
    for i = 1, length do
        local post = chat.posts[i]
        if type(post) ~= "table" or not Rules.number(post.from) or not Rules.name(post.name)
            or not group and (not chat.members[post.from] or chat.members[post.from].name ~= post.name)
            or type(post.time) ~= "string" or not post.time:match("^%d%d:%d%d$")
            or type(post.text) ~= "string" or not Text.valid(post.text) then return false end
    end
    return true
end

return Rules
