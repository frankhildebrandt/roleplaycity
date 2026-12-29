local Feed = require("games.linden.photos.feed")
local Wire = require("games.linden.photos.wire")
local Text = require("games.linden.social.text")
local Service = {}
Service.__index = Service

function Service.new(exchange)
    return setmetatable({sim = exchange.sim, send = exchange.send, peers = {}, feed = Feed.new(exchange.sim)}, Service)
end

function Service:join(player)
    self.peers[player] = {
        credits = 8, tick = self.sim.tick,
        send = function(message) self.send(player.id, "photos " .. message) end,
    }
end

function Service:leave(player)
    self.peers[player], self.feed.viewers[player] = nil, nil
end

local function claim(peer, action, tick, delay)
    if tick < (peer[action] or 0) then return false end
    peer[action] = tick + delay
    return true
end

-- A character may stage exactly one fixed-size upload. Unrelated or late chunks cannot finish a new one.
function Service:part(peer, payload, tick)
    local upload = peer.upload
    if not upload then return end
    local tag, part, start = payload:match("^part (%d+) (%d+) ()")
    if tag ~= upload.tag then return end
    local result = tick <= upload.deadline and Wire.append(upload, Wire.id(part), payload:sub(start), Wire.upload)
    if result == true then return end
    peer.upload = nil
    if not result then return "invalid" end
    return self.feed:publish(peer, upload.caption, result)
end

local function prepare(peer, body, tick)
    local tag, caption = body:match("^(%d+) (.*)$")
    if not Wire.id(tag) or caption ~= "" and not Wire.text(caption, Wire.caption) then return "invalid" end
    if not claim(peer, "publishAfter", tick, 300) then return "wait" end
    peer.upload = {tag = tag, caption = Text.trim(caption), deadline = tick + 900}
end

function Service:request(player, peer, action, body, tick)
    if not player.number or player.managed and not player.created then return "unavailable" end
    if action == "open" and body == "" then
        if not claim(peer, "openAfter", tick, 60) then return "wait" end
        return self.feed:open(player, peer)
    end
    if not peer.account then return "unavailable" end
    if action == "publish" then return prepare(peer, body, tick) end
    if action == "post" and Wire.text(body, Wire.caption) then
        if not claim(peer, "publishAfter", tick, 300) then return "wait" end
        return self.feed:publish(peer, Text.trim(body))
    end
    local number, value = body:match("^(%d+) (.+)$")
    if not number then number, value = body:match("^(%d+)$"), "" end
    local id = Wire.id(number)
    if not id then return "invalid" end
    if action == "image" and value == "" then
        if not claim(peer, "imageAfter", tick, 15) then return "wait" end
        local pixels, err = self.feed.store:image(id)
        if not pixels then return err end
        return Wire.send(pixels, Wire.download, "part " .. id .. " ", peer.send)
    end
    if (action == "notes" or action == "remove") and value == "" then
        return self.feed:act(peer, action, id)
    elseif (action == "like" or action == "follow") and (value == "0" or value == "1") then
        if action == "follow" then return self.feed:follow(peer, id, value == "1") end
        return self.feed:act(peer, action, id, value == "1")
    elseif action == "comment" and Wire.text(value, Wire.comment) then
        return self.feed:act(peer, action, id, Text.trim(value))
    elseif action == "erase" and Wire.id(value) then
        return self.feed:act(peer, action, id, tonumber(value))
    end
    return "invalid"
end

function Service:receive(player, payload)
    local peer, tick = self.peers[player], self.sim.tick
    if not peer or self.sim.players[player.id] ~= player or #payload > 409 then return end
    if payload:sub(1, 5) == "part " then
        if not player.number or player.managed and not player.created then peer.upload = nil return end
        local err = self:part(peer, payload, tick)
        if err then peer.send("error publish " .. err) end
        return
    end
    local action, body = payload:match("^(%a+) (.+)$")
    if payload == "open" then action, body = "open", "" end
    if not action or #action > 9 then return end
    if action == "publish" or action == "post" or action == "open" then peer.upload = nil end
    peer.credits = math.min(8, peer.credits + (tick - peer.tick) / 15)
    peer.tick = tick
    if peer.credits < 1 then
        if claim(peer, "noticeAfter", tick, 30) then peer.send("error " .. action .. " wait") end
        return
    end
    peer.credits = peer.credits - 1
    local err = self:request(player, peer, action, body, tick)
    if err then peer.send("error " .. action .. " " .. err) end
end

return Service
