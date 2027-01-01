-- One bag from the evidence room: where it comes from, what is written on it, and where it goes.
local Evidence = require("games.linden.police.exhibits")
local Field = require("games.linden.devices.field")
local Parts = require("games.linden.devices.files.parts")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Exhibit = {}

function Exhibit.place() return "exhibits" end
function Exhibit.request(page) return "exhibits #" .. page.id .. "#" end

local function entry(c)
    for _, item in ipairs(c.data and c.data.rows or {}) do if item.id == c.page.id then return item end end
end

local function fact(ui, title, value, x, y, w)
    ui:text(title, x, y, 15, ui.theme.soft, 130)
    ui:text(value, x + 140, y, 16, ui.theme.ink, w - 144, nil, "bold")
    return y + 28
end

function Exhibit.draw(ui, a, c)
    if not c.data then return Parts.loading(ui, a) end
    local item, page = entry(c), c.page
    if not item then return Parts.empty(ui, a, "Nicht mehr da", "Das Asservat wurde herausgegeben oder vernichtet.") end
    page.text = page.text or Field.new(Evidence.label, {value = item.label})
    ui:text(item.title, a.x, a.y + 14, 22, ui.theme.ink, a.w - 100, nil, "bold")
    ui:text("Nr. " .. item.id, a.x + a.w, a.y + 14, 17, ui.theme.accent, 90, "right", "bold")
    local y = a.y + 52
    if item.serial ~= "" then y = fact(ui, "Seriennummer", item.serial, a.x, y, a.w) end
    y = fact(ui, (item.kind == "item" or item.kind == "cash") and "Abgenommen von" or "Fundort", item.origin, a.x, y, a.w)
    if item.kind == "blood" then y = fact(ui, "Gehört zu", item.name, a.x, y, a.w) end
    y = fact(ui, "Gesichert", item.officer .. "  ·  " .. Widgets.age(item.at), a.x, y, a.w) + 4
    Parts.title(ui, "Beschriftung", a.x, y, a.w)
    y = Parts.field(ui, c, "text", page.text, a.x, y + 14, a.w, 2, "Was soll auf dem Beutel stehen?") + 10
    local changed = (Text.trim(page.text.value) or "") ~= item.label
    ui:button("@save", "Beschriftung speichern", a.x, y, a.w, 40, not changed and ui.theme.quiet or nil,
        not changed and ui.theme.soft or nil)
    y = y + 52
    local list = {}
    if item.person then list[1] = {"Person öffnen", "person " .. item.person} end
    if item.person and (item.kind == "item" or item.kind == "cash") and c:may("arrest") then
        list[#list + 1] = {"Zurückgeben", "giveback"}
    end
    if c:may("delete") then list[#list + 1] = {"Vernichten", "destroy", true} end
    local width = (a.w - (#list - 1) * 8) / math.max(1, #list)
    for i, button in ipairs(list) do
        local x = a.x + (i - 1) * (width + 8)
        if button[3] then Parts.confirm(ui, c, button[2], button[1], x, y, width, 36)
        else Widgets.quiet(ui, "@" .. button[2], button[1], x, y, width, 36) end
    end
end

local function save(c)
    local item = entry(c)
    if not item or not c.page.text or (Text.trim(c.page.text.value) or "") == item.label then return end
    c.page.focus = nil
    c:send("label " .. item.id .. " " .. (Text.trim(c.page.text.value) or ""))
end

function Exhibit.press(verb, _, c, action)
    if verb == "text" then c.page.focus = c.page.text
    elseif verb == "save" then save(c)
    elseif verb == "giveback" then c:send("giveback " .. c.page.id)
    elseif verb == "destroy" and c:sure(action) then c:send("destroy " .. c.page.id) end
end

Exhibit.submit = save

-- A refusal is only a hint here. The page stays open.
function Exhibit.refuse() end

return Exhibit
