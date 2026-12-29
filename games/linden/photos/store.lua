local Archive = require("engine.archive")
local identity = require("games.linden.life.identity")
local Wire = require("games.linden.photos.wire")
local Store = {}
Store.__index = Store

function Store.new(sim)
    return setmetatable({archive = Archive.new(sim, "photos")}, Store)
end

-- Only the server knows which character owns a public author number. The album also needs a server scope.
function Store:account(player)
    local key = identity(player)
    if not key then return end
    local users, err = self.archive:get("users")
    if err then return end
    if not users then
        users = {serial = 0, ids = {}, scope = ("%014x%08x"):format(clock.unix() * 1e6, math.random(0, 0x7fffffff))}
    end
    if type(users.ids) ~= "table" or type(users.serial) ~= "number" or type(users.scope) ~= "string" then return end
    if not users.ids[key] then
        users.serial = users.serial + 1
        users.ids[key] = users.serial
        if not self.archive:write({users = users}) then return end
    end
    local id = users.ids[key]
    local follows, failure = self.archive:get("follows-" .. id)
    if failure then return end
    return {id = id, scope = users.scope, follows = follows or {}, name = player.characterName or "Gast " .. id}
end

function Store:follow(account, author, name)
    local key = "follows-" .. account.id
    local follows, err = self.archive:get(key)
    if err then return "store" end
    follows = follows or {}
    if name and not follows[author] and Wire.count(follows) >= Wire.follows then return "full" end
    follows[author] = name
    if not self.archive:write({[key] = follows}) then return "store" end
    account.follows = follows
end

function Store:feed()
    local feed, err = self.archive:get("feed")
    if err then return end
    if not feed then return {serial = 0, items = {}} end
    if type(feed.items) == "table" and type(feed.serial) == "number" and #feed.items <= Wire.posts then return feed end
end

local function slot(id)
    return "image-" .. (id % Wire.posts)
end

function Store:image(id)
    local image, err = self.archive:get(slot(id))
    if err then return nil, "store" end
    if not image or image.id ~= id then return nil, "gone" end
    if type(image.pixels) ~= "string" or #image.pixels ~= Wire.bytes then return nil, "store" end
    return image.pixels
end

-- Reuse a fixed ring of image slots. Publish the picture and its entry in one transaction.
function Store:publish(feed, account, caption, pixels, stamp)
    local id = feed.serial + 1
    local key = slot(id)
    local previous, err = self.archive:get(key)
    if err or id > 999999999 then return end
    local first = feed.items[1]
    local expired = first and first.id <= id - Wire.posts and table.remove(feed.items, 1)
    if previous and previous.id and (not expired or previous.id ~= expired.id) then return end
    local entry = {id = id, author = account.id, name = account.name, stamp = stamp, caption = caption,
        photo = pixels ~= nil, likes = {}, comments = {}, serial = 0}
    feed.serial, feed.items[#feed.items + 1] = id, entry
    local image = pixels and {id = id, pixels = pixels} or {}
    if not self.archive:write({feed = feed, [key] = image}) then return end
    return entry, expired and expired.id
end

function Store:remove(feed, index)
    local entry = feed.items[index]
    local key = slot(entry.id)
    local previous, err = self.archive:get(key)
    if err or (previous and previous.id and previous.id ~= entry.id) then return false end
    table.remove(feed.items, index)
    return self.archive:write({feed = feed, [key] = {}})
end

function Store:save(feed)
    return self.archive:write({feed = feed})
end

return Store
