local Look = require("games.linden.character.look")
local History = {}
History.__index = History

local function snapshot(editor)
    return {
        code = Look.encode(editor.draft), template = editor.template,
        custom = editor.custom and Look.encode(editor.custom),
        page = editor.page, section = editor.section, row = editor.row,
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
    if editor.page ~= entry.page or editor.section ~= entry.section then
        editor.section = entry.section
        editor:select(entry.page)
    end
    editor.row = entry.row
end

return History
