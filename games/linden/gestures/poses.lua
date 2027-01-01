local Choice = require("games.linden.postures.choice")
local Numbers = require("games.linden.aid.litter.numbers")
local Postures = require("games.linden.postures")

-- The page with all ways of sitting or lying. It shows the ones for whatever carries the own figure.
local Poses = {label = "Haltung", note = "Im Sitzen und Liegen", start = "Übernehmen"}

-- Why a piece of furniture or a garment rules a pose out, by the needs in postures/catalog.lua.
local reasons = {
    back = "Dieser Platz hat keine Lehne", front = "Vor dem Platz ist es zu eng", far = "Für lange Beine ist es zu eng",
    deep = "Die Sitzfläche ist zu kurz", long = "Die Sitzfläche ist zu kurz", wide = "Der Platz ist zu schmal",
    rail = "Neben dir ist keine Lehne frei", trousers = "Geht nur mit Hose", flat = "Das Kopfteil ist zu steil",
    broad = "Das Bett ist zu schmal", board = "Dieses Bett hat kein Kopfende",
}
local first = {seat = "Setz dich zuerst mit E", bed = "Leg dich zuerst mit E hin"}

local function page(kind, groups)
    local result = setmetatable({groups = {}}, {__index = Poses})
    for i, group in ipairs(groups) do
        local entries = {label = group.label}
        for k, id in ipairs(group) do
            local pose = Postures.catalog[id] or {label = "Normal", note = group.note}
            entries[k] = {label = pose.label, note = pose.note, action = "pose:" .. id, id = id}
        end
        result.groups[i] = entries
    end

    function result.current(me)
        if Postures.kind(me.state) ~= kind then return end
        local now = Postures.active(me.state) or 0
        for i, group in ipairs(result.groups) do
            for k, item in ipairs(group) do
                if item.id == now then return i, k end
            end
        end
    end

    function result.refuse(me, group, _, item, world)
        if Numbers.lying(me.state) then return "Auf der Trage liegst du auf dem Rücken" end
        if Postures.kind(me.state) ~= kind then return first[kind] end
        local id = result.groups[group][item].id
        return id > 0 and reasons[Postures.missing(id, Postures.support(world, me), Choice.skirt(me))] or nil
    end

    return result
end

local seats = page("seat", {
    {label = "Oberkörper", note = "So, wie du dich hinsetzt", 0, 4, 10, 5, 14, 13},
    {label = "Beine", 7, 8, 9, 6, 11, 12},
})
local beds = page("bed", {
    {label = "Rücken", note = "So, wie du dich hinlegst", 0, 33, 40, 39},
    {label = "Seite, Bauch", 34, 35, 38, 37, 36},
})

function Poses.view(me)
    return me.state.bed and beds or seats
end

return Poses
