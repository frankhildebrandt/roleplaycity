local BodyHair = require("games.linden.character.body_hair")
local Dressing = require("games.linden.editor.dressing")
local Face = require("games.linden.character.face")
local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")
local Inventory = require("games.linden.economy.ui")
local History = require("games.linden.editor.history")
local HairPicker = require("games.linden.editor.hair_picker")
local WardrobePicker = require("games.linden.editor.wardrobe_picker")
local GearSlots = require("games.linden.editor.gear_slots")
local Sets = require("games.linden.closet.sets")
local Slots = require("games.linden.editor.slots")
local Duty = require("games.linden.editor.duty_sheet")
local WardrobeView = require("games.linden.editor.wardrobe_view")
local Layout = require("games.linden.editor.layout")
local Panel = require("games.linden.editor.panel")
local Preview = require("games.linden.editor.preview")
local Templates = require("games.linden.editor.templates")
local Basics = require("games.linden.closet.basics")
local Catalog = require("games.linden.editor.catalog")
local Checkout = require("games.linden.editor.checkout")
local Closet = require("games.linden.closet")
local Commission = require("games.linden.closet.commission")
local Kinds = require("games.linden.closet.kinds")
local Piece = require("games.linden.closet.piece")
local Rack = require("games.linden.editor.rack")
local Shops = require("games.linden.closet.catalog")
local venue = require("games.linden.character.venues")
local Account = require("games.linden.editor.account")
local Request = require("games.linden.trade.prompt")
local Roles = require("games.linden.editor.roles")
local Motifs = require("games.linden.closet.motifs")
local ZoneRows = require("games.linden.editor.zone_rows")
local edit = require("games.linden.editor.input")
local Editor = {beginCreation = Account.begin, confirmReset = Account.confirm, agree = Account.agree}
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

-- The own clothes open as a "sheet", on request with the pockets on top.
-- The pockets can open with a look into a bag on the ground.
function Editor:open(player, sheet, ink, pockets, bag)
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
        local uniform = require("games.linden.duty.ranks").uniform(player.state.duty)
        self.sheet, self.preview.zoom = {duty = uniform}, 0
        self.preview.player.kcpd = require("games.linden.duty.kcpd").kit(player)
        self.preview.player.state.duty = uniform
    end
    self:hang()
    self:select(self.mode == "salon" and 4 or 5)
    if pockets then self.inventory = Inventory.new(self, bag) end
end

-- The closet, a shop and the first outfit offer finished pieces. Only the tailor opens the drawing board.
function Editor:hang()
    local mode, goods, sets = self.mode, nil, nil
    if mode == "sheet" and not self.sheet.duty then
        goods = function() return self.closet or {} end
    elseif mode == "shop" then
        local offers = Shops.offers(self.site.id, clock.unix())
        goods, sets = function() return offers end, Sets.shops[self.site.id]
    elseif mode == "start" or mode == "reset" then
        goods = function() return Basics end
    end
    self.rack = goods and Rack.new(self, goods, sets)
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
    if (self.sheet or self.mode == "shop" or self.mode == "tailor") and index ~= 5 or self.mode == "salon" and index == 5 then return end
    self.page = index
    section = section or self.sectionByPage[index]
    if section or index < 5 then return self:focus(section or 1) end
    self:visit(self.mode == "shop" and self.rack and self.rack.slot or Slots.of(8))
    self.preview.zoom = 0
end

-- The rows of the open section. The tailor shows them through the selected zone.
function Editor:rows()
    if self.mode == "tailor" and self.page == 5 then return ZoneRows.of(self.draft, self.section, self.zone) end
    if self.page == 5 and self.draft then return Slots.visible(self.draft, self.section) end
    return Catalog.rows(self.page, self.section)
end

function Editor:focus(section)
    self.sectionByPage[self.page] = section
    self.section, self.row, self.drag, self.zone = section, 1, nil, "main"
    self.preview.view = nil
    if self.page >= 4 then self:choose(1) end
    if self.page == 5 then return end
    if self.page == 4 then return section == 1 and self.preview:angle(1) end
    if self.page == 2 then
        self.preview:frame("proportions", self.draft)
        if section ~= 2 then self.preview.zoom = 0 end
        return
    end
    self.preview.zoom = 1
    self.preview.player.yaw = self.page == 3 and (Catalog.rows(3, section).turn or 0) or 0.16
end

-- Look at another zone of the same cut. A place for an applique turns the figure and opens on its motif.
function Editor:shift(zone)
    self.zone, self.drag = zone, nil
    self:choose(Motifs.places[zone] and 2 or 1)
end

-- Keep a manually chosen angle while comparing items on the same body part.
function Editor:choose(row)
    self.row = row
    if self.page < 4 then return end
    local rows = self:rows()
    local view = (rows[row] or rows).view or rows.view
    if view ~= self.preview.view then self.preview:frame(view, self.draft) end
end

-- One key opens the list of the selected row. Rows without a list lead to the first one of their section.
-- The same key frees the view of the face, so its lists only open by a click.
function Editor:listed()
    if self.page == 3 then return end
    local rows = self:rows()
    local row = rows[self.row]
    return (row.catalogue or row.groups) and self.row or rows[1].catalogue and 1
end

function Editor:gallery()
    if self.mode ~= "tailor" or self.page ~= 5 or self.picker then return end
    self.picker = WardrobePicker.gallery(self)
    self.drag, self.preview.zoom = nil, 0
end

-- Show one place on the figure. A worn piece comes before the first empty category.
function Editor:visit(slot)
    if self.mode == "tailor" and not Slots.sewn(slot) then return end
    if self.rack then self.rack:visit(slot) end
    local section, row = Slots.start(self.draft, slot)
    self:focus(section)
    if row > 1 then self:choose(row) end
end

-- Keep the trial of an open catalogue while switching between the categories of one place.
function Editor:kind(section)
    local picker = self.picker
    if not picker then return self:focus(section) end
    self.picker = nil
    self:focus(section)
    self:browse(1, picker)
end

function Editor:browse(row, trial)
    local rows = self:rows()
    if self.rack and self.page == 5 or self.sheet then return end
    local before = trial and trial.before or self.preview:framing()
    self:choose(row)
    self.drag, self.preview.zoom = nil, 1
    if self.page == 5 then
        self.picker = WardrobePicker.new(trial and trial.draft or self.draft, rows[row], rows.view)
        if row == 1 and not rows.pieces then self.picker:relate(self) end
    elseif rows[row].catalogue then
        self.picker = HairPicker.new(self.draft, rows[row].catalogue)
    else
        self.picker = WardrobePicker.new(self.draft, rows[row], rows.view)
    end
    self.picker.before = before
end

function Editor:layout()
    if self.sheet and self.sheet.duty then return Duty.layout(self) end
    local wardrobe = self.page == 5
    local rack = wardrobe and self.rack
    if rack then rack:refresh() end
    local l = Layout.new(self.page, self.section, self.picker or rack, self.draft, self.mode, self.zone)
    if wardrobe then WardrobeView.layout(self, l) end
    if self.page == 5 and not self.picker then
        if not rack and self.row > #l.rows then self:choose(1) end
        GearSlots.layout(self, l)
    end
    return l
end

-- Salon templates and random rolls may not add or remove any garment.
function Editor:replace(look)
    if self.mode == "salon" then
        for _, key in ipairs(Look.fields) do
            if Kinds.garment(key) then look[key] = self.draft[key] end
        end
        for _, field in ipairs(Finish.fields) do look[field] = self.draft[field] end
    elseif self.rack then
        Basics.dress(look, math.random)
    end
    self.draft = look
end

function Editor:owns(content)
    return Closet.owns(self.closet or {}, content) ~= nil
end

function Editor:dressed(slot)
    return #Slots.worn(self.draft, slot) > 0
end

-- A manual change turns a template or a complete outfit into the wearer's own draft.
local function wear(editor, field, value)
    editor.template, editor.custom, editor.role = 1, nil, nil
    Dressing.set(editor.draft, field, value)
end

-- Clear a whole place at once, so a single undo brings back all rings.
function Editor:strip(slot)
    local worn = Slots.worn(self.draft, slot)
    if #worn == 0 then return end
    self.history:record(self)
    for _, piece in ipairs(worn) do wear(self, piece.field, Kinds.empty(piece.field)) end
end

-- Accept the complete trial of a catalogue as one step.
function Editor:adopt(picker)
    if Look.encode(self.draft) == Look.encode(picker.draft) then return end
    self.history:record(self)
    self.draft, self.template, self.role, self.custom = picker.draft, 1, nil, nil
end

-- Keep the custom draft while browsing presets. A manual change starts a fresh draft.
function Editor:set(field, value)
    local current = Dressing.value(self.draft, field) or self.template
    if value == current and not Dressing.washes(self.draft, field) then return end
    self.history:record(self)
    if field == "template" then
        if self.template == 1 then self.custom = self.draft end
        self:replace(value == 1 and self.custom or Look.decode(Templates.codes[value]))
        self.template = value
    else
        wear(self, field, value)
    end
end

function Editor:randomize()
    self.history:record(self)
    self.template, self.custom, self.role = 1, nil, nil
    if self.page == 1 then
        local look = Identity.generate(math.random)
        Face.vary(look, math.random)
        self:replace(look)
        return
    end
    if self.page == 2 and self.section > 1 then
        for _, row in ipairs(Catalog.rows(2, self.section)) do
            self.draft[row[1]] = math.random(2, Look.limits[row[1]] - 1)
        end
        return
    end
    if self.rack and self.page == 5 then
        Basics.dress(self.draft, math.random)
        self.preview.zoom = 0
        return
    end
    if Catalog.rows(self.page, self.section).makeup then
        for _, row in ipairs(Catalog.rows(self.page, self.section)) do
            Dressing.set(self.draft, row[1], math.random(Look.limits[row[1]]))
        end
        return
    end
    if self.page == 5 then
        local rows = Catalog.rows(self.page, self.section)
        for i, row in ipairs(rows) do
            local field = row[1]
            local choices = Layout.choices(field, row[3], row[4])
            Dressing.set(self.draft, field, math.random(i == 1 and 2 or 1, choices))
        end
        self.preview.zoom = 0
        return
    end
    if self.page == 4 and BodyHair.labels[Catalog.rows(4, self.section)[1][1]] then
        for _, row in ipairs(Catalog.rows(4, self.section)) do self.draft[row[1]] = math.random(Look.limits[row[1]]) end
        return
    end
    local choices = Identity.generate(math.random, self.draft)
    if self.page == 2 then
        choices.neckline = math.random(Look.limits.neckline)
        choices.chest, choices.bust = math.random(Look.limits.chest), math.random(Look.limits.bust)
        for _, row in ipairs(Catalog.rows(2, 1)) do self.draft[row[1]] = choices[row[1]] end
    else
        -- New hair leaves the beard alone, and a new beard the hair and the brows.
        Catalog.each(self.page, function(field)
            if field ~= "browDye" then self.draft[field] = choices[field] end
        end, self.page == 4 and self.section)
        if self.page == 3 then Face.vary(self.draft, math.random) end
        -- Dye every third roll. Seeded names and passers-by keep their natural hair.
        if self.page == 4 and self.section == 1 and math.random(3) == 1 then
            self.draft.hairDye = math.random(2, Look.limits.hairDye)
            if math.random(2) == 1 then self.draft.tipDye = math.random(2, Look.limits.tipDye) end
        end
    end
end

-- The end of a trade may have closed the editor in the same frame, see trade/watch.lua.
function Editor:control(dt)
    if not self.active then return end
    if self.pending or not window.focused() then
        self.drag = nil
        if self.inventory then self.inventory.drag, self.inventory.menu = nil, nil end
        return
    end
    if self.form then return self.form:control() end
    if self.studio then return self.studio:control() end
    local function dispatch(action) self.session:action(action) end
    if self.session and Request.control(self.session.inbox, dispatch, self) then return end
    if self.inventory then return self.inventory:control() end
    if self.sheet and self.sheet.duty then return Duty.control(self) end
    edit(self, dt)
end

function Editor:cancel()
    if self.picker then
        self.preview:restore(self.picker.before)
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
    if self.studio and Surface then Surface.forget() end
    self.studio, self.inventory = nil, nil
    self.sheet, self.form, self.registration, self.picker, self.rack = nil, nil, nil, nil, nil
    self.mode, self.site, self.pending, self.error, self.request = nil, nil, nil, nil, nil
    self.active, self.draft, self.drag = false, nil, nil
    self.preview, self.custom, self.history, self.role = nil, nil, nil, nil
end

function Editor:save()
    if self.sheet and self.sheet.duty then return self:finish() end
    if self.picker then
        local picker = self.picker
        self.picker, self.drag = nil, nil
        self.preview:restore(picker.before)
        if picker.role then return Roles.move(self, picker.role - (self.role or 0), true) end
        if picker.wardrobe then return self:adopt(picker) end
        return self:set(picker.catalogue.field, picker:chosen())
    end
    if self.profile then
        local orders = self:orders()
        if #orders == 0 then return self:submit() end
        self.form = Checkout.new(self, orders, self.mode == "tailor")
        return
    end
    self.desired, self.nextSend = Look.encode(self.draft), 0
    local saved = not self.persist or storage.write(self.key, self.desired)
    self.failure = not saved and clock.now() or nil
    self:cancel()
end

function Editor:submit()
    Account.submit(self)
end

-- Everything on the figure that does not hang in the closet yet has to be bought or sewn first.
function Editor:orders()
    local orders, seen = {}, {}
    if self.mode ~= "shop" and self.mode ~= "tailor" then return orders end
    Piece.each(self.draft, function(kind, _, content)
        if not content or seen[content] or self:owns(content) then return end
        seen[content] = true
        if self.mode == "tailor" then
            orders[#orders + 1] = {content = content, maker = self.site.maker, name = Commission.suggest(content),
                price = Commission.price(content)}
        else
            for _, article in ipairs(Shops.shops[self.site.id]) do
                if article.content == content then
                    orders[#orders + 1] = {id = article.id, maker = article.maker, name = article.name, price = article.price}
                    break
                end
            end
        end
    end)
    return self.mode == "shop" and Sets.bundle(self.site.id, orders, self.closet or {}) or orders
end

-- Retry after the server's short action cooldown until its snapshot confirms this selection.
function Editor:sync(session)
    self.session = session
    if session.closed then
        if self.active then self:finish() end
        self.profile = nil
        return
    end
    local me = session.players[session.id]
    if session.inbox and session.inbox.paused then
        if self.inventory and self.inventory.alone then return self:finish() end
        self.inventory = nil
        return
    end
    if self.studio then return self.studio:sync(session, me) end
    if self.sheet and me and self.sheet.duty ~= require("games.linden.duty.ranks").uniform(me.state.duty) then self:finish() end
    if session.managed then
        self.closet = session.inbox and session.inbox.closet
        self.wage = session.inbox and session.inbox.job and session.inbox.job.pay or 0
        if self.form and self.form.sync then self.form:sync(session) end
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
    local special = self.form or self.studio
    local layout = (special or self):layout()
    window.begin()
    self.preview:draw(renderer, (self.studio or self.picker or self).draft, layout, time, layout.layers ~= nil)
    if special then special:draw(layout, renderer)
    elseif layout.duty then Duty.draw(self, layout)
    else Panel.draw(self, layout, renderer) end
    GearSlots.draw(layout, self.fonts)
    WardrobeView.draw(self, layout)
    if self.pending or self.error then
        local ui = require("games.linden.ui.panel")
        local note = self.pending and "Wird gespeichert …" or self.error
        overlay.rect(8, 8, layout.stage-16, 36, 8, 0xee11232a)
        ui.label(self.fonts.bold, note, layout.stage/2, 26, 15, 0xffc399, layout.stage-32, "center")
    end
end

return Editor
