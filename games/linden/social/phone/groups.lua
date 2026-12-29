local Rules = require("games.linden.social.phone.rules")
local History = require("games.linden.social.phone.history")
local Groups = {}

-- Names are visible to members only. Only the inviter sees which of their own contacts are pending.
local function roster(phone, player, id, chat, event, book)
    local names = {}
    for number, member in pairs(chat.members) do
        if number ~= player.number then names[#names+1] = member.name end
    end
    table.sort(names)
    table.insert(names, 1, chat.members[player.number].name)
    table.insert(names, 1, chat.title)
    phone.send(player.id, ("room %s %s %s"):format(id, event, table.concat(names, "\n")))
    if not book then return end
    for number in pairs(book.contacts) do
        if chat.members[number] then phone.send(player.id, "inroom " .. id .. " " .. number) end
        if chat.invited[number] == player.number then phone.send(player.id, "outgoing " .. id .. " " .. number) end
    end
end

local function refresh(batch, id, chat, joined)
    batch:after(function()
        for number in pairs(chat.members) do
            local player = batch.phone:active(number)
            if player then
                local event = number == joined and "joined" or "update"
                roster(batch.phone, player, id, chat, event, batch:book(number))
            end
        end
    end)
end

local function offer(phone, player, id, chat, event)
    local sender = chat.members[chat.invited[player.number]]
    phone.send(player.id, ("invitation %s %s %s\n%s"):format(id, event, chat.title, sender.name))
end

function Groups.restore(phone, player, id, chat, book)
    if chat.invited[player.number] then return offer(phone, player, id, chat, "saved") end
    roster(phone, player, id, chat, "saved", book)
    History.restore(phone, player, id, chat)
end

function Groups.create(batch, player, title)
    if not Rules.name(title) then return "invalid" end
    local book = batch:book(player.number, true)
    if not book then return "storage" end
    if Rules.count(book.groups) >= Rules.groups then return "full" end
    local serial = batch:issue("groups", 0, "g")
    if not serial then return "storage" end
    local id = "g" .. serial
    local chat = History.new(player.number, book.name, title)
    book.groups[id], batch.changes[id] = true, chat
    if batch:commit() then return "storage" end
    roster(batch.phone, player, id, chat, "created", book)
end

function Groups.invite(batch, player, id, number)
    local sender = player.number
    local own = batch:book(sender)
    if not own then return "storage" end
    if own.groups[id] ~= true or not own.contacts[number] or own.blocked[number] then return "member" end
    local target, chat = batch:book(number, true), batch:chat(sender, id, true)
    if not target or not target.contacts[sender] or target.blocked[sender]
        or not chat or not chat.members[sender] then return "storage" end
    if chat.members[number] then
        batch.phone.send(player.id, "inroom " .. id .. " " .. number)
        return "already"
    end
    if target.groups[id] or chat.invited[number] then return "pending" end
    if Rules.count(target.groups) >= Rules.groups
        or Rules.count(chat.members) + Rules.count(chat.invited) >= Rules.members then return "full" end
    target.groups[id], chat.invited[number] = sender, sender
    if batch:commit() then return "storage" end
    local peer = batch.phone:active(number)
    if peer then offer(batch.phone, peer, id, chat, "new") end
    batch.phone.send(player.id, "outgoing " .. id .. " " .. number)
    batch.phone.send(player.id, "sent " .. id)
end

function Groups.accept(batch, player, id)
    local number = player.number
    local book = batch:book(number, true)
    if not book then return "storage" end
    local sender = book.groups[id]
    if not sender or sender == true or not book.contacts[sender] or book.blocked[sender] then return "member" end
    local peer = batch:book(sender)
    if not peer or not peer.contacts[number] or peer.blocked[number] or peer.groups[id] ~= true then return "storage" end
    local chat = batch:chat(number, id, true)
    if not chat or chat.invited[number] ~= sender then return "storage" end
    book.groups[id], chat.invited[number] = true, nil
    History.add(chat, number, book.name)
    refresh(batch, id, chat, number)
    return batch:commit()
end

local function drop(batch, book, number, id)
    book.groups[id] = nil
    batch:after(function()
        local player = batch.phone:active(number)
        if not player then return end
        player.backlog[id] = nil
        batch.phone.send(player.id, "left " .. id)
    end)
end

-- Leaving also withdraws outstanding invitations from that member, including offline ones.
function Groups.remove(batch, book, number, id)
    local chat = batch:chat(number, id, true)
    if not chat then return "storage" end
    if book.groups[id] == true and chat.members[number] then
        chat.members[number] = nil
        for target, sender in pairs(chat.invited) do
            if sender == number then
                local other = batch:book(target, true)
                if not other or other.groups[id] ~= number then return "storage" end
                drop(batch, other, target, id)
                chat.invited[target] = nil
            end
        end
    elseif chat.invited[number] and chat.invited[number] == book.groups[id] then
        chat.invited[number] = nil
    else
        return "storage"
    end
    drop(batch, book, number, id)
    if next(chat.members) then refresh(batch, id, chat) else batch:close(number, id) end
end

function Groups.leave(batch, player, id, decline, target)
    if target then
        local own = batch:book(player.number)
        if not own then return "storage" end
        if own.groups[id] ~= true or not own.contacts[target] then return "member" end
    end
    local number = target or player.number
    local book = batch:book(number, true)
    if not book then return "storage" end
    local state = book.groups[id]
    if decline then
        if not Rules.number(state) or target and state ~= player.number then return "member" end
    elseif state ~= true then
        return "member"
    end
    return Groups.remove(batch, book, number, id) or batch:commit()
end

return Groups
