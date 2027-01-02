local Choreo = require("games.linden.dancing.choreo")
local Dance = require("games.linden.gestures.dance")
local Nearby = require("games.linden.dancing.nearby")
local Store = require("games.linden.dancing.store")

-- The page with everything that goes beyond a single dance: several in a row, and dancing with others.
local Choreos = {label = "Choreografie", note = "Mehrere Tänze am Stück, auf den Schlag verbunden"}

local together = {
    label = "Mit anderen",
    {label = "Mittanzen", note = "Dieselben Schritte wie die tanzende Person neben dir, auch wenn sie den Tanz wechselt.", action = "dance:join"},
    {label = "Antanzen", note = "Tanzend zur nächsten Person gehen und ihr zugewandt bleiben.", action = "dance:with"},
}

local function group(label, list)
    local result = {label = label}
    for i, item in ipairs(list) do
        result[i] = {label = item.label, note = Choreo.describe(Choreo.read(item.code)), action = "dance:perform:" .. item.code}
    end
    return result
end

local none = {label = "Eigene", {label = "Noch keine", note = "Drücke beim Tanzen Enter und wähle die Schritte nacheinander aus."}}

local function refuseTogether(me, players, action)
    if action == "dance:join" then
        return not Nearby.find(me, players or {}, nil, Nearby.dancing) and "In der Nähe tanzt niemand." or nil
    end
    if not Dance.current(me.state) then return "Beginne zuerst zu tanzen." end
    return not Nearby.find(me, players or {}) and "Niemand in der Nähe." or nil
end

-- The own ones change while the game runs, so every visit builds its page.
function Choreos.view()
    local own = Store.current:entries()
    local page = setmetatable({groups = {
        group("Vorlagen", Choreo.samples), own[1] and group(own.label, own) or none, together,
    }}, {__index = Choreos})
    function page.refuse(me, number, players, item)
        local entry = page.groups[number][item]
        if not entry.action then return entry.note end
        return entry.action:match("^dance:%a+$") and refuseTogether(me, players, entry.action) or nil
    end
    return page
end

-- The bar of the dance mode shows what is running.
function Choreos.current() end

return Choreos
