local Styles = require("games.linden.character.animation.dances")
local Dance = require("games.linden.gestures.dance")
local Poles = require("games.linden.poles")

-- The page with all dances, one group per style.
local Dances = {label = "Tanzen", note = "Mit freien Händen, auch im Gehen", stop = "dance:stop", leave = "Tanz beenden", groups = {}}

for i, style in ipairs(Styles) do
    local group = {label = style.label, pole = style.pole}
    for k, dance in ipairs(style) do
        group[k] = {label = dance.label, note = dance.note, action = "emote:" .. dance.id, id = dance.id}
    end
    Dances.groups[i] = group
end

-- Mark the running dance. Whoever is not dancing has no current entry.
function Dances.current(me)
    local id = Dance.current(me.state)
    for i, group in ipairs(Dances.groups) do
        for k, item in ipairs(group) do
            if item.id == id then return i, k end
        end
    end
end

-- A dance at the pole needs one within reach that nobody else is using.
function Dances.refuse(me, group, players)
    if not Dances.groups[group].pole then return end
    if not Poles.near(me) then
        return "Dafür brauchst du eine Stange in Reichweite. Zwei stehen auf der Bühne der Ruby Rooms, 7 East Cut Avenue in Klint."
    end
    return Poles.taken(me, players) and "An dieser Stange tanzt schon jemand."
end

return Dances
