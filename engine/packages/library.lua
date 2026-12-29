local Recipe = require("engine.packages.recipe")
local Library = {limit = 12288, capacity = 8}
Library.__index = Library

function Library.new(services, revision)
    return setmetatable({
        services = services, revision = revision or 0, byID = {}, list = {}, commands = {}, apps = {},
        timers = {}, interactions = {},
    }, Library)
end

-- Construct a new registration scope off to the side. The current scope stays intact on any failure.
local function add(dst, spec)
    if dst.byID[spec.id] then return nil, "Paketkennung doppelt" end
    if #dst.list == Library.capacity then return nil, "Höchstens acht aktive Pakete" end
    if spec.command and dst.commands[spec.command] then return nil, "Befehl bereits belegt" end
    if spec.app and dst.apps[spec.app] then return nil, "App bereits belegt" end
    dst.byID[spec.id] = spec
    dst.list[#dst.list+1] = spec
    if spec.command then dst.commands[spec.command] = spec end
    if spec.app then dst.apps[spec.app] = spec end
    if spec.seconds then dst.timers[#dst.timers+1] = spec end
    if spec.radius then dst.interactions[#dst.interactions+1] = spec end
    return true
end

function Library:packet()
    local codes = {tostring(self.revision)}
    for _, spec in ipairs(self.list) do codes[#codes+1] = spec.code end
    return table.concat(codes, "\n\n")
end

function Library.restore(services, data)
    if not data or #data > Library.limit then return nil, "Ungültige Paketdatei" end
    local dst
    for code in (data .. "\n\n"):gmatch("(.-)\n\n") do
        if not dst then
            if not code:match("^%d+$") or #code > 10 then return nil, "Ungültige Revision" end
            dst = Library.new(services, tonumber(code))
        else
            local spec, err = Recipe.read(code, services)
            if not spec then return nil, err end
            local ok, conflict = add(dst, spec)
            if not ok then return nil, conflict end
        end
    end
    if not dst or dst:packet() ~= data then return nil, "Unvollständige Paketdatei" end
    return dst
end

function Library:prepare(request)
    local verb, payload = request:match("^(%a+)\n(.+)$")
    local spec, err, id
    if verb == "put" then
        spec, err = Recipe.read(payload, self.services)
        if not spec then return nil, err end
        id = spec.id
    elseif verb == "drop" and Recipe.identifier(payload) and self.byID[payload] then
        id = payload
    else
        return nil, "Paket oder Vorgang unbekannt"
    end
    local old = self.byID[id]
    if spec and old and spec.stateVersion ~= old.stateVersion then return nil, "Inkompatibler Zustand" end
    if spec and old and spec.version < old.version then return nil, "Ältere Paketversion" end
    if self.revision >= 9999999999 then return nil, "Revisionsgrenze erreicht" end
    local next = Library.new(self.services, self.revision+1)
    for _, entry in ipairs(self.list) do
        if entry ~= old then assert(add(next, entry)) end
    end
    if spec then
        local ok, conflict = add(next, spec)
        if not ok then return nil, conflict end
    end
    table.sort(next.list, function(a, b) return a.id < b.id end)
    if #next:packet() > Library.limit then return nil, "Speicherbudget für Live-Pakete erreicht" end
    return next, nil, id
end

-- Derive the rotation from game time so joining late or reloading never creates a second clock.
function Library:tick(stamp)
    for _, spec in ipairs(self.timers) do
        spec.special = math.floor(stamp / spec.seconds) % #spec.items + 1
    end
end

return Library
