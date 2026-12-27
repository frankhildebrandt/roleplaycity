local Layout = require("games.linden.editor.layout")
local clamp = function(n, lo, hi) return math.max(lo, math.min(hi, n)) end

local function step(editor, row, by)
    if by == 0 then return end
    local n, limit = editor.draft[row.id] or editor.template, row.count
    local value = row.kind == "slider" and clamp(n + by, 1, limit) or (n + by - 1) % limit + 1
    editor:set(row.id, value)
end

local function mouseRow(editor, row, x)
    if row.kind == "segments" then
        editor:set(row.id, math.floor((x - row.x) * row.count / row.w) + 1)
    elseif row.kind == "stepper" then
        step(editor, row, x < row.cx and -1 or 1)
    elseif row.kind == "swatches" then
        local first = row.x + row.radius + 3
        local index = math.floor((x - first) / row.gap + 0.5) + 1
        if index >= 1 and index <= #row.options and math.abs(x - first - (index - 1) * row.gap) <= row.radius + 4 then
            editor:set(row.id, index)
        end
    else
        editor.drag = editor.drag or {}
        local value = math.floor((x - row.x) / row.w * (row.count - 1) + 1.5)
        editor:set(row.id, clamp(value, 1, row.count))
    end
end

local function click(editor, layout, x, y)
    local function hit(r) return Layout.contains(r, x, y) end
    editor.keyboard, editor.drag = false, nil
    if hit(layout.undo) then return editor.history:step(editor, true) end
    if hit(layout.redo) then return editor.history:step(editor, false) end
    if hit(layout.save) then return editor:save() end
    if hit(layout.cancel) then return editor:cancel() end
    if hit(layout.random) then return editor:randomize() end
    for i, area in ipairs(layout.angles) do
        if hit(area) then return editor.preview:angle(i) end
    end
    if hit(layout.zoom) then
        editor.preview.zoom = x < layout.zoom.cx and 1 or 0
    elseif x < layout.stage then
        editor.drag = "turn"
    else
        for i, tab in ipairs(layout.tabs) do
            if hit(tab) then return editor:select(i) end
        end
        for i, section in ipairs(layout.sections) do
            if hit(section) then return editor:focus(i) end
        end
        for i, row in ipairs(layout.rows) do
            if hit(row) then
                editor:choose(i)
                if y >= row.y then
                    mouseRow(editor, row, x)
                elseif editor.page == 5 then
                    editor.preview.zoom = 1
                end
                return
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
    if input.pressed(string.byte("Z")) then return editor.history:step(editor, true) end
    if input.pressed(string.byte("Y")) then return editor.history:step(editor, false) end
    if input.pressed(key.tab) then
        editor.keyboard = true
        local by = input.down(key.shift) and -1 or 1
        if editor.mode == "shop" then
            return editor:focus((editor.section - 1 + by) % #Layout.new(5, editor.section).sections + 1)
        end
        local count = editor.mode == "salon" and 4 or #Layout.tabs
        return editor:select((editor.page - 1 + by) % count + 1)
    end
    local preview, layout = editor.preview, Layout.new(editor.page, editor.section)
    if #layout.sections > 0 then
        local by = direction(string.byte("E"), string.byte("Q"))
        if by ~= 0 then
            editor.keyboard = true
            return editor:focus((editor.section - 1 + by) % #layout.sections + 1)
        end
    end
    if editor.page == 3 and input.pressed(string.byte("F")) then preview:angle(3) end
    if input.pressed(key.space) then preview.zoom = preview.zoom < 0.5 and 1 or 0 end
    local ystep, xstep = direction(key.down, key.up), direction(key.right, key.left)
    if ystep ~= 0 or xstep ~= 0 then
        editor.keyboard, editor.drag = true, nil
        editor:choose((editor.row - 1 + ystep) % #layout.rows + 1)
        step(editor, layout.rows[editor.row], xstep)
    end
    local x, y = input.position()
    local rightClick, reset = input.clicked(1), input.pressed(string.byte("R"))
    if rightClick or reset then
        for i, row in ipairs(layout.rows) do
            if row.reset and (rightClick and Layout.contains(row, x, y) or reset and editor.row == i) then
                editor:choose(i)
                editor.drag = nil
                return editor:set(row.id, row.reset)
            end
        end
    end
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
