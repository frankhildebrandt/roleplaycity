-- Keeps the screen in step with the trade on every frame, whatever else is open: the table opens and closes by itself.
local People = require("games.linden.trade.people")
local Window = require("games.linden.trade.window")

-- Put away whatever lies over the world.
local function clear(client)
    if client.settings and client.settings.active then
        client.settings:cancel()
        client.settings:apply(client)
    end
    if client.gestures then client.gestures:close() end
    if client.pause then client.pause:close() end
    if client.photos and client.photos.mode then client.photos:close(client) end
    if client.hud then client.hud:dismiss() end
end

-- An open inventory or wardrobe stays as it is below the table.
local function open(client, me)
    local editor, ink = client.editor, client.session.inbox.ink
    clear(client)
    local alone = not editor.active or editor.form or editor.studio
    if alone then editor:open(me, true, ink and ink[me.id]) end
    if editor.active then Window.enter(editor, client.session.inbox.trade, alone) end
end

return function(client)
    local session, editor = client.session, client.editor
    local inbox, me = session.inbox, session.players[session.id]
    if not inbox or not editor then return end
    local trade, shown = inbox.trade, editor.inventory and editor.inventory.trade
    local other = trade and session.players[trade.id]
    if other and me then trade.name, trade.where = People.call(inbox, me, other) end
    if shown and shown ~= trade then Window.leave(editor) end
    if me and me.state and trade and trade.open and shown ~= trade and not inbox.paused and not session.closed then
        open(client, me)
    end
end
