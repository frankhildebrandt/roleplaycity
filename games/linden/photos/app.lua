local Actions = require("games.linden.photos.actions")
local Editor = require("games.linden.photos.editor")
local Gallery = require("games.linden.photos.gallery")
local Panel = require("games.linden.photos.panel")
local Timeline = require("games.linden.photos.timeline")
local App = {title = "Inselgram", icon = "photos", color = Panel.accent, press = Actions.press}

function App.viewfinder(inbox)
    return inbox.photos.camera
end

function App.control(view, hud, dt)
    local state = view.inbox.photos
    if state.ask or state.pending then return true end
    if state.camera then return state.camera:control(dt) end
    if state.draft then
        Editor.type(state)
        if state.thread then
            local thread = state.thread
            thread.scroll = math.max(0, math.min(thread.max, thread.scroll+input.wheel()*45))
            if input.pressed(key.enter) then Actions.comment(state, hud) end
        end
        return true
    end
    if input.pressed(key.left) then App.press("prev", view, hud) end
    if input.pressed(key.right) then App.press("next", view, hud) end
end

local function enlarge(ui, state)
    local side = math.min(ui.w-30, ui.h-215)
    local x = (ui.w-side)/2
    Panel.image(state.picture, x, 143, side)
    ui:button("@feed", "Zurück zum Feed", x, 154+side, side, 36, Panel.accent)
end

function App.draw(ui, view, hud, time)
    local state, now = view.inbox.photos, clock.now()
    if state.opening and now - state.opening > 8 then state.failed = true end
    if state.loading and now - state.loading.at > 8 then state.loading = nil end
    if state.pending and now - state.sent > 16 then
        state.pending = nil
        state:notice("Keine Bestätigung erhalten")
    end
    if not state.ready and not state.failed and not state.opening then Actions.open(state, hud) end
    if not state.ready then
        if state.failed then
            return Panel.empty(ui, "Inselgram nicht erreichbar", state.message or "Probiere es erneut.", "open", "Neu laden")
        end
        return Panel.empty(ui, "Inselgram", "Verbindung wird hergestellt ...")
    end
    Panel.tabs(ui, state)
    local mode = state.mode
    if mode == "feed" then Timeline.draw(ui, state, hud)
    elseif mode == "subscriptions" then Timeline.subscriptions(ui, state)
    elseif mode == "compose" then Editor.draw(ui, state, time)
    elseif mode == "notes" then Editor.notes(ui, state, time)
    elseif mode == "enlarge" then enlarge(ui, state)
    else Gallery[mode](ui, state) end
    Panel.notice(ui, state)
    if state.ask then Editor.confirm(ui, state) end
end

return App
