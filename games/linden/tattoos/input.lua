local Layout = require("games.linden.tattoos.layout")
local UI = require("games.linden.ui.panel")
local function clamp(n, low, high) return math.max(low, math.min(high, n)) end

local function slider(self, l, index, x, drag)
    local r, view = l.controls[index], self.editor.preview
    local t = clamp((x-r.x-10)/(r.w-20),0,1)
    if index == 1 then self:edit("size",12+math.floor(338*t+0.5),drag)
    elseif index == 2 then self:edit("angle",math.floor(359*t+0.5),drag)
    elseif index == 3 then view.player.yaw = (t-0.5)*2*math.pi
    else view.pitch = (t-0.5)*1.6 end
end

local function stage(self, x, y, click)
    local view = self.editor.preview
    local dx, dy = input.delta()
    if input.mouse(1) then
        view.player.yaw = view.player.yaw + dx*0.011
        view.pitch = clamp(view.pitch+dy*0.006,-0.8,0.8)
    elseif input.mouse(2) then
        view.panX, view.panY = view.panX+dx, view.panY+dy
    elseif click or self.placing and input.mouse(0) and (dx ~= 0 or dy ~= 0) then
        if self:place(x,y,self.placing) then self.placing = true end
    end
    view.zoom = clamp(view.zoom + input.wheel()*(view.zoom >= 1 and 0.12 or 0.06),0,1.8)
end

return function(self)
    local editor, pressed = self.editor, input.pressed
    local view, d = editor.preview, self.design
    local l, x, y = self:layout(), input.position()
    local click = input.clicked(0)
    if pressed(key.escape) or click and UI.hit(l.back,x,y) then return editor:finish() end
    if click and UI.hit(self.confirm and l.confirm or l.next,x,y) then return self:save() end
    if self.clinic then
        if input.mouse(1) then view.player.yaw = view.player.yaw + input.delta()*0.011 end
        return
    end
    if pressed(key.enter) then return self:save() end
    if pressed(key.backspace) or pressed(key.delete) then return self:edit("remove") end
    if pressed(string.byte("Z")) then return self:undo() end
    if pressed(string.byte("Q")) then return self:focus(self.region-1) end
    if pressed(string.byte("E")) then return self:focus(self.region+1) end
    if pressed(key.tab) then return self:focus(Layout.starts[self.group%#Layout.tabs+1]) end
    if pressed(key.left) or pressed(key.right) then
        return self:edit("motif",(d.motif+(pressed(key.left) and -2 or 0))%64+1)
    end
    if pressed(key.up) or pressed(key.down) then
        return self:edit("size",clamp(d.size+(pressed(key.up) and 1 or -1),12,350))
    end
    if not input.mouse(0) then self.placing, self.slider = nil, nil end
    if self.slider then return slider(self,l,self.slider,x,true) end
    if pressed(key.space) or click and UI.hit(l.zoom,x,y) then
        view.zoom, view.panX, view.panY = view.zoom > 0.5 and 0 or 1, 0, 0
        return
    end
    if pressed(string.byte("V")) or click and UI.hit(l.outfit,x,y) then
        self.outfit = not self.outfit
        return self:preview()
    end
    if click and self.group == 2 then
        for i,r in ipairs(l.views) do if UI.hit(r,x,y) then return self:contour(i) end end
    end
    if x < l.stage then return stage(self,x,y,click) end
    local wheel = input.wheel()
    if wheel ~= 0 and y > l.page.y and y < l.dye.y then
        self.page = (self.page + (wheel > 0 and -2 or 0))%8 + 1
        return
    end
    if not click then return end
    if UI.hit(l.remove,x,y) then
        if x > l.remove.cx then return self:undo() end
        return self:edit("remove")
    end
    local by = x < l.region.cx and -1 or 1
    if UI.hit(l.region,x,y) then return self:focus(self.region+by) end
    if UI.hit(l.page,x,y) then self.page = (self.page+by-1)%8+1 return end
    for i,r in ipairs(l.tabs) do if UI.hit(r,x,y) then return self:focus(Layout.starts[i]) end end
    for i,r in ipairs(l.tiles) do if UI.hit(r,x,y) then return self:edit("motif", (self.page-1)*8+i) end end
    for i,r in ipairs(l.colors) do if UI.hit(r,x,y) then return self:edit("dye",i) end end
    for i,r in ipairs(l.controls) do
        if UI.hit(r,x,y) then self.slider = i return slider(self,l,i,x,false) end
    end
end
