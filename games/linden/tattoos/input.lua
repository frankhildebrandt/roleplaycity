local Catalog = require("games.linden.tattoos.catalog")
local Layer = require("games.linden.tattoos.layer")
local Camera = require("games.linden.tattoos.camera")
local Layout = require("games.linden.tattoos.layout")
local Gizmo = require("games.linden.tattoos.gizmo")
local Layers = require("games.linden.tattoos.layers")
local UI = require("games.linden.ui.panel")
local function clamp(n, low, high) return math.max(low, math.min(high, n)) end

local function slider(self, l, index, x)
    local r, view = l.controls[index], self.editor.preview
    local t = clamp((x-r.x-10)/(r.w-20),0,1)
    if index == 3 then view.player.yaw = (t-0.5)*2*math.pi return end
    if index == 4 then view.pitch = (2*t-1)*Camera.tilt return end
    local field, value
    if index == 1 then
        field, value = "size", 12+math.floor((Layer.maximum(self.design.motif)-12)*t+0.5)
    elseif index == 2 then
        field, value = "angle", math.floor(359*t+0.5)
    else
        field, value = "strength", 5+5*math.floor(19*t+0.5)
    end
    if self:edit(field,value,self.slid) then self.slid = true end
end

-- Stay in the same column when wrapping past the last, partly filled row.
local function styleRow(page, direction)
    local columns = Layout.styleColumns
    local first = (page-1)%columns+1
    local last = #Catalog.groups-(#Catalog.groups-first)%columns
    local target = page+direction*columns
    if target < first then return last end
    if target > last then return first end
    return target
end

local function browse(self, l, click, x, y)
    local pressed = input.pressed
    if pressed(key.escape) or pressed(string.byte("F")) or click and UI.hit(l.close,x,y) then
        return self:browse()
    end
    if pressed(key.enter) then return self:browse(self.catalogue) end
    local wheel = input.wheel()
    local step = (pressed(key.left) or wheel > 0) and -1 or (pressed(key.right) or wheel < 0) and 1
    if step then
        self.catalogue = (self.catalogue-1+step)%#Catalog.groups+1
    elseif pressed(key.up) then
        self.catalogue = styleRow(self.catalogue, -1)
    elseif pressed(key.down) then
        self.catalogue = styleRow(self.catalogue, 1)
    end
    if not click then return end
    for i, area in ipairs(l.groups) do
        if UI.hit(area,x,y) then return self:browse(i) end
    end
    for i, area in ipairs(l.bands) do
        if UI.hit(area,x,y) then return self:browse(nil,Catalog.bands[i]) end
    end
end

local W, A, S, D, R = ("WASDR"):byte(1,5)
local steps = {[W]={0,-1}, [A]={-1,0}, [S]={0,1}, [D]={1,0}, [R]={turn=1}}

-- One tap is a fine step. Holding the key moves on evenly, whatever the frame rate.
local function keys(self)
    local held, now = self.key, clock.now()
    if held and not input.down(held.code) then held, self.key = nil, nil end
    if not held then
        if not self.design.face then return end
        for code in pairs(steps) do
            if input.pressed(code) then held = {code=code, wait=now+0.28} end
        end
        if not held then return end
        self.key = held
    elseif now < held.wait then
        return true
    end
    local fast = input.down(key.shift)
    local step, amount = steps[held.code], held.time and math.min(0.1, now-held.time)*40 or 1
    if now >= held.wait then held.time = now end
    if step.turn then
        held.rest = (held.rest or 0)+amount
        local whole = math.floor(held.rest)
        held.rest = held.rest-whole
        if self:edit("angle", (self.design.angle+(fast and -whole or whole))%360, held.moved) then held.moved = true end
    else
        if fast then amount = amount*5 end
        Gizmo.nudge(self, step[1]*amount, step[2]*amount, held)
    end
    return true
end

-- Layers, a further stencil, delete and undo share one row below the sliders.
local function tool(self, index)
    if index == 1 then self.listing, self.slider = not self.listing, nil return end
    if index == 2 then return self:add() end
    if index == 3 then return self:edit("remove") end
    return self:undo()
end

return function(self)
    local editor, pressed = self.editor, input.pressed
    local view, d = editor.preview, self.design
    local l, x, y = self:layout(), input.position()
    local click = input.clicked(0)
    self.hovered = x >= 0 and y >= 0 and x < l.stage and y < l.h
    if self.catalogue then return browse(self,l,click,x,y) end
    if pressed(key.escape) or click and UI.hit(l.back,x,y) then return self:leave() end
    if editor.drag then return Camera.control(self,x,y) end
    if self.grip then return Gizmo.drag(self,x,y) end
    if self.held then return Layers.hold(self,l,x,y) end
    if click and UI.hit(self.confirm and l.confirm or l.next,x,y) then return self:save() end
    if self.clinic then
        if input.mouse(1) then view.player.yaw = view.player.yaw + input.delta()*0.011 end
        return
    end
    if pressed(string.byte("F")) or click and l.browse and UI.hit(l.browse,x,y) then return self:browse() end
    if pressed(key.enter) then return self:save() end
    if pressed(key.backspace) or pressed(key.delete) then return self:edit("remove") end
    if pressed(string.byte("Z")) then return self:undo() end
    if pressed(string.byte("L")) then return tool(self,1) end
    if pressed(string.byte("N")) then return tool(self,2) end
    if pressed(string.byte("X")) then return self:select(self.active%#self.stencils+1) end
    if keys(self) then return end
    if pressed(string.byte("Q")) then return self:focus(self.region-1) end
    if pressed(string.byte("E")) then return self:focus(self.region+1) end
    if pressed(key.tab) then return self:focus(Layout.starts[self.group%#Layout.tabs+1]) end
    if pressed(key.left) or pressed(key.right) then
        return self:edit("motif",(d.motif+(pressed(key.left) and -2 or 0))%Layer.count+1)
    end
    if pressed(key.up) or pressed(key.down) then
        if input.down(key.shift) then return self:reorder(self.active+(pressed(key.up) and 1 or -1)) end
        return self:edit("size",clamp(d.size+(pressed(key.up) and 1 or -1),12,Layer.maximum(d.motif)))
    end
    if not input.mouse(0) then self.slider = nil end
    if self.slider then return slider(self,l,self.slider,x) end
    if pressed(key.space) or click and UI.hit(l.zoom,x,y) then
        return Camera.reset(view, Camera.close(view) and 0 or 1)
    end
    if pressed(string.byte("V")) or click and UI.hit(l.outfit,x,y) then
        return self:wear(not self.outfit)
    end
    if click then
        for i,r in ipairs(l.rack) do if UI.hit(r,x,y) then return self:toggle(i) end end
    end
    if x < l.stage then
        if click and Gizmo.grab(self,x,y) then return end
        return Camera.control(self,x,y)
    end
    if self.listing and Layers.control(self,l,click,x,y) then return end
    local wheel = not self.listing and input.wheel() or 0
    if wheel ~= 0 and y > l.page.y and y < l.dye.y then
        self.page = (self.page + (wheel > 0 and -2 or 0))%#Catalog.groups + 1
        return
    end
    if not click then return end
    for i,r in ipairs(l.tools) do if UI.hit(r,x,y) then return tool(self,i) end end
    local by = x < l.region.cx and -1 or 1
    if UI.hit(l.region,x,y) then return self:focus(self.region+by) end
    if l.browse and UI.hit(l.page,x,y) then
        self.page = (self.page+(x < l.page.cx and -2 or 0))%#Catalog.groups+1
        return
    end
    if l.wrap and UI.hit(l.wrap,x,y) then return self:edit("wrap",not d.wrap) end
    for i,r in ipairs(l.tabs) do if UI.hit(r,x,y) then return self:focus(Layout.starts[i]) end end
    for i,r in ipairs(l.tiles) do if UI.hit(r,x,y) then return self:edit("motif", Catalog.groups[self.page].ids[i]) end end
    for i,r in ipairs(l.colors) do if UI.hit(r,x,y) then return self:edit("dye",i) end end
    for i,r in ipairs(l.controls) do
        if UI.hit(r,x,y) then self.slider, self.slid = i, false return slider(self,l,i,x) end
    end
end
