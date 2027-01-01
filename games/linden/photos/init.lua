local Camera = require("games.linden.photos.camera")
local Controls = require("games.linden.photos.controls")
local Darkroom = require("games.linden.photos.darkroom")
local Draw = require("games.linden.photos.draw")
local Exposure = require("games.linden.photos.exposure")
local Focus = require("games.linden.photos.focus")
local Layout = require("games.linden.photos.layout")
local Print = require("games.linden.photos.print")
local Settings = require("games.linden.photos.settings")
local quality = require("games.linden.photos.quality")
local Photo = {}
Photo.__index = Photo

function Photo.new(fonts)
    return setmetatable({fonts=fonts, size=3, ultra=true, factor=4, hide=false,
                         settings=Settings.new(), field=Settings.fields.stop.index}, Photo)
end

function Photo:shareable(session)
    local sender = session.photos
    return self.reviewed and self.last and self.last.share and sender and not sender.key
        and not session.closed and session.inbox and session.inbox.admin
        and (not self.sent or self.sent.status~="sent" and self.sent.status~="unknown")
end

local function live(client)
    local s = client.session
    return not s.closed and s.players[s.id] and s.inbox and not s.inbox.paused
        and not (client.hud and client.hud.device) and not (client.editor and client.editor.active)
        and not (client.gestures and client.gestures.active) and not client.settings.active
        and not (client.pause and client.pause.page)
end

local function restore(self, client)
    if self.shot then Exposure.release(self.shot) end
    client.scene.photoCamera, client.scene.still, client.scene.hidden = nil, nil, nil
    if self.original then
        client.scene:configure(self.original)
        self.original = nil
    end
    if client.scene.lens then client.scene.lens.eye = nil end
end

function Photo:close(client)
    restore(self, client)
    self.mode, self.shot, self.message, self.reviewed, self.camera = nil, nil, nil, nil, nil
    self.print, self.aim = nil, nil
end

local function notify(self, text)
    self.toast, self.untilTime = text, clock.now()+4
end

local function unrestricted(client)
    return client.sim ~= nil or not not client.session.inbox.admin
end

-- Poll only while the encoder owns a frame. A closed finder never reopens itself.
function Photo:update(client)
    local session = client.session
    if self.session and self.session ~= session then
        self:close(client)
        self.last, self.sent, self.toast, self.darkroom = nil, nil, nil, nil
    end
    self.session = session
    if (self.mode or self.shot) and not live(client) then self:close(client) end
    if self.unrestricted and self.camera and not unrestricted(client) then
        if self.mode=="finder" then
            self:close(client)
            notify(self, "Freier Flug beendet. Du kannst im Umkreis von 10 m fotografieren.")
        else self.camera = nil end
    end
    if self.mode=="confirm" and (not self:shareable(session) or not window.focused()) then self.mode="review" end
    if self.toast and clock.now() >= self.untilTime then self.toast = nil end
    if self.sent and self.sent.status~=self.status then
        self.status = self.sent.status
        if not self.sent.key and self.mode~="review" then notify(self, Draw.status(self.sent)) end
    end
    local saved = self.darkroom and self.darkroom:update(self.mode=="review" or self.mode=="confirm")
    if saved then notify(self, saved) end
    if not self.pending then return end
    local path,w,h,share = pictures.result()
    if pictures.busy() then return end
    self.pending = nil
    if self.pendingSession ~= session then self.pendingSession = nil return end
    self.pendingSession = nil
    if path=="" then
        self:close(client)
        notify(self, "Speichern fehlgeschlagen. Prüfe deinen Bilderordner.")
        return
    end
    self.last = {path=path,w=w,h=h,share=share}
    self.darkroom = share and Darkroom.new() or nil
    if self.mode=="saving" then self.mode = "review"
    else notify(self, ("Gespeichert   ·   %d × %d   ·   F6 Vorschau"):format(w,h)) end
end

function Photo:act(client, action)
    local session = client.session
    if action=="close" then self:close(client) return end
    if self.mode=="confirm" then
        if action=="back" then self.mode = "review"
        elseif action=="post" and self:shareable(session) and self.darkroom:settled() and clock.now() >= self.armed then
            self.mode = "review"
            if session.photos:start(session, pictures.attachment(), clock.now()) then
                self.sent, self.status = session.photos, nil
            else self.message = "Die Kopie konnte nicht gesendet werden." end
        end
        return
    end
    if self.mode=="review" then
        if action=="share" and self:shareable(session) and self.darkroom:settled() then
            self.mode, self.armed = "confirm", clock.now()+0.4
        elseif action=="save" and self.darkroom then self.darkroom:save()
        elseif action=="redo" then self.mode, self.message, self.toast = "finder", nil, nil end
        return
    end
    if self.pending or self.shot then return end
    if action=="last" and self.last then
        restore(self, client)
        self.mode, self.message, self.reviewed, self.toast = "review", nil, false, nil
    elseif action=="finder" then self.mode, self.toast = "finder", nil
    elseif action=="shutter" or action=="quick" then
        if session.photos and session.photos.key then
            local message = "Das vorige Bild wird gerade übertragen."
            notify(self, message)
            return
        end
        self.shot = Exposure.new(action=="quick", self.size, self.ultra, self.factor)
        self.sent, self.message, self.toast = nil, nil, nil
    elseif action=="hide" then self.hide = not self.hide
    elseif action=="ultra" then self.ultra = not self.ultra
    elseif action=="factor" and window.photoTarget then
        self.factor = not self.ultra and 4 or self.factor==4 and 1 or self.factor*2
        self.ultra = true
    elseif action=="reset" then self.camera = nil
    elseif type(action)=="number" then self.size = action end
end

function Photo:control(client, dt)
    if not window.focused() then return self.mode end
    local pressed = input.pressed
    if not self.mode then
        if not live(client) then return false end
        if self.pending and pressed(key.f6) then self.mode = "saving"
        elseif pressed(key.f12) then self:act(client,"quick")
        elseif pressed(key.f6) then self:act(client,self.toast and self.last and "last" or "finder")
        else return false end
        return true
    end
    if pressed(key.escape) or pressed(key.f6) then
        self:act(client,self.mode=="confirm" and "back" or "close")
    elseif not self.shot and not self.pending then
        if self.mode=="review" and self.darkroom and self.darkroom:control(Layout.new()) then return true end
        local x, y = input.position()
        local ready = self.mode=="finder" and self.camera and self.print
        if input.clicked(0) then
            if not ready or not Controls.click(self, x, y) then self:act(client,Layout.click(self.mode,x,y)) end
        elseif self.mode=="finder" then
            if ready then self.camera:control(client.camera, dt, Controls.update(self)) end
            if pressed(key.enter) or pressed(key.f12) then self:act(client,"shutter")
            elseif pressed(string.byte("H")) then self:act(client,"hide")
            elseif pressed(string.byte("U")) then self:act(client,"ultra")
            elseif pressed(string.byte("B")) then self:act(client,"factor")
            elseif pressed(string.byte("R")) then self:act(client,"reset")
            elseif pressed(key.tab) then self:act(client,"last")
            else
                for i=1,3 do if pressed(48+i) then self:act(client,i) end end
            end
        elseif self.mode=="review" and (pressed(key.enter) or pressed(key.tab)) then self:act(client,"redo") end
    end
    return true
end

function Photo:prepare(client, player)
    if self.mode=="finder" then
        if not self.camera then
            local source = client.camera
            if not source.eye then source:place(client.world, player) end
            local fov = (client.scene.graphics or {}).fov or client.scene.style.fov
            self.camera = Camera.new(source, math.min(100, fov+(source.widen or 0)))
        end
        if self.ultra and not self.original then
            self.original = client.scene.graphics
            client.scene:configure(quality(client.settings))
        elseif not self.ultra and self.original then restore(self,client) end
        self.unrestricted = unrestricted(client)
        if not client.scene.still then
            local avatar = client.scene.avatars[player.id]
            local w, h = window.size()
            self.camera:place(client.world, player, self.unrestricted, avatar and avatar.motion, w/math.max(h,1))
        end
        client.scene.photoCamera = self.camera
        client.scene.hidden = self.hide and player.id or nil
        if not client.scene.still then
            self.print = Print.new(self.settings, client.scene, self.camera, player.id)
            self.print:frame(client.scene.renderer, self.camera, self.settings.peaking and not self.shot)
            if self.aim then client.scene.renderer:aimRange(self.aim.x, self.aim.y) end
        end
    end
    if self.shot then
        Exposure.prepare(self.shot, client, self.camera and self.print and self.print.developed and self.print or nil)
        return not self.shot.quick and not self.shot.ready
    end
end

-- Whether the picture collects many frames, which only the graphics card of Ultra can do.
function Photo:sampled()
    return self.ultra and window.photoTarget ~= nil
end

-- The frame is drawn, so the camera learns what lies below the chosen point.
local function aimed(self, client)
    if self.aim then
        local own = client.session.id
        self.settings.focus, self.aim = Focus.pick(client.scene, self.camera, self.aim, own), nil
        self.field = Settings.fields.focus.index
    end
    self.print:mark(client.scene.renderer)
end

function Photo:expose(client)
    if self.shot then Exposure.expose(self.shot)
    elseif self.mode=="finder" and self.print then aimed(self, client) end
end

function Photo:finish(client)
    local shot = self.shot
    if not shot or not Exposure.finish(shot) then return end
    restore(self, client)
    self.shot, self.reviewed = nil, nil
    if not shot.ok then notify(self,"Aufnahme fehlgeschlagen.") return end
    self.pending, self.pendingSession, self.last = true, client.session, nil
    if not shot.quick then self.mode="saving" end
end

function Photo:render(session)
    if self.shot then
        if self.shot.camera then Draw.progress(self.fonts, self.shot) end
        return
    end
    if self.mode=="finder" then Draw.finder(self)
    elseif self.mode=="saving" then Draw.toast(self.fonts.bold, "Foto wird gespeichert …", nil, 15)
    else Draw.review(self, session) end
end

function Photo:notice()
    if self.toast then Draw.toast(self.fonts.bold,self.toast,nil,15) end
end

return Photo
