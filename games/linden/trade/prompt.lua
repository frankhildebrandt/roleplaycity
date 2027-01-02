-- The bar with a request to trade: who asks, how long it stays and the two keys. Whoever asked sees that it waits and can
-- take it back. It also lies over an open inventory. Under every other menu it only tells that somebody asks.
local Gamepad = require("games.linden.gamepad")
local Layout = require("games.linden.economy.ui.layout")
local Panel = require("games.linden.ui.panel")
local People = require("games.linden.trade.people")
-- Seconds on the screen before a key counts, so nobody answers what they have not seen yet.
local Prompt = {pause = 0.4}
local yes, no = string.byte("J"), string.byte("N")
local paper, mint = 0xfff9ee, 0x91e2c6

-- In the inventory the bar takes the line of the title, in the wardrobe it lies over the figure, in the world it hangs below
-- the upper edge.
local function place(editor, hotbar)
    local w, h = window.size()
    if editor and editor.inventory then
        local l = Layout.new(4, false, true)
        local width, height = math.min(l.main.w, 660), l.small and 34 or 50
        return Layout.box(l.main.x + l.main.w - width, l.titleY - height / 2, width, height), l.small
    end
    local stage = editor and editor:layout().stage or w
    local room = stage < 330 and w or stage
    local width = math.min(room - 24, 690)
    local height = width < 520 and 84 or 50
    local y = editor and room == stage and h - height - 110 or hotbar and not editor and 114 or 18
    return Layout.box((room - width) / 2, y, width, height), width < 520
end

-- The bar with its buttons. A narrow one has them in a line of their own.
local function layout(trade, editor, hotbar)
    local box, small = place(editor, hotbar)
    local height = small and 26 or 36
    local stacked = box.h > 60
    local y = stacked and box.y + box.h - height - 7 or box.cy - height / 2
    local width = stacked and (box.w - 27) / 2 or small and 92 or 138
    local right = box.x + box.w - 7
    box.no = Layout.box(right - width, y, width, height)
    box.yes = trade.asked and Layout.box(right - 2 * width - 7, y, width, height)
    box.small, box.line = small, stacked and box.y + 25 or box.cy
    box.edge = stacked and right - 5 or (box.yes or box.no).x - 12
    return box
end

local function waiting(inbox)
    local trade = inbox and inbox.trade
    return trade and not trade.open and not trade.answered and trade or nil
end

-- Read the keys while the own person can answer. Returns whether the frame belongs to the prompt.
function Prompt.control(inbox, dispatch, editor)
    local trade, now = waiting(inbox), clock.now()
    if not trade then return end
    trade.live = now
    if not trade.seen or now - trade.seen < Prompt.pause then return end
    local box, x, y = layout(trade, editor, inbox.shortcut), input.position()
    local click = not (input.captured and input.captured()) and input.clicked(0)
    local answer
    if trade.asked and (input.pressed(yes) or click and Panel.hit(box.yes, x, y)) then answer = "accept"
    elseif input.pressed(no) or click and Panel.hit(box.no, x, y) then answer = trade.asked and "decline" or "close" end
    if not answer then return end
    trade.answered = true
    dispatch("app trade " .. answer)
    return true
end

local function keys(editor)
    if not Gamepad.used() then return "J   ", "N   " end
    if editor then return "", "" end
    return "RB   ", "Kreuz rechts   "
end

local function sentence(trade)
    if not trade.asked then return "Handel angefragt · " .. People.title(trade.name, trade.where) end
    return trade.name and trade.name .. " möchte mit dir handeln" or trade.where .. " möchte jemand mit dir handeln"
end

-- "editor" is the open wardrobe or inventory, if there is one.
function Prompt.draw(hud, inbox, editor)
    local trade, now, fonts = waiting(inbox), clock.now(), hud.fonts
    if not trade or not trade.where then return end
    if trade.asked and not trade.seen then hud:chime("ping") end
    trade.seen = trade.seen or now
    local box = layout(trade, editor, inbox.shortcut)
    local size = box.small and 13 or 17
    overlay.rect(box.x - 1, box.y - 1, box.w + 2, box.h + 2, 13, 0x6fb7a3)
    overlay.rect(box.x, box.y, box.w, box.h, 12, 0x11232a)
    local edge = box.edge
    Panel.label(fonts.bold, math.max(0, math.ceil(trade.ends - now)) .. " s", edge, box.line, size, mint, 40, "right")
    Panel.label(fonts.bold, sentence(trade), box.x + 14, box.line, size, paper, edge - box.x - 60)
    if trade.live and now - trade.live < 0.3 then
        local accept, decline = keys(editor)
        if box.yes then Panel.button(fonts.bold, box.yes, accept .. "Annehmen", true, box.small) end
        Panel.button(fonts.bold, box.no, decline .. (trade.asked and "Ablehnen" or "Zurückziehen"), false, box.small)
    else
        local left = (box.yes or box.no).x
        Panel.label(fonts.body, "Schließe erst das Menü", left, box.no.cy, size, paper, box.x + box.w - left - 14)
    end
end

return Prompt
