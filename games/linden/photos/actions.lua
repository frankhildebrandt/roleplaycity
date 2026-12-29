local Album = require("games.linden.photos.album")
local Camera = require("games.linden.photos.camera")
local Text = require("games.linden.social.text")
local Timeline = require("games.linden.photos.timeline")
local Wire = require("games.linden.photos.wire")
local Actions = {}

local function send(hud, payload)
    hud:send("photos " .. payload)
end

local function show(state, mode)
    state.mode, state.page, state.message = mode, 1, nil
    state.draft, state.thread, state.attachment, state.camera, state.ask = nil, nil, nil, nil, nil
    state.loading = nil
    state.fetch = mode == "feed"
end

function Actions.open(state, hud)
    state.opening, state.failed, state.fetch = clock.now(), nil, true
    send(hud, "open")
end

local function localView(state, action)
    state.album = state.album or Album.open(state.key, storage)
    if not state.album then return state:notice("Album nicht lesbar") end
    if action == "camera" then
        show(state, "camera")
        state.camera = Camera.new(state)
    else
        show(state, "gallery")
    end
end

local function page(state, step)
    if state.mode == "album" then
        state.index = math.max(1, math.min(#state.album.items, state.index+step))
    elseif state.mode == "feed" then
        local items, index = Timeline.list(state)
        local item = items[index+step]
        if item then state.selected, state.fetch, state.loading = item.id, true, nil end
    else
        state.page = math.max(1, (state.page or 1)+step)
    end
end

-- Only the explicit publish button may transfer a private print. Server messages cannot initiate this.
local function publish(state, hud)
    local caption = Text.trim(state.draft)
    if not state.attachment then
        if not Wire.text(caption, Wire.caption) then return state:notice("Schreibe zuerst etwas") end
        state.pending, state.sent = "post", clock.now()
        return send(hud, "post " .. caption)
    end
    local pixels = state.attachment.pixels
    state.serial = (state.serial or 0) % 999999999 + 1
    state.pending, state.sent = "publish", clock.now()
    send(hud, "publish " .. state.serial .. " " .. caption)
    if state.pending then
        Wire.send(pixels, Wire.upload, "part " .. state.serial .. " ", function(part) send(hud, part) end)
    end
end

function Actions.comment(state, hud)
    if state.pending or not state.thread or not state.thread.ready then return end
    local text = Text.trim(state.draft)
    if not Wire.text(text, Wire.comment) then return state:notice("Schreibe zuerst etwas") end
    state.pending, state.sent = "comment", clock.now()
    send(hud, "comment " .. state.thread.id .. " " .. text)
end

local function remove(state, hud)
    local action = state.ask
    state.ask = nil
    if action ~= "delete" then return send(hud, action) end
    if not state.album:remove(state.index) then return state:notice("Löschen fehlgeschlagen") end
    state.index = math.max(1, math.min(state.index, #state.album.items))
    if #state.album.items == 0 then show(state, "gallery") end
end

function Actions.press(action, view, hud)
    local state = view.inbox.photos
    local verb, number = action:match("^(%a+) (%d+)")
    local id = Wire.id(number)
    if action == "dismiss" then state.message = nil return end
    if action == "open" then return Actions.open(state, hud) end
    if not state.ready or state.pending then return end
    if state.ask then
        if action == "yes" then return remove(state, hud) end
        if action == "no" then state.ask = nil end
        return
    end
    if action == "camera" or action == "album" then return localView(state, action) end
    if action == "gallery" and not state.album then return end
    if action == "feed" or action == "subscriptions" or action == "gallery" then return show(state, action) end
    if action == "all" or action == "mine" or action == "following" then
        state.filter, state.selected = action, nil
        return show(state, "feed")
    end
    if action == "next" or action == "prev" then return page(state, action == "next" and 1 or -1) end
    if action == "delete" and state.mode == "album" or verb == "remove" and state:find(id)
        or verb == "erase" and state.thread and state.thread.id == id then
        state.ask = action
        return
    end
    if action == "write" or action == "share" then
        if action == "share" and state.mode ~= "album" then return end
        show(state, "compose")
        state.draft = ""
        if action == "share" then state.attachment = state.album.items[state.index] end
    elseif action == "cancel" then
        show(state, state.attachment and "album" or "feed")
    elseif action == "publish" and state.mode == "compose" then
        publish(state, hud)
    elseif action == "comment" then
        Actions.comment(state, hud)
    elseif (action == "older" or action == "newer") and state.thread then
        local thread = state.thread
        thread.scroll = math.max(0, math.min(thread.max, thread.scroll + (action == "older" and 110 or -110)))
    elseif verb == "photo" and state.album and state.album.items[id] then
        show(state, "album")
        state.index = id
    elseif verb == "notes" and state:find(id) then
        show(state, "notes")
        state.thread, state.draft = {id = id, notes = {}, scroll = 0, max = 0}, ""
        send(hud, "notes " .. id)
    elseif verb == "enlarge" and state.picture and state.picture.id == id then
        show(state, "enlarge")
    elseif verb == "image" then state:load(hud, id)
    elseif verb == "follow" or verb == "like" then send(hud, action)
    elseif state.camera then
        local camera = state.camera
        if action == "flip" then camera:flip() end
        if action == "zoom" then camera.level = camera.level % 3 + 1 end
        if action == "shoot" then camera.trigger = true end
    end
end

return Actions
