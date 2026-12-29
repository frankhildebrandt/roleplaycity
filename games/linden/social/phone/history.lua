local Rules = require("games.linden.social.phone.rules")
local History = {}

-- A new membership starts at the end of the log, including after leaving and rejoining.
function History.add(chat, number, name)
    chat.members[number] = {name = name, since = chat.count, seen = chat.count}
end

function History.new(number, name, title)
    local chat = {count = 0, updated = clock.unix(), members = {}, posts = {}, title = title, invited = title and {}}
    History.add(chat, number, name)
    return chat
end

local function time(sim)
    local sky = sim.environment
    if not sky then return os.date("%H:%M") end
    local stamp = sky.calendar:read(clock.now() - sky.origin, clock.unix())
    return os.date("!%H:%M", math.floor(stamp))
end

-- Phone numbers identify direct conversations only. A group receives just the author's role name.
local function body(number, post)
    local author = number == post.from and "-" or post.name
    return post.time .. " " .. author .. "\n" .. post.text
end

-- Send the latest post and unread count immediately. Older entries never trigger notifications.
function History.restore(phone, player, id, chat)
    local member, posts = chat.members[player.number], chat.posts
    local visible = math.min(#posts, chat.count - member.since)
    if visible == 0 then return end
    local unread = 0
    for i = #posts, #posts - math.min(visible, chat.count-member.seen)+1, -1 do
        if posts[i].from ~= player.number then unread = unread + 1 end
    end
    phone.send(player.id, ("recent %s %d %d %s"):format(id, chat.count, unread, body(player.number, posts[#posts])))
    if visible > 1 then
        player.backlog[id] = {posts = posts, index = #posts-1, first = #posts-visible+1}
    end
end

-- Bound catch-up traffic on the reliable channel, even with a full address book.
function History.step(phone, player, budget)
    for _ = 1, budget do
        local id, row = next(player.backlog)
        if not id then return end
        phone.send(player.id, "older " .. id .. " " .. body(player.number, row.posts[row.index]))
        row.index = row.index-1
        if row.index < row.first then player.backlog[id] = nil end
    end
end

local function dialog(batch, number, id)
    local own = batch:book(number)
    if not own then return nil, "storage" end
    if Rules.group(id) then
        if own.groups[id] ~= true then return nil, "member" end
    else
        if not own.contacts[id] or own.blocked[id] then return nil, "offline" end
        local peer = batch:book(id)
        if not peer or not peer.contacts[number] or peer.blocked[number] then return nil, "storage" end
    end
    local chat = batch:chat(number, id, true)
    if not chat or not chat.members[number] or chat.members[number].name ~= own.name then return nil, "storage" end
    return chat
end

function History.read(batch, player, id, count)
    local chat, err = dialog(batch, player.number, id)
    if err then return err end
    local member = chat.members[player.number]
    if count <= member.seen or count > chat.count then return end
    member.seen = count
    return batch:commit()
end

function History.send(batch, player, id, text)
    local number, phone = player.number, batch.phone
    local chat, err = dialog(batch, number, id)
    if err then return err end
    if chat.count == Rules.last then return "full" end
    local post = {from = number, name = player.characterName, text = text, time = time(phone.sim)}
    local posts = chat.posts
    if #posts == Rules.history then table.remove(posts, 1) end
    chat.count, chat.updated, posts[#posts+1] = chat.count+1, clock.unix(), post
    if batch:commit() then return "storage" end
    for recipient in pairs(chat.members) do
        local peer = phone:active(recipient)
        if peer then
            local thread = chat.title and id or recipient == number and id or number
            phone.send(peer.id, ("entry %s %d %s"):format(thread, chat.count, body(recipient, post)))
        end
    end
end

return History
