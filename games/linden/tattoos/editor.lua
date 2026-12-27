local Ink = require("games.linden.tattoos.codec")
local Layout = require("games.linden.tattoos.layout")
local Studios = require("games.linden.tattoos.studios")
local Look = require("games.linden.character.look")
local Studio = {layout = Layout.new, draw = require("games.linden.tattoos.panel"), control = require("games.linden.tattoos.input")}
Studio.__index = Studio
local errors = {denied="Nur im Studio im Stehen möglich.", busy="Kurz warten, dann erneut speichern.",
    invalid="Dieses Motiv ist ungültig.", error="Speichern fehlgeschlagen. Bitte erneut versuchen."}

function Studio.new(editor, id, code)
    local designs = assert(Ink.decode(code))
    local self = setmetatable({editor=editor, id=id, name=Studios[id].name,
        designs=designs, original=code, page=id == 1 and 1 or 3, history={}}, Studio)
    self:focus(next(designs) or 29)
    return self
end

-- The preview outfit and uncovered head never enter the character or wardrobe packet.
function Studio:preview()
    local editor, region = self.editor, self.region
    local player = editor.preview.player
    player.studio, player.region, player.ink = not self.outfit, region, Ink.encode(self.designs)
    if not self.outfit then
        local look = Look.decode(Look.encode(editor.draft))
        look.hat, look.glasses, look.mask, look.jacket = 1, 1, 1, 1
        if region <= 19 then look.hair = 9 end
        self.draft = look
    else
        self.draft = editor.draft
    end
    editor.error = nil
end

function Studio:focus(region)
    self.region = (region-1)%#Ink.regions + 1
    local view, design = Ink.regions[self.region], self.designs[self.region]
    local preview = self.editor.preview
    preview.region, preview.player.yaw, preview.zoom = view, view.yaw, 1
    for i, first in ipairs(Layout.starts) do if self.region >= first then self.group = i end end
    if design then self.page = math.ceil(design.motif/8) end
    self:preview()
end

function Studio:edit(field, value)
    local current = self.designs[self.region]
    if not current and field ~= "motif" or current and current[field] == value and field ~= "remove" then return end
    local undo = self.history
    undo[#undo+1] = {self.region, self.editor.preview.player.ink}
    if #undo > 64 then table.remove(undo, 1) end
    if field == "remove" then
        self.designs[self.region] = nil
    else
        local design = current or Ink.default()
        design[field] = value
        self.designs[self.region] = design
        self.page = math.ceil(design.motif/8)
    end
    self:preview()
end

function Studio:undo()
    local previous = table.remove(self.history)
    if not previous then return end
    self.designs = Ink.decode(previous[2])
    self:focus(previous[1])
end

function Studio:save()
    local code = self.editor.preview.player.ink
    if code == self.original then return self.editor:finish() end
    self.editor.pending, self.send = true, true
end

function Studio:sync(session, me)
    local inbox = session.inbox
    if self.send then
        inbox.studio, self.send = nil, false
        session:action("app ink " .. self.editor.preview.player.ink)
    elseif self.editor.pending and inbox.studio then
        local status = inbox.studio
        inbox.studio, self.editor.pending = nil, nil
        if status == "saved" then return self.editor:finish() end
        self.editor.error = errors[status] or errors.error
    elseif me and not self.editor.pending and Studios.at(me) ~= self.id then
        self.editor:finish()
    end
end

return Studio
