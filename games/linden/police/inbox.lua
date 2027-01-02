-- What the server told this client about the work of the police: to the officer and to the person in front of them.
local Goods = require("games.linden.economy.goods")
local Robbery = require("games.linden.robbery.words")
local Wire = require("games.linden.records.wire")
local Police = {actions = {}, news = 6, fresh = 10}
Police.__index = Police

Police.reasons = {
    far = "Dafür stehst du zu weit weg.", person = "Das geht gerade nicht.", running = "Die Person läuft noch.",
    armed = "Die Person hält eine Waffe.", invalid = "Das geht hier nicht.", rights = "Dafür reicht dein Dienstgrad nicht.",
    cuffs = "Dafür braucht die Person Handschellen.", gone = "Das ist nicht mehr da.", room = "Hier ist kein Platz.",
    error = "Speichern fehlgeschlagen. Nichts geändert.", car = "Hier steht kein offenes Auto mit freiem Platz.",
    moving = "Das Fahrzeug steht noch nicht.", medic = "Die Klinik ist im Dienst. Ruf sie über den Notruf.",
    awake = "Die Person ist bei Bewusstsein.", dead = "Hier kommt jede Hilfe zu spät.", busy = "Du hast die Hände nicht frei.", left = "Abgebrochen. Bleib dabei stehen.",
    stopped = "Abgebrochen.",
    ground = "Das geht nur zu Fuß auf der Straße.", barriers = "Es stehen schon zu viele Absperrungen.",
    nothing = "Hier liegt keine Spur.", impounded = "Das Fahrzeug steht schon im Hof.",
    free = "Das Fahrzeug ist nicht beschlagnahmt.", occupied = "Im Fahrzeug sitzt noch jemand.",
    litter = "Die Trage des Rettungswagens ist draußen oder belegt.",
    yard = "Im Hof ist kein Platz mehr frei.", doorway = "Geh aus der Tür, damit sie schließen kann.",
    watched = "Solange die Polizei zusieht, rührt hier niemand einen Finger.",
}

local told = {
    cuff0 = "Deine Hände sind wieder frei.", cuff1 = "Du trägst Handschellen, Hände vorne.",
    cuff2 = "Du trägst Handschellen, Hände auf dem Rücken.", picked = "Deine Handschellen sind ab.",
    alarm = "Du hast deinen Bereich verlassen. Die Polizei sieht, wo du bist.", inside = "Du bist wieder in deinem Bereich.",
    papers = "Dein Ausweis wird geprüft.", search = "Du wirst durchsucht.",
    seize = "Dir wurde etwas abgenommen.", load = "Du wurdest in ein Auto gesetzt.",
    unload = "Du wurdest aus dem Auto geholt.", giveback = "Du hast dein Eigentum zurück.",
    drive0 = "Dein Führerschein ist entzogen.", drive1 = "Du hast einen Führerschein.",
    arms0 = "Dein Waffenschein ist entzogen.", arms1 = "Du hast einen Waffenschein.",
}
-- These answers go to the officer who asked.
local done = {aid = "Die Person kommt zu sich.", freed = "Das Fahrzeug ist freigegeben."}

function Police.new()
    return setmetatable({traces = {}, crew = {}, watched = {}}, Police)
end

-- A short line on the screen. It is not worth an entry in the phone.
function Police:say(text)
    self.note = {text = text, at = clock.now()}
end

function Police:current()
    return self.note and clock.now() - self.note.at < Police.news and self.note.text or nil
end

-- Whoever turned to somebody else does not see the papers and bags of the last person.
function Police:about(id)
    return self.card and self.card.id == id and self.card or nil, self.bags and self.bags.id == id and self.bags or nil
end

-- The colleagues, as long as the server keeps telling.
function Police:mates()
    return self.crewAt and clock.now() - self.crewAt < Police.fresh and self.crew or {}
end

-- Everybody with an ankle monitor, as long as the server keeps telling.
function Police:monitors()
    return self.watchedAt and clock.now() - self.watchedAt < Police.fresh and self.watched or {}
end

-- A notice with a sound. Only the police has files to open for it.
local function ring(inbox, title, text, app)
    inbox:notify(title, text, app or "files")
    inbox.alert.alarm = true
end

local actions = {}

function actions.told(inbox, lines)
    local word = lines[1]
    local radius = tonumber(word:match("^tag (%d+)$"))
    if radius then
        inbox:notify("Polizei", radius == 0 and "Deine elektronische Fußfessel ist ab."
            or ("Elektronische Fußfessel: Bleib im Umkreis von %d m. Sonst geht ein Alarm an die Polizei."):format(radius))
    elseif done[word] then inbox.police:say(done[word])
    elseif word == "alarm" then ring(inbox, "Elektronische Fußfessel", told.alarm, "home")
    elseif told[word] then inbox:notify("Polizei", told[word]) end
end

function actions.alarm(inbox, lines) ring(inbox, "Einbruch", "Tür aufgebrochen: " .. lines[1]) end

-- The alarm of a monitor sounds once when somebody leaves the area, and for whoever begins the shift later.
function actions.monitors(inbox, lines)
    local before, list = {}, {}
    for _, entry in ipairs(inbox.police:monitors()) do before[entry.id] = entry.out end
    for i = 2, #lines do
        local id, state, x, z, cx, cz, radius, name = unpack(Wire.split(lines[i], "\t"))
        if name then
            local entry = {id = tonumber(id), out = state == "2", x = tonumber(x), z = tonumber(z), name = name,
                           zone = {x = tonumber(cx), z = tonumber(cz), radius = tonumber(radius)}}
            list[#list + 1] = entry
            if entry.out and not before[entry.id] then ring(inbox, "Fußfessel-Alarm", name .. " hat den Bereich verlassen.")
            elseif before[entry.id] and not entry.out then inbox:notify("Fußfessel", name .. " ist wieder im Bereich.") end
        end
    end
    inbox.police.watched, inbox.police.watchedAt = list, clock.now()
end

-- The steps of a robbery run through the same tasks and have some reasons of their own. Whoever works at the own tie has
-- already read why it came off.
function actions.refused(inbox, lines)
    local police, reason = inbox.police, lines[1]
    local title = police.task and police.task.title
    local robbing = title and Robbery.titles[title]
    police.task = nil
    if title == "loose" and reason == "free" then return end
    police:say(robbing and Robbery.reasons[reason] or Police.reasons[reason] or Police.reasons.invalid)
end

function actions.card(inbox, lines)
    local id, number, age, wanted, drive, arms, name = unpack(Wire.split(lines[2] or "", "\t"))
    if not name then return end
    inbox.police.card = {id = tonumber(id), number = number, age = tonumber(age), wanted = wanted == "1", drive = drive == "1",
                         arms = arms == "1", name = name}
end

-- What a search has found. Robbers also learn how many cents they may still take.
function Police.contents(lines)
    local id, cash, left = unpack(Wire.split(lines[2] or "", "\t"))
    local bags = {id = tonumber(id), cash = tonumber(cash) or 0, left = tonumber(left), rows = {}}
    for i = 3, #lines do
        local bag, good, count, serials, place, depth = unpack(Wire.split(lines[i], "\t"))
        if depth and Goods[good] then
            bags.rows[#bags.rows + 1] = {bag = bag, good = good, name = Goods[good].name, count = tonumber(count), serials = serials,
                                         place = place, depth = tonumber(depth)}
        end
    end
    return bags
end

function actions.bags(inbox, lines) inbox.police.bags = Police.contents(lines) end

function actions.task(inbox, lines)
    local title, seconds = (lines[1] or ""):match("^(%l+) (%d+)$")
    if title then inbox.police.task = {title = title, at = clock.now(), seconds = tonumber(seconds)} end
end

function actions.done(inbox) inbox.police.task = nil end
function actions.packed(inbox, lines) inbox.police:say("Gesichert: " .. lines[1]) end

function actions.towed(inbox, lines)
    local plate, yard = (lines[1] or ""):match("^([^\t]+)\t(.+)$")
    if plate then inbox.police:say(plate .. " steht jetzt hier: " .. yard) end
end

function actions.traces(inbox, lines)
    local list = {}
    for i = 2, #lines do
        local id, kind, x, z = lines[i]:match("^(%d+) (%l+) (%-?[%d.]+) (%-?[%d.]+)$")
        if id then list[#list + 1] = {id = tonumber(id), kind = kind, x = tonumber(x), z = tonumber(z)} end
    end
    inbox.police.traces = list
end

function actions.crew(inbox, lines)
    local list = {}
    for i = 2, #lines do
        local id, sign, state, x, z = lines[i]:match("^(%d+) (%d+) ([1-4]) (%-?%d+) (%-?%d+)$")
        if id then
            list[#list + 1] = {id = tonumber(id), sign = tonumber(sign), state = tonumber(state), x = tonumber(x), z = tonumber(z)}
        end
    end
    inbox.police.crew, inbox.police.crewAt = list, clock.now()
end

-- The barriers belong to the world, which outlives the inbox.
local function barriers(inbox)
    return inbox.world and inbox.world.barriers
end

function actions.barrier(inbox, lines)
    if barriers(inbox) then barriers(inbox):read(lines[1] or "") end
end

function actions.unbarrier(inbox, lines)
    if barriers(inbox) then barriers(inbox):remove(tonumber(lines[1])) end
end

function actions.barriers(inbox, lines)
    local list = barriers(inbox)
    if not list then return end
    list:clear()
    for i = 2, #lines do list:read(lines[i]) end
end

function Police.actions.police(inbox, data)
    local lines = Wire.split(data, "\n")
    local verb, rest = lines[1]:match("^(%l+) ?(.*)$")
    if not actions[verb] then return end
    lines[1] = rest
    actions[verb](inbox, lines)
end

return Police
