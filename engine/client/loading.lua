local Loading = {}
Loading.__index = Loading

local function label(font, value, x, y, size, color, width)
    if width <= 0 then return end
    size = math.min(size, size * width / math.max(1, font:width(value, size, 0)))
    font:draw(value, math.floor(x), math.floor(y-size/2), size, color, 0)
end

function Loading.new(fonts, hidden)
    if hidden then return end
    local self = setmetatable({
        fonts = fonts, start = clock.now(), nextFrame = 0,
        harbour = require("engine.client.waterfront"),
    }, Loading)
    self.refresh = function() self:show(self.message) end
    return self
end

-- The clock shows elapsed time. The beam and ferry never imply an estimated percentage.
function Loading:draw(message, elapsed, retry)
    local w, h = window.size()
    if w < 1 or h < 1 then return end
    local x = math.floor(w*0.082)
    local size = math.min(w/1170, h/755, 1.5)
    local text = math.max(0.82, size)
    local f = self.fonts
    self.harbour(w, h, elapsed)
    local top = h*0.20
    overlay.rect(x,top,36*text,2.4*text,1,0xffc583)
    label(f.bold, "R O L E P L A Y C I T Y", x+49*text, top, 14*text, 0xffd69a, w*0.48)
    label(f.serif, "Lindenholm", x-3*size, top+64*size, 78*size, 0xfff6df, w*0.58)
    local y, r = math.floor(h*0.877), 11*text
    if retry then
        overlay.circle(x+r,y-r,r,0xffc583)
        overlay.line(x+r,y-r*1.50,x+r,y-r*0.96,2.4*text,0x112941)
        overlay.circle(x+r,y-r*0.56,1.4*text,0x112941)
        local width = w-2*x-40*text
        label(f.bold, message, x+39*text, y-r, 19*text, 0xffe6bc, width)
        label(f.body, "Enter   Erneut verbinden      Esc   Beenden", x+39*text, y+r*1.5, 16*text, 0xc3dadf, width)
        return
    end
    local angle = elapsed*270
    overlay.arc(x+r,y,r,2.8*text,0,360,0x325162)
    overlay.arc(x+r,y,r,2.8*text,angle,angle+106,0x92e7d0)
    local timer = elapsed >= 3 and w >= 460
    label(f.bold, message, x+39*text, y, 19*text, 0xf6f7ee, w-2*x-(timer and 118 or 40)*text)
    if timer then
        local duration = ("%d:%02d"):format(math.floor(elapsed/60), math.floor(elapsed)%60)
        local width = f.body:width(duration, 16*text, 0)
        label(f.body, duration, w-x-width-1, y, 16*text, 0xb9ccda, width+1)
    end
end

-- Every picture also answers the server once a session is open.
function Loading:show(message)
    if self.host then self.host:service() end
    if window.closing() then return end
    local now = clock.now()
    self.message, self.nextFrame = message, now+1/30
    window.begin()
    self:draw(message, now-self.start)
    window.finish()
end

function Loading:pulse()
    if clock.now() >= self.nextFrame then self:show(self.message) end
end

-- Visit the window between uncached modules. The normal searchers still find and run every file.
function Loading:load(module)
    local loaders = package.loaders
    table.insert(loaders, 1, function() self:pulse() end)
    local ok, result = pcall(require, module)
    table.remove(loaders, 1)
    if not ok then error(result, 0) end
    return result
end

return Loading
