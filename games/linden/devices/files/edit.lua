-- Write a record: the text on the left, what belongs to it on the right.
local Kinds = require("games.linden.records.kinds")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Draft = require("games.linden.devices.files.draft")
local Parts = require("games.linden.devices.files.parts")
local Registration = require("games.linden.vehicles.registration")
local Edit = {}

-- After a conflict the present revision is needed before the own text may replace it.
function Edit.request(page) return page.conflict and "read " .. page.id or nil end
function Edit.place() return "record" end

local function fields(draft)
    local list = {draft.title}
    for i = 1, #Kinds.forms[draft.form].fields do list[i + 1] = draft.values[i] end
    return list
end

local function forms(c)
    local chips, draft = {}, c.page
    if draft.id > 0 then return chips end
    for i, id in ipairs(Kinds.choices(Kinds.forms[draft.form].kind, c.department)) do
        chips[i] = {label = Kinds.forms[id].name, id = "form " .. i, on = id == draft.form}
    end
    return #chips > 1 and chips or {}
end

local function writing(ui, c, x, y, w)
    local draft = c.page
    local top = y
    y = Parts.chips(ui, forms(c), x, y, w)
    draft.tops = {y - top}
    y = Parts.field(ui, c, "focus 1", draft.title, x, y, w, 1, "Titel") + 10
    for i, name in ipairs(Kinds.forms[draft.form].fields) do
        draft.tops[i + 1] = y - top
        Parts.title(ui, name, x + 2, y + 8, w)
        local rows = math.max(3, #Text.wrap(draft.values[i].value, ui.fonts.body, 17, w - 26))
        y = Parts.field(ui, c, "focus " .. i + 1, draft.values[i], x, y + 20, w, rows, "") + 10
    end
    return y
end

local function attached(ui, title, verb, list, most, x, y, w)
    Parts.title(ui, title, x, y + 8, w)
    local chips = {}
    for i, entry in ipairs(list) do chips[i] = {label = entry.name .. "  x", id = "drop " .. verb .. " " .. i} end
    if #list < most then chips[#chips + 1] = {label = "+", id = "add " .. verb} end
    return Parts.chips(ui, chips, x, y + 20, w) + 4
end

local function belongings(ui, c, x, y, w)
    local draft = c.page
    local kind = Kinds[Kinds.forms[draft.form].kind]
    y = Parts.chips(ui, {{label = draft.private and "Vertraulich" or "Für alle im Dienst lesbar", id = "private", on = draft.private}}, x, y, w)
    if kind.plain then return y end
    y = attached(ui, "Betrifft", "subject", {draft.subject}, 1, x, y, w)
    y = attached(ui, "Beteiligt", "people", draft.people, Kinds.people, x, y, w)
    y = attached(ui, "Gehört zu", "links", draft.links, Kinds.links, x, y, w)
    if c.department == 1 then
        Parts.title(ui, "Kennzeichen", x, y + 8, w)
        y = Parts.field(ui, c, "plate", draft.plate, x, y + 20, w, 1, Registration.of(7)) + 10
    end
    Parts.title(ui, "Stichworte", x, y + 8, w)
    return Parts.chips(ui, Draft.toggles(Kinds.words[c.department], draft.tags, "tag"), x, y + 20, w)
end

-- Take over the revision somebody else saved, so the next attempt replaces it knowingly.
local function reconcile(c)
    if c.page.conflict and c.data and not c.data.stale then c.page.revision, c.page.conflict, c.page.over = c.data.revision, nil, true end
end

function Edit.draw(ui, a, c)
    local draft = c.page
    reconcile(c)
    local side = math.floor(a.w * 0.36)
    Parts.scroll(ui, {x = a.x, y = a.y, w = a.w, h = a.h - 50}, c, function(y)
        return math.max(writing(ui, c, a.x, y, a.w - side - 18), belongings(ui, c, a.x + a.w - side, y, side))
    end)
    local width, y = (a.w - 10) / 2, a.y + a.h - 40
    Parts.confirm(ui, c, "discard", "Verwerfen", a.x, y, width, 40)
    local issue = Draft.issue(draft)
    local waiting = draft.sent and clock.now() - draft.sent < 3
    ui:button("@save", issue or waiting and "Wird gespeichert ..." or draft.over and "Durch meine Fassung ersetzen" or "Speichern",
        a.x + width + 10, y, width, 40, issue and ui.theme.quiet or nil, issue and ui.theme.soft or nil)
end

local function save(c)
    local draft = c.page
    if Draft.issue(draft) or draft.conflict or draft.sent and clock.now() - draft.sent < 3 then return end
    draft.sent = clock.now()
    c:send(Draft.message(draft, c.department))
end

function Edit.refuse(c, reason)
    c.page.sent = nil
    if reason == "changed" then c.page.conflict = true end
    if reason == "gone" then
        c.page.id, c.page.revision, c.page.conflict = 0, 0, nil
        c.files.note.text = "Der Eintrag wurde gelöscht. Speichern legt ihn neu an."
    end
end

-- Everything picked appears once.
local function append(list)
    return function(entry)
        local id, name = tostring(entry.number or entry.id), entry.name or entry.title
        for _, other in ipairs(list) do if other.id == id then return end end
        list[#list + 1] = {id = id, name = name}
    end
end

local adding = {}

function adding.subject(draft)
    return {name = "people", pick = function(person) draft.subject = {id = person.number, name = person.name} end}
end

function adding.people(draft) return {name = "people", pick = append(draft.people)} end
function adding.links(draft) return {name = "list", kind = "report", pick = append(draft.links)} end

local function focus(c, index)
    local draft = c.page
    draft.focus = fields(draft)[index]
    if draft.tops and draft.tops[index] then c.hud.scroll = math.floor(draft.tops[index] / Parts.step) end
end

function Edit.next(c)
    local list = fields(c.page)
    for i, field in ipairs(list) do
        if field == c.page.focus then return focus(c, i % #list + 1) end
    end
    focus(c, 1)
end

function Edit.submit(c)
    if c.page.focus ~= c.page.plate then Edit.next(c) end
end

function Edit.press(verb, value, c, action)
    local draft = c.page
    if verb == "focus" then draft.focus = fields(draft)[tonumber(value)]
    elseif verb == "plate" then draft.focus = draft.plate
    elseif verb == "private" then draft.private = not draft.private
    elseif verb == "form" then draft.form = Kinds.choices(Kinds.forms[draft.form].kind, c.department)[tonumber(value)] or draft.form
    elseif verb == "tag" then
        local word = Kinds.words[c.department][tonumber(value)]
        draft.tags[word] = not draft.tags[word] or nil
    elseif verb == "add" and adding[value] then c:go(adding[value](draft))
    elseif verb == "drop" then
        local list, index = value:match("^(%l+) (%d+)$")
        if list == "subject" then draft.subject = nil elseif list then table.remove(draft[list], tonumber(index)) end
    elseif verb == "save" then save(c)
    elseif verb == "discard" and c:sure(action) then
        c.files.draft = nil
        c:back()
    end
end

return Edit
