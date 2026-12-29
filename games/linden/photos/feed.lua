local Store = require("games.linden.photos.store")
local Wire = require("games.linden.photos.wire")
local Feed = {}
Feed.__index = Feed

function Feed.new(sim)
    return setmetatable({store = Store.new(sim), viewers = {}, sim = sim}, Feed)
end

local function row(peer, entry)
    peer.send(("row %d %d %d %d %d %d %d %s\t%s"):format(entry.id, entry.author, entry.stamp,
        entry.photo and 1 or 0, Wire.count(entry.likes), entry.likes[peer.account.id] and 1 or 0,
        #entry.comments, entry.name, entry.caption))
end

local function note(peer, id, comment)
    peer.send(("note %d %d %d %s\t%s"):format(id, comment.id, comment.author == peer.account.id and 1 or 0,
        comment.name, comment.text))
end

-- Only viewers who opened Inselgram receive updates. Copies of the pictures always require a separate request.
function Feed:each(callback)
    for player, peer in pairs(self.viewers) do
        if self.sim.players[player.id] == player and player.number then callback(peer) end
    end
end

function Feed:open(player, peer)
    local account = self.store:account(player)
    local feed = self.store:feed()
    if not account or not feed then return "store" end
    self.viewers[player] = peer
    peer.account, peer.thread = account, nil
    peer.send("hello " .. account.id .. " " .. account.scope)
    for id, name in pairs(account.follows) do peer.send("follow " .. id .. " " .. name) end
    for _, entry in ipairs(feed.items) do row(peer, entry) end
    peer.send("ready")
end

function Feed:publish(peer, text, pixels)
    local feed = self.store:feed()
    if not feed then return "store" end
    local sky = self.sim.environment
    local stamp = math.floor(sky and sky:timestamp() or os.time())
    local entry, expired = self.store:publish(feed, peer.account, text, pixels, stamp)
    if not entry then return "store" end
    self:each(function(viewer)
        if expired then viewer.send("gone " .. expired) end
        row(viewer, entry)
    end)
    peer.send("published " .. entry.id)
end

function Feed:follow(peer, author, yes)
    if author == peer.account.id then return "invalid" end
    local name
    if yes then
        local feed = self.store:feed()
        if not feed then return "store" end
        for _, entry in ipairs(feed.items) do
            if entry.author == author then name = entry.name end
        end
        if not name then return "gone" end
    end
    local failure = self.store:follow(peer.account, author, name)
    if failure then return failure end
    peer.send("follow " .. author .. " " .. (name or ""))
end

local function like(entry, account, yes)
    if yes and not entry.likes[account.id] and Wire.count(entry.likes) >= Wire.likes then return "full" end
    entry.likes[account.id] = yes or nil
end

local function add(entry, account, text)
    if #entry.comments >= Wire.comments or entry.serial >= 999999999 then return "full" end
    entry.serial = entry.serial + 1
    entry.comments[#entry.comments + 1] = {id = entry.serial, author = account.id, name = account.name, text = text}
end

local function erase(entry, account, id)
    for i, comment in ipairs(entry.comments) do
        if comment.id == id then
            if comment.author ~= account.id then return "denied" end
            table.remove(entry.comments, i)
            return
        end
    end
    return "gone"
end

local edit = {like = like, comment = add, erase = erase}

-- Send the author's acknowledgement only after the archive has committed the change.
function Feed:act(peer, action, id, value)
    local feed = self.store:feed()
    if not feed then return "store" end
    local index, entry
    for i, item in ipairs(feed.items) do
        if item.id == id then index, entry = i, item break end
    end
    if not entry then return "gone" end
    if action == "notes" then
        peer.thread = id
        peer.send("clear " .. id)
        for _, comment in ipairs(entry.comments) do note(peer, id, comment) end
        peer.send("end " .. id)
        return
    end
    if action == "remove" then
        if entry.author ~= peer.account.id then return "denied" end
        if not self.store:remove(feed, index) then return "store" end
        return self:each(function(viewer) viewer.send("gone " .. id) end)
    end
    local err = edit[action](entry, peer.account, value)
    if err then return err end
    if not self.store:save(feed) then return "store" end
    local count = Wire.count(entry.likes)
    self:each(function(viewer)
        local liked = entry.likes[viewer.account.id] and 1 or 0
        viewer.send(("stats %d %d %d %d"):format(id, count, liked, #entry.comments))
        if viewer.thread ~= id then return end
        if action == "comment" then note(viewer, id, entry.comments[#entry.comments]) end
        if action == "erase" then viewer.send("erased " .. id .. " " .. value) end
    end)
    if action == "comment" then peer.send("commented " .. id) end
end

return Feed
