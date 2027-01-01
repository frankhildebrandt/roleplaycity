local Activity = require("games.linden.admin.activity")
local Diagnostics = require("games.linden.admin.diagnostics")
local Panel = require("games.linden.ui.panel")
local paper, mint = 0xfff9ee, 0x91e2c6

-- Use rendered frames, independent of server ticks and of the input loop's capped delta.
local function metrics(hud, now)
    local m = hud.metrics
    if not m or now <= m.last or now - m.last > 1 then
        hud.metrics = {last = now, start = now, frames = 0}
        return "FPS · …"
    end
    m.frames, m.last = m.frames+1, now
    local seconds = now - m.start
    if not m.text or seconds >= 0.35 then
        m.text = ("%.0f FPS   %.1f ms"):format(m.frames/seconds, 1000*seconds/m.frames)
        if seconds >= 0.35 then m.start, m.frames = now, 0 end
    end
    return m.text
end

return function(hud, view, time)
    local w, h = window.size()
    local small = w < 850 or h < 570
    local pad, size, step = small and 8 or 15, small and 12 or 16, small and 16 or 23
    local width = math.min(math.floor(w*0.44), small and 316 or 436)
    local key = small and 79 or 112
    local rows, fonts = Diagnostics.read(view), hud.fonts
    hud.activity = hud.activity or Activity.new()
    for _, row in ipairs(hud.activity:rows(view, clock.now())) do rows[#rows+1] = row end
    local admin = view.inbox.admin
    local mode = admin.mode == "noclip" and "Noclip" or admin.mode == "fly" and "Flug" or "Lindenholm"
    if admin.immortal then mode = mode .. " · Schutz" end
    local y = 2*pad + step/2
    overlay.rect(pad, pad, width, (#rows+1)*step + 3*pad, 10, 0xe011232a)
    Panel.label(fonts.bold, mode, 2*pad, y, size, paper, width/2 - pad)
    Panel.label(fonts.bold, metrics(hud, time), width, y, size, mint, width/2 - pad, "right")
    y = y + step/2 + pad/2
    overlay.rect(2*pad, y, width - 2*pad, 1, 0, 0x6a91e2c6)
    y = y + step/2 + pad/2
    for _, row in ipairs(rows) do
        Panel.label(fonts.bold, row[1], 2*pad, y, size-1, mint, key-5)
        Panel.label(fonts.body, row[2], 2*pad+key, y, size, paper, width - 2*pad - key)
        y = y + step
    end
end
