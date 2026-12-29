local Panel = require("games.linden.ui.panel")

return function(lab, fonts, me)
    if me then lab:visible(me) end
    local width, height = window.size()
    local message, warn = "Lua-Labor   ·   nur lokal", false
    if lab.failure then
        message, warn = "Probe angehalten   ·   " .. lab.failure:gsub("^.-:%d+: ", ""):sub(1, 100), true
    elseif lab.frame and lab.frame.prompt then
        message = "Y   ·   " .. lab.frame.prompt
    elseif lab.program then
        message = "Nur lokal   ·   " .. lab.program.id .. "   /   " .. lab.generation
    end
    local w = math.min(width-40, fonts.bold:width(message, 15, 0) + 32)
    local cy = math.max(33, math.floor(height*0.08))
    overlay.rect((width-w)/2, cy-16, w, 32, 12, 0xe011232a)
    Panel.label(fonts.bold, message, width/2, cy, 15, warn and 0xffc399 or 0x91e2c6, w-20, "center")
end
