local Look = require("games.linden.character.look")
local History = {}
History.__index = History

local function snapshot(editor)
    return {
        code = Look.encode(editor.draft), template = editor.template,
        custom = editor.custom and Look.encode(editor.custom),
        page = editor.page, section = editor.section, row = editor.row,
        yaw = editor.preview.player.yaw, zoom = editor.preview.zoom,
    }
end

function History.new()
    return setmetatable({past = {}, future = {}}, History)
end

-- A continuous drag or one roll of the dice counts as a single edit.
function History:record(editor)
    if editor.drag and self.drag == editor.drag then return end
    self.drag, self.future = editor.drag, {}
    if #self.past == 40 then table.remove(self.past, 1) end
    self.past[#self.past + 1] = snapshot(editor)
end

function History:step(editor, undo)
    local source, target = self.future, self.past
    if undo then source, target = target, source end
    local entry = table.remove(source)
    if not entry then return end
    target[#target + 1] = snapshot(editor)
    editor.drag, self.drag = nil, nil
    editor.draft, editor.template = Look.decode(entry.code), entry.template
    editor.custom = entry.custom and Look.decode(entry.custom)
    local changed = editor.page ~= entry.page or editor.section ~= entry.section
    local view = editor.preview.view
    if changed then editor:select(entry.page, entry.section) end
    editor:choose(entry.row)
    if changed or view ~= editor.preview.view then
        editor.preview.player.yaw, editor.preview.zoom = entry.yaw, entry.zoom
    end
end

return History
