local Roles = require("games.linden.editor.roles")
local Catalog = require("games.linden.editor.catalog")
local Closure = require("games.linden.editor.coat_closure")
local Layout = require("games.linden.editor.layout")
local Dressing = require("games.linden.editor.dressing")
local GearSlots = require("games.linden.editor.gear_slots")
local WardrobeView = require("games.linden.editor.wardrobe_view")
local Inventory = require("games.linden.economy.ui")
local Slots = require("games.linden.editor.slots")
local clamp = function(n, lo, hi) return math.max(lo, math.min(hi, n)) end

local function step(editor, row, by)
    if by == 0 then return end
    local n, limit = Dressing.value(editor.draft, row.id) or editor.template, row.count
    local value = row.kind == "slider" and clamp(n + by / (row.precision or 1), 1, limit) or (n + by - 1) % limit + 1
    while row.allows and not row.allows(value) do value = (value + by - 1) % limit + 1 end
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
        local scale = row.precision or 1
        local pad = row.inset
        local t = clamp((x - row.x - pad) / (row.w - 2 * pad), 0, 1)
        local range = (row.count - 1) * scale
        editor:set(row.id, 1 + math.floor(t * range + 0.5) / scale)
    end
end

local function history(editor, undo)
    local target = editor.picker or editor
    editor.drag = nil
    target.history:step(target, undo)
end

local function click(editor, layout, x, y)
    local function hit(r) return Layout.contains(r, x, y) end
    editor.keyboard, editor.drag = false, nil
    if GearSlots.click(editor, layout, x, y) then return end
    if layout.pockets and hit(layout.pockets) then
        editor.inventory = Inventory.new(editor)
        return
    end
    if hit(layout.undo) then return history(editor, true) end
    if hit(layout.redo) then return history(editor, false) end
    if hit(layout.save) then return editor:save() end
    if hit(layout.cancel) then return editor:cancel() end
    for i, area in ipairs(layout.angles) do
        if hit(area) then return editor.preview:angle(i) end
    end
    if hit(layout.zoom) then
        editor.preview.zoom = x < layout.zoom.cx and 1 or 0
    elseif x < layout.stage then
        editor.drag = "turn"
    elseif editor.picker then
        return editor.picker:click(layout, x, y)
    else
        if layout.roles and hit(layout.roles) then
            local bar = layout.roles
            if x < bar.x + bar.h then return Roles.move(editor, -1) end
            if x > bar.x + bar.w - bar.h then return Roles.move(editor, 1) end
            return editor:gallery()
        end
        if hit(layout.random) then
            if editor.sheet then return editor.profile.reset and editor:confirmReset() end
            return editor.mode ~= "shop" and editor:randomize()
        end
        if layout.pick and hit(layout.pick) then return editor:browse(1) end
        for i, tab in ipairs(layout.tabs) do
            if hit(tab) then return editor:select(i) end
        end
        if editor.page == 5 and editor.rack then return editor.rack:click(layout, x, y) end
        for i, section in ipairs(layout.sections) do
            if hit(section) then return editor:focus(section.target or i) end
        end
        for _, area in ipairs(layout.zones or {}) do
            if hit(area) then return editor:shift(area.zone) end
        end
        for i, row in ipairs(layout.rows) do
            if hit(row) then
                if row.clear and hit(row.clear) then
                    editor:choose(i)
                    return editor:set(row.id, row.reset)
                end
                if row.open and (hit(row.open) or y < row.y and (not row.clear or x > row.cx + row.w * 0.04)) then
                    return editor:browse(i)
                end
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

local function rows(editor, layout, x, y)
    local ystep, xstep = direction(key.down, key.up), direction(key.right, key.left)
    if ystep ~= 0 or xstep ~= 0 then
        editor.keyboard, editor.drag = true, nil
        editor:choose((editor.row - 1 + ystep) % #layout.rows + 1)
        step(editor, layout.rows[editor.row], xstep)
    end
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
end

-- Move between the places on the figure. Tab only stays with the pages while creating a character, and opens the pockets
-- from the own clothes.
local function garments(editor, layout)
    local function pressed(name) return input.pressed(string.byte(name)) end
    local sheet = editor.sheet
    local by = direction(string.byte("E"), string.byte("Q"))
    if sheet and editor.economy and input.pressed(key.tab) then
        editor.inventory = Inventory.new(editor)
        return true
    end
    if input.pressed(key.tab) and #layout.tabs == 0 then by = input.down(key.shift) and -1 or 1 end
    if by ~= 0 then
        editor.keyboard = true
        editor:visit(Slots.next(editor.section, by))
        return true
    end
    for i, section in ipairs(layout.sections) do
        if input.pressed(string.byte(i)) then
            editor:focus(section.target)
            return true
        end
    end
    if pressed("X") and layout.zones and #layout.zones > 1 then
        for i, area in ipairs(layout.zones) do
            if area.selected then return editor:shift(layout.zones[i % #layout.zones + 1].zone) or true end
        end
    elseif pressed("F") then
        editor:browse(editor.row)
    elseif sheet and editor.profile.reset and pressed("N") then
        editor:confirmReset()
    else
        return false
    end
    return true
end

return function(editor, dt)
    if input.pressed(key.escape) or editor.sheet and input.pressed(string.byte("P")) then return editor:cancel() end
    if input.pressed(key.enter) then return editor:save() end
    if input.pressed(string.byte("Z")) then return history(editor, true) end
    if input.pressed(string.byte("Y")) then return history(editor, false) end
    local preview, layout = editor.preview, editor:layout()
    if editor.page == 5 and not editor.picker and garments(editor, layout) then return end
    if layout.roles and input.pressed(string.byte("G")) then return editor:gallery() end
    if layout.roles and input.pressed(string.byte("T")) then
        return Roles.move(editor, input.down(key.shift) and -1 or 1)
    end
    if layout.closure and input.pressed(string.byte("V")) then return Closure.toggle(editor) end
    if not editor.picker and input.pressed(key.tab) then
        editor.keyboard = true
        local by = input.down(key.shift) and -1 or 1
        local count = editor.mode == "salon" and 4 or #Layout.tabs
        return editor:select((editor.page - 1 + by) % count + 1)
    end
    if editor.page < 5 and #layout.sections > 0 then
        local by = direction(string.byte("E"), string.byte("Q"))
        if by ~= 0 then
            editor.keyboard = true
            return editor:focus((editor.section - 1 + by) % Catalog.sectionCount(editor.page) + 1)
        end
    end
    if editor.page == 3 and input.pressed(string.byte("F")) then preview:angle(3) end
    if editor.page == 4 then
        local list = not editor.picker and input.pressed(string.byte("F")) and editor:listed()
        if list then return editor:browse(list) end
        if input.pressed(string.byte("1")) then preview:angle(1) end
        if input.pressed(string.byte("2")) then preview:angle(2) end
        if input.pressed(string.byte("3")) then preview:angle(3) end
    end
    if input.pressed(key.space) then preview.zoom = preview.zoom < 0.5 and 1 or 0 end
    local x, y = input.position()
    if WardrobeView.control(editor, layout, x, y) then return end
    if input.clicked(1) and GearSlots.click(editor, layout, x, y, true) then return end
    if input.clicked(0) then return click(editor, layout, x, y) end
    local list = editor.picker or editor.page == 5 and editor.rack
    if list then list:control(layout, x) else rows(editor, layout, x, y) end
    local turn = direction(string.byte("D"), string.byte("A"), true) * dt * 2.2
    if not input.mouse(0) then editor.drag = nil end
    if editor.drag == "turn" then
        turn = turn + input.delta() * 0.011
    elseif editor.drag then
        mouseRow(editor, layout.rows[editor.row], x)
    end
    preview.player.yaw = (preview.player.yaw + turn) % (2 * math.pi)
    if not list or x < layout.stage then
        preview.zoom = clamp(preview.zoom + input.wheel() * 0.12, 0, 1)
    end
end
