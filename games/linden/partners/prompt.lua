local Catalog = require("games.linden.partners.catalog")
local Panel = require("games.linden.ui.panel")
local Prompt = {}

local function layout()
    local w, h = window.size()
    local x, y = w/2, h-90
    local function button(cx)
        return {x = cx-88, y = y+6, w = 176, h = 36, cx = cx, cy = y+24}
    end
    return x, y, button(x-93), button(x+93)
end

-- A click or Return is valid only for the invitation already shown on screen. Never capture movement.
function Prompt.control(hud, inbox)
    local p = inbox and inbox.current
    if not p then return hud.prompt and input.pressed(key.escape) end
    local invite = p.incoming and not p.running
    local _, _, back, yes = layout()
    local visible = hud.prompt == p and not p.running
    local click = visible and not (input.captured and input.captured()) and input.clicked(0)
    local action
    if input.pressed(key.escape) or click and Panel.hit(back, input.position()) then
        action = invite and "decline" or "cancel"
    elseif visible and invite and (input.pressed(key.enter) or click and Panel.hit(yes, input.position())) then
        action = "accept"
    end
    if not action then return end
    hud:send("partners " .. action .. " " .. p.key)
    return true
end

local function request(hud, p)
    local x, y, back, yes = layout()
    local fonts, label = hud.fonts, Catalog.label(p.action)
    local seconds = math.max(0, math.ceil(Catalog.wait - (clock.now()-p.at)))
    local item = not Catalog.labels[p.action]
    local text = p.incoming and p.name or "Warte auf " .. p.name
    if item then text = text .. (p.incoming and " bietet dir an" or "") end
    overlay.rect(x-200, y-60, 400, 117, 15, 0xfa11232a)
    Panel.label(fonts.body, text, x-178, y-39, 16, 0xfff9ee, 311)
    Panel.label(fonts.bold, seconds .. " s", x+177, y-39, 15, 0x91e2c6, 43, "right")
    Panel.label(fonts.bold, (item and "1 × " or "") .. label, x-178, y-13, 19, 0xfff9ee, 356)
    Panel.button(fonts.bold, back, p.incoming and "Esc   Ablehnen" or "Esc   Zurückziehen", false, true)
    if p.incoming then Panel.button(fonts.bold, yes, "Enter   Annehmen", true, true) end
    hud.prompt = p
end

-- Keep the world clear outside a pending invitation, a short cancellation hint or a receipt.
function Prompt.draw(hud, inbox)
    hud.prompt = nil
    if not inbox then return end
    local p, notice, now = inbox.current, inbox.notice, clock.now()
    if p and not p.running then
        request(hud, p)
        return true
    end
    local text = notice and now < notice.untilTime and notice.text
    if not text and p and now < p.at + 1.15 then text = "Esc   Abbrechen" end
    if not text then return end
    local w, h = window.size()
    local font = hud.fonts.bold
    local width = math.min(w-48, font:width(text, 16, 0)+36)
    overlay.rect((w-width)/2, h-72, width, 42, 12, 0xee11232a)
    Panel.label(font, text, w/2, h-51, 16, 0xfff9ee, width-28, "center")
    return true
end

return Prompt
