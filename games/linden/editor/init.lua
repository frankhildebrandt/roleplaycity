local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")
local Catalog = require("games.linden.editor.catalog")
local History = require("games.linden.editor.history")
local HairPicker = require("games.linden.editor.hair_picker")
local WardrobePicker = require("games.linden.editor.wardrobe_picker")
local GearSlots = require("games.linden.editor.gear_slots")
local Layout = require("games.linden.editor.layout")
local Panel = require("games.linden.editor.panel")
local Preview = require("games.linden.editor.preview")
local Templates = require("games.linden.editor.templates")
local Ownership = require("games.linden.character.ownership")
local venue = require("games.linden.character.venues")
local Account = require("games.linden.editor.account")
local Roles = require("games.linden.editor.roles")
local Sheet = require("games.linden.editor.sheet")
local edit = require("games.linden.editor.input")
local Editor = {beginCreation = Account.begin, confirmReset = Account.confirm}
Editor.__index = Editor

-- Hex keeps case-sensitive player names distinct on case-insensitive file systems.
local function profileKey(name, version)
    return "linden-v" .. version .. "-" .. name:gsub(".", function(c) return ("%02x"):format(c:byte()) end)
end

function Editor.new(config, fonts)
    local key = profileKey(config.name, 3)
    local code
    if not config.hidden then
        code = storage.read(key)
        if not Look.valid(code) then
            code = Look.upgrade(storage.read(profileKey(config.name, 2)))
                or Look.upgrade(storage.read(profileKey(config.name, 1)))
        end
    end
    return setmetatable({
        fonts = fonts, name = config.name, key = key, persist = not config.hidden,
        desired = code, nextSend = 0,
    }, Editor)
end

function Editor:open(player, sheet, ink)
    local profile = self.profile
    self:prepare(profile and profile.code or self.desired or player.state.look)
    self.preview.player.ink = ink
    local studios = require("games.linden.tattoos.studios")
    local studio = not sheet and (studios.at(player) or studios.clinic(player) and 0)
    if studio then
        if not ink or not studios.ready(player) then return self:finish() end
        self.mode = "studio"
        self.studio = require("games.linden.tattoos.editor").new(self, studio, ink)
        return
    end
    if not profile then return end
    self.mode, self.site = venue(player)
    if sheet or not self.mode then
        self.mode = "sheet"
        self.sheet = Sheet.new(self)
        self.sheet.duty = player.state.duty
        self.preview.player.kcpd = require("games.linden.duty.kcpd").kit(player)
        self.preview.player.state.duty = player.state.duty
    elseif self.mode == "shop" then
        self:select(5)
    else
        self:select(4)
    end
end

function Editor:prepare(code)
    self:finish()
    self.draft = Look.decode(code)
    self.active, self.keyboard, self.page, self.row = true, false, 1, 1
    self.template, self.section, self.sectionByPage = 1, 1, {}
    self.custom, self.drag = nil, nil
    self.preview, self.history = Preview.new(), History.new()
end

function Editor:select(index, section)
    if self.mode == "shop" and index ~= 5 or self.mode == "salon" and index == 5 then return end
    self.page = index
    self:focus(section or self.sectionByPage[index] or 1)
end

function Editor:focus(section)
    self.sectionByPage[self.page] = section
    self.section, self.row, self.drag = section, 1, nil
    self.preview.view = nil
    if self.page >= 4 then self:choose(1) end
    if self.page == 5 then return end
    if self.page == 4 then return self.preview:angle(1) end
    if self.page == 2 then
        self.preview:frame("proportions", self.draft)
        if section ~= 2 then self.preview.zoom = 0 end
        return
    end
    self.preview.zoom = 1
    self.preview.player.yaw = self.page == 3 and (section == 3 and 1.05 or 0) or 0.16
end

-- Keep a manually chosen angle while comparing items on the same body part.
function Editor:choose(row)
    self.row = row
    if self.page < 4 then return end
    local rows = Catalog.rows(self.page, self.section)
    local view = rows[row].view or rows.view
    if view ~= self.preview.view then self.preview:frame(view, self.draft) end
end

-- One key opens the list of the selected row. Rows without a list lead to the hairstyles.
function Editor:listed()
    return Catalog.rows(self.page, self.section)[self.row].catalogue and self.row or 1
end

function Editor:gallery()
    if self.mode ~= "shop" or self.page ~= 5 or self.picker then return end
    self.picker = WardrobePicker.gallery(self)
    self.drag, self.preview.zoom = nil, 0
end

function Editor:klint()
    if self.page ~= 5 or self.picker or self.sheet then return end
    self.drag = nil
    self.picker = WardrobePicker.klint(self, self.collection)
end

function Editor:browse(row)
    self:choose(row)
    self.drag, self.preview.zoom = nil, 1
    local rows = Catalog.rows(self.page, self.section)
    if self.page == 5 then
        self.picker = WardrobePicker.new(self.draft, rows[row], rows.view)
    else
        self.picker = HairPicker.new(self.draft, rows[row].catalogue)
    end
end

function Editor:layout()
    local l = Layout.new(self.picker and self.picker.wardrobe and 5 or self.page, self.section, self.picker)
    if self.page == 5 and not self.picker then
        local width = l.compact and 66 or 86
        l.klint = Layout.rect(l.random.x - width - 6, l.random.y, width, l.random.h)
        if self.mode == "shop" then
            local tab = l.tabs[1]
            l.roles, l.tabs = Layout.rect(l.x, tab.y, l.size, tab.h), {}
        end
        return GearSlots.layout(self, l)
    end
    return l
end

-- Salon templates and random rolls may not add or remove any garment.
function Editor:replace(look)
    if self.mode == "salon" then
        for _, key in ipairs(Look.fields) do
            if Ownership.slot(key) then look[key] = self.draft[key] end
        end
    end
    self.draft = look
end

-- Keep the custom draft while browsing presets. A manual change starts a fresh draft.
function Editor:set(field, value)
    if value == (Dressing.value(self.draft, field) or self.template) then return end
    self.history:record(self)
    if field == "template" then
        if self.template == 1 then self.custom = self.draft end
        self:replace(value == 1 and self.custom or Look.decode(Templates.codes[value]))
        self.template = value
    else
        self.template, self.custom, self.role = 1, nil, nil
        Dressing.set(self.draft, field, value)
    end
end

function Editor:randomize()
    self.history:record(self)
    self.template, self.custom, self.role = 1, nil, nil
    if self.page == 1 then
        self:replace(Identity.generate(math.random))
        return
    end
    if self.page == 2 and self.section > 1 then
        for _, row in ipairs(Catalog.rows(2, self.section)) do
            self.draft[row[1]] = math.random(2, Look.limits[row[1]] - 1)
        end
        return
    end
    if self.page == 5 then
        local rows = Catalog.rows(self.page, self.section)
        for i, row in ipairs(rows) do
            local field = row[1]
            Dressing.set(self.draft, field, math.random(i == 1 and 2 or 1, Look.limits[field] or #row[4]))
        end
        self.preview.zoom = 0
        return
    end
    local choices = Identity.generate(math.random, self.draft)
    if self.page == 2 then
        choices.neckline = math.random(Look.limits.neckline)
        choices.chest, choices.bust = math.random(Look.limits.chest), math.random(Look.limits.bust)
        for _, row in ipairs(Catalog.rows(2, 1)) do self.draft[row[1]] = choices[row[1]] end
    else
        Catalog.each(self.page, function(field) self.draft[field] = choices[field] end)
    end
end

function Editor:control(dt)
    if self.pending or not window.focused() then
        self.drag = nil
        if self.inventory then self.inventory.drag, self.inventory.menu = nil, nil end
        return
    end
    if self.form then return self.form:control() end
    if self.studio then return self.studio:control() end
    if self.inventory then return self.inventory:control() end
    if self.sheet and not self.picker then return self.sheet:control() end
    edit(self, dt)
end

function Editor:cancel()
    if self.picker then
        if self.picker.piece then self:choose(self.row) end
        if self.picker.beforeZoom then self.preview.zoom = self.picker.beforeZoom end
        self.picker, self.drag = nil, nil
        return
    end
    if self.registration then
        self.form, self.registration = self.registration, nil
        self.error, self.drag = nil, nil
        return
    end
    self:finish()
end

function Editor:finish()
    self.studio, self.inventory = nil, nil
    self.sheet, self.form, self.registration, self.picker = nil, nil, nil, nil
    self.mode, self.site, self.pending, self.error, self.request = nil, nil, nil, nil, nil
    self.active, self.draft, self.drag = false, nil, nil
    self.preview, self.custom, self.history, self.role = nil, nil, nil, nil
end

function Editor:save()
    if self.sheet and self.sheet.duty then return self:finish() end
    if self.picker then
        local picker = self.picker
        self.picker, self.drag = nil, nil
        if self.sheet then
            self.preview.zoom = picker.beforeZoom
            return self.sheet:wear(picker:chosen())
        end
        if picker.piece then
            self.collection = picker.current
            if picker.piece == 0 then
                self:choose(self.row)
                self.preview.zoom = picker.beforeZoom
                return
            end
            self.history:record(self)
            self.draft, self.template, self.role, self.custom = picker.draft, 1, nil, nil
            return self:focus(picker.line.items[picker.piece].slot.section)
        end
        if picker.role then return Roles.move(self, picker.role - (self.role or 0)) end
        return self:set(picker.catalogue.field, picker:chosen())
    end
    if self.profile then return Account.submit(self) end
    self.desired, self.nextSend = Look.encode(self.draft), 0
    local saved = not self.persist or storage.write(self.key, self.desired)
    self.failure = not saved and clock.now() or nil
    self:cancel()
end

-- Retry after the server's short action cooldown until its snapshot confirms this selection.
function Editor:sync(session)
    if session.closed then
        if self.active then self:finish() end
        self.profile = nil
        return
    end
    local me = session.players[session.id]
    if session.inbox and session.inbox.paused then
        self.inventory = nil
        return
    end
    if self.studio then return self.studio:sync(session, me) end
    if self.sheet and me and self.sheet.duty ~= me.state.duty then self:finish() end
    if session.managed then
        self.economy = session.inbox and (not session.game or session.game.id == "linden")
        Account.sync(self, session, me)
        if self.inventory then self.inventory:sync(session) end
        return
    end
    if not me or not self.desired or me.state.look == self.desired then return end
    local now = clock.now()
    if now < self.nextSend then return end
    session:action("ch:" .. self.desired)
    self.nextSend = now + 0.35
end

function Editor:render(renderer, time)
    if self.inventory then
        window.begin()
        return self.inventory:draw()
    end
    local special = self.form or not self.picker and self.sheet or self.studio
    local layout = special and special:layout() or self:layout()
    window.begin()
    self.preview:draw(renderer, (self.studio or self.picker or self).draft, layout, time)
    if special then special:draw(layout) else Panel.draw(self, layout, renderer) end
    GearSlots.draw(layout, self.fonts)
    if self.pending or self.error then
        local ui = require("games.linden.ui.panel")
        local note = self.pending and "Wird gespeichert …" or self.error
        overlay.rect(8, 8, layout.stage-16, 36, 8, 0xee11232a)
        ui.label(self.fonts.bold, note, layout.stage/2, 26, 15, 0xffc399, layout.stage-32, "center")
    end
end

return Editor
