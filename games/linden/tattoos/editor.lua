local Catalog = require("games.linden.tattoos.catalog")
local Camera = require("games.linden.tattoos.camera")
local Ink = require("games.linden.tattoos.codec")
local Layer = require("games.linden.tattoos.layer")
local Layout = require("games.linden.tattoos.layout")
local Studios = require("games.linden.tattoos.studios")
local Fitting = require("games.linden.tattoos.fitting")
local pick = require("games.linden.tattoos.pick")
local Studio = {layout = Layout.new, draw = require("games.linden.tattoos.panel"), control = require("games.linden.tattoos.input")}
Studio.__index = Studio
local errors = {denied="Hier im Stehen und außer Dienst möglich.", busy="Kurz warten, dann erneut versuchen.",
    stale="Stand geändert. Bitte neu öffnen.", invalid="Ungültiges Motiv.", error="Speichern fehlgeschlagen."}

function Studio.new(editor, id, original)
    local clinic = id == 0
    local self = setmetatable({editor=editor, id=id, clinic=clinic, original=original,
        count=original.count+#original.base/7, name=clinic and "Klinik Lindenholm" or Studios.get(id).name,
        design={body=editor.draft.body, motif=id == 1 and 33 or 49, dye=9, size=105, angle=0, strength=100, wrap=false},
        history={}, page=id == 1 and 5 or 7, fitting=Fitting.new(editor.draft)}, Studio)
    self:focus(11)
    if clinic then editor.preview.zoom = 0 end
    return self
end

-- Both views support placement. Only the displayed clothing changes.
function Studio:wear(outfit)
    if self.clinic and outfit then return end
    self.outfit, self.editor.drag, self.covered = outfit, nil, nil
    local player = self.editor.preview.player
    player.studio, player.region = not outfit, self.region
    if outfit then
        self.draft = self.fitting:selection()
    else
        local view = setmetatable({hat=1, headwear=1, glasses=1, eyewear=1, mascotHead=2, mask=1, jacket=1}, {__index=self.editor.draft})
        if self.region <= 19 then view.hair = 9 end
        self.draft = view
    end
    self.editor.error = nil
end

function Studio:toggle(index)
    if not self.clinic and self.fitting:toggle(index) then self:wear(true) end
end

-- Original layers are immutable. Undo and discard only ever replace the pending design.
function Studio:preview()
    local editor = self.editor
    local player = editor.preview.player
    local layer = Layer.encode(self.design)
    if layer ~= self.layer then
        self.layer, player.ink = layer, self.original
        if layer then
            local draft = InkCanvas.new()
            assert(draft:append(layer))
            player.ink = {original=self.original, base=self.original.base, canvas=self.original.canvas, draft=draft}
        end
    end
    editor.error = nil
end

function Studio:focus(region)
    self.region = (region-1)%#Ink.regions + 1
    local view = Ink.regions[self.region]
    local preview = self.editor.preview
    preview.region, preview.player.yaw = view, view.yaw
    Camera.reset(preview, 1)
    for i, first in ipairs(Layout.starts) do if self.region >= first then self.group = i end end
    self:wear(self.outfit)
end

function Studio:remember()
    local copy = {}
    for key, value in pairs(self.design) do copy[key] = value end
    self.history[#self.history+1] = copy
    if #self.history > 64 then table.remove(self.history, 1) end
end

function Studio:place(x, y)
    if self.clinic then return end
    local face, u, v, covered = pick(self.editor.preview, x, y)
    if not face then return end
    self.covered = covered
    local d = self.design
    if face == d.face and d.u == u and d.v == v then return end
    self:remember()
    d.face, d.u, d.v = face, u, v
    self:preview()
    return true
end

function Studio:edit(field, value, dragging)
    local d = self.design
    if self.clinic or field == "wrap" and not Layer.canWrap(d.motif) then return end
    if field == "motif" then self.page = Catalog.pages[value] end
    if field ~= "remove" and d[field] == value then return end
    if not dragging then self:remember() end
    if field == "remove" then
        d.face, d.u, d.v, self.covered = nil, nil, nil, nil
    else
        d[field] = value
        if field == "motif" then
            d.wrap = Layer.canWrap(value) and d.wrap or false
            d.size = Catalog.sizes[value] or (d.size > Layer.maximum(value) and 105 or d.size)
        end
    end
    self:preview()
    return true
end

-- Selecting a category is reversible navigation. Only an explicit band shortcut edits the draft.
function Studio:browse(page, band)
    self.slider, self.editor.drag = nil, nil
    if not self.catalogue then
        self.catalogue = self.page
        return
    end
    self.catalogue = nil
    if band then
        local changed = self:edit("motif", band)
        self:edit("wrap", true, changed)
    elseif page then
        self.page = page
    end
end

function Studio:undo()
    local previous = table.remove(self.history)
    if not previous then return end
    self.design, self.page, self.covered = previous, Catalog.pages[previous.motif], nil
    self:preview()
end

function Studio:save()
    if self.clinic then
        if self.count == 0 then return self.editor:finish() end
        if not self.confirm then self.confirm = true return end
    elseif not self.layer then
        self.editor.error = "Klicke zuerst auf die Figur."
        return
    end
    self.editor.pending, self.send = true, true
end

function Studio:sync(session, me)
    local inbox, editor = session.inbox, self.editor
    if self.editor.pending and not self.send and inbox.studioToken == self.original.token and inbox.studio then
        local status = inbox.studio
        inbox.studio, editor.pending = nil, nil
        if status == "saved" then return editor:finish() end
        editor.error = errors[status] or errors.error
        self.confirm = nil
    end
    if not me or not Studios.ready(me) or (self.clinic and not Studios.clinic(me))
        or (not self.clinic and Studios.at(me) ~= self.id) or inbox.ink[me.id] ~= self.original then
        return editor:finish()
    end
    if self.send then
        inbox.studio, self.send = nil, false
        local action = self.clinic and "erase ALL" or self.id .. " " .. self.layer
        session:action(("app ink %d %.0f %s"):format(self.original.token, self.original.count, action))
    end
end

return Studio
