local Look = require("games.linden.character.look")
local Commission = require("games.linden.closet.commission")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")

-- A look is a fitting-room suggestion. It never sets a job, permissions or permanent ink.
local Roles = {groups = {}, labels = {[0] = "Eigener Look"}}

local function collect(name, looks)
    local ids = {}
    for _, look in ipairs(looks) do
        local id = #Roles + 1
        Roles[id], Roles.labels[id], ids[#ids + 1] = look, look[1], id
    end
    Roles.groups[#Roles.groups + 1] = {name = name, ids = ids}
end

collect("Szene", require("games.linden.editor.roles.harbour"))
collect("Betriebe", require("games.linden.editor.roles.trade"))
collect("Reviere", require("games.linden.editor.roles.revier"))
collect("Herren", require("games.linden.editor.roles.herren"))
collect("Streetwear", require("games.linden.editor.roles.street"))

local base = {lower = true, bra = true, briefs = true, braLift = true, braGather = true}

-- Start from the wearer's own measurements, undergarments and jewellery, even when switching between full outfits.
function Roles.fit(source, index)
    if index == 0 then return source end
    local look = Look.neutral()
    for _, key in ipairs(Look.fields) do
        local kind = Kinds.byField[key]
        if not Kinds.garment(key) or base[key] or kind and (base[kind.key] or not Commission.sews(kind)) then
            look[key] = source[key]
        end
    end
    for slot, field in pairs(Finish.field) do
        if base[slot] then look[field] = source[field] end
    end
    look.outfit, look.trousers, look.socks, look.shoes = 8, 8, 4, 4
    for key, value in pairs(Roles[index][2]) do
        local kind = Kinds.byField[key]
        if not kind or Commission.sews(kind) then look[key] = value end
    end
    return look
end

-- Keep the custom draft as the first choice until the wearer edits a piece.
function Roles.move(editor, delta, keepView)
    if editor.mode ~= "tailor" or editor.picker or delta == 0 then return end
    editor.history:record(editor)
    if not editor.role then editor.custom = editor.draft end
    local index = ((editor.role or 0) + delta) % (#Roles + 1)
    if index == 0 then
        editor.draft, editor.role, editor.custom = editor.custom, nil, nil
    else
        editor.draft, editor.role = Roles.fit(editor.custom, index), index
    end
    if not keepView then editor.preview.zoom = 0 end
end

return Roles
