local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local clamp = function(n, lo, hi) return math.max(lo, math.min(hi, n)) end

local function step(editor, row, by)
    local n, limit = editor.draft[row.id], Look.limits[row.id]
    local value = row.kind == "slider" and clamp(n + by, 1, limit) or (n + by - 1) % limit + 1
    editor.draft[row.id] = value
    if by ~= 0 and row.id == "glasses" then editor.preview.zoom = 1 end
    if by ~= 0 and row.id == "outfit" then editor.preview.zoom = 0 end
end

local function mouseRow(editor, row, x)
    if row.kind == "segments" then
        editor.draft[row.id] = math.floor((x - row.x) * #row.options / row.w) + 1
    elseif row.kind == "stepper" then
        step(editor, row, x < row.cx and -1 or 1)
    elseif row.kind == "swatches" then
        local first = row.x + row.radius + 3
        local index = math.floor((x - first) / row.gap + 0.5) + 1
        if index >= 1 and index <= #row.options and math.abs(x - first - (index - 1) * row.gap) <= row.radius + 4 then
            editor.draft[row.id] = index
        end
    else
        editor.drag = row.id
        editor.draft[row.id] = clamp(math.floor((x - row.x) / row.w * 8 + 1.5), 1, 9)
    end
end

local function click(editor, layout, x, y)
    local function hit(r) return Layout.contains(r, x, y) end
    editor.keyboard = false
    if hit(layout.save) then return editor:save() end
    if hit(layout.cancel) then return editor:cancel() end
    if hit(layout.random) then return editor:randomize() end
    if hit(layout.zoom) then
        editor.preview.zoom = x < layout.zoom.cx and 1 or 0
    elseif x < layout.stage then
        editor.drag = "turn"
    else
        for i, tab in ipairs(layout.tabs) do
            if hit(tab) then return editor:select(i) end
        end
        for i, row in ipairs(layout.rows) do
            if hit(row) then
                editor.row = i
                return mouseRow(editor, row, x)
            end
        end
    end
end

local function direction(positive, negative, held)
    local check = held and input.down or input.pressed
    return (check(positive) and 1 or 0) - (check(negative) and 1 or 0)
end

return function(editor, dt)
    if not window.focused() then editor.drag = nil return end
    if input.pressed(key.escape) then return editor:cancel() end
    if input.pressed(key.enter) then return editor:save() end
    if input.pressed(key.tab) then
        editor.keyboard = true
        return editor:select(editor.page % #Layout.tabs + 1)
    end
    local preview, layout = editor.preview, Layout.new(editor.page)
    if input.pressed(key.space) then preview.zoom = preview.zoom < 0.5 and 1 or 0 end
    local ystep, xstep = direction(key.down, key.up), direction(key.right, key.left)
    if ystep ~= 0 or xstep ~= 0 then
        editor.keyboard = true
        editor.row = (editor.row - 1 + ystep) % #layout.rows + 1
        step(editor, layout.rows[editor.row], xstep)
    end
    local x, y = input.position()
    local turn = direction(string.byte("D"), string.byte("A"), true) * dt * 2.2
    if input.clicked(0) then return click(editor, layout, x, y) end
    if not input.mouse(0) then editor.drag = nil end
    if editor.drag == "turn" then
        turn = turn + input.delta() * 0.011
    elseif editor.drag then
        mouseRow(editor, layout.rows[editor.row], x)
    end
    preview.player.yaw = (preview.player.yaw + turn) % (2 * math.pi)
    preview.zoom = clamp(preview.zoom + input.wheel() * 0.12, 0, 1)
end
