local Input = {}
Input.__index = Input
local function noop() end
local function no() return false end

-- Stand in for the window and SDL. Keep the game's real button mappings and pointer motion.
function Input.new()
    local self = setmetatable({w = 560, h = 420, x = 0, y = 0, axes = {}}, Input)
    self.saved = {window, overlay, input, pad, clock, key}
    clock = clock or {now = os.clock, unix = os.time}
    key = key or {escape = 256, enter = 257, tab = 258, shift = 340, ctrl = 341, space = 32}
    window = {size = function() return self.w, self.h end, focused = function() return not self.blur end}
    overlay = setmetatable({}, {__index = function() return noop end})
    pad = {
        click = pad and pad.click or -1, used = function() return self.controller end, pressed = no,
        layout = function(keys) self.keys = keys end, axis = function(k) return self.axes[k] or 0 end,
    }
    input = {
        down = no, mouse = no, repeated = no, wheel = function() return 0 end,
        position = function() return self.x, self.y end, point = function(x, y) self.x, self.y = x, y end,
        pressed = function(k) return k and k == self.code end,
        clicked = function(button) return button == 0 and self.code == pad.click end,
    }
    local Gamepad = require("games.linden.gamepad")
    self.layout, self.pointer = Gamepad.layout, Gamepad.pointing
    Gamepad.layout = nil
    return self
end

function Input:press(client, code)
    self.code = assert(code)
    client:control(1/60)
    self.code = nil
end

-- Travel from the centre of the wardrobe to the actual pocket button with the left stick.
function Input:pockets(client)
    local r = client.editor:layout().pockets
    assert(r.x+r.w < self.w/2 and r.y+r.h < self.h/2)
    self.x, self.y = self.w/2, self.h/2
    for _ = 1, 120 do
        self.axes.leftx = self.x > r.cx and -1 or 0
        self.axes.lefty = self.y > r.cy and -1 or 0
        client.style.handheld(client, 1/60)
        if self.x <= r.cx and self.y <= r.cy then break end
    end
    self.axes = {}
    assert(self.keys.b == key.escape and self.keys.a == pad.click)
    self:press(client, self.keys.a)
end

function Input:close()
    local Gamepad = require("games.linden.gamepad")
    Gamepad.layout, Gamepad.pointing = self.layout, self.pointer
    window, overlay, input, pad, clock, key = unpack(self.saved, 1, 6)
end

return Input
