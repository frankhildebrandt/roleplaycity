local Layout = require("games.linden.tattoos.layout")
local UI = require("games.linden.ui.panel")
local fields = {"size", "angle", "x", "y"}
local function clamp(n, low, high) return math.max(low, math.min(high, n)) end

local function change(self, index, delta)
    local d = self.designs[self.region]
    if not d then return end
    local field = fields[index]
    local n = d[field] + delta
    if field == "angle" then n = n%24
    elseif field == "size" then n = clamp(n,1,9)
    else n = clamp(n,0,16) end
    self:edit(field, n)
end

local function page(self, by)
    self.page = (self.page + by - 1)%4 + 1
end

return function(self)
    local editor, pressed = self.editor, input.pressed
    local view = editor.preview
    if pressed(key.escape) then return editor:finish() end
    if pressed(key.enter) then return self:save() end
    if pressed(key.backspace) or pressed(key.delete) then return self:edit("remove") end
    if pressed(string.byte("Z")) then return self:undo() end
    if pressed(string.byte("Q")) then return self:focus(self.region-1) end
    if pressed(string.byte("E")) then return self:focus(self.region+1) end
    if pressed(key.tab) then return self:focus(Layout.starts[self.group%#Layout.tabs+1]) end
    if pressed(key.left) or pressed(key.right) then
        local active = self.designs[self.region]
        local by = pressed(key.left) and -1 or 1
        return self:edit("motif", active and (active.motif+by-1)%32+1 or (self.page-1)*8+1)
    end
    if pressed(key.up) then return change(self,1,1) end
    if pressed(key.down) then return change(self,1,-1) end
    local l, x, y = self:layout(), input.position()
    local click = input.clicked(0)
    if pressed(key.space) or click and UI.hit(l.zoom,x,y) then view.zoom = view.zoom > 0.5 and 0 or 1 return end
    if pressed(string.byte("V")) or click and UI.hit(l.outfit,x,y) then
        self.outfit = not self.outfit
        return self:preview()
    end
    if x < l.stage then
        if input.mouse(0) then view.player.yaw = view.player.yaw + input.delta()*0.011 end
        view.zoom = clamp(view.zoom + input.wheel()*0.12,0,1)
        return
    end
    local wheel = input.wheel()
    if wheel ~= 0 and y > l.page.y and y < l.dye.y then return page(self, wheel > 0 and -1 or 1) end
    if not click then return end
    if UI.hit(l.back,x,y) then return editor:finish() end
    if UI.hit(l.next,x,y) then return self:save() end
    if UI.hit(l.remove,x,y) then
        if x > l.remove.cx then return self:undo() end
        return self:edit("remove")
    end
    local by = x < l.region.cx and -1 or 1
    if UI.hit(l.region,x,y) then return self:focus(self.region+by) end
    if UI.hit(l.page,x,y) then return page(self,by) end
    for i,r in ipairs(l.tabs) do if UI.hit(r,x,y) then return self:focus(Layout.starts[i]) end end
    for i,r in ipairs(l.tiles) do if UI.hit(r,x,y) then return self:edit("motif", (self.page-1)*8+i) end end
    for i,r in ipairs(l.colors) do if UI.hit(r,x,y) then return self:edit("dye",i) end end
    for i,r in ipairs(l.controls) do
        if UI.hit(r,x,y) then return change(self,i,x<r.cx and -1 or 1) end
    end
end
