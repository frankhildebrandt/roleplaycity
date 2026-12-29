-- Wire recipes contain bounded data only. Neither receivers nor the live server evaluate Lua.
local Recipe = {limit = 4096, format = 1}

function Recipe.identifier(value)
    return type(value) == "string" and #value <= 24 and value:match("^[a-z][a-z0-9_]*$") ~= nil
end

function Recipe.integer(value, maximum, field)
    local n = tonumber(value)
    assert(n and n >= 1 and n <= maximum and n % 1 == 0, field .. " ist ungültig")
    return n
end

local function line(...)
    local fields = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        assert(type(v) == "string" or type(v) == "number", "Text oder Zahl erwartet")
        v = tostring(v)
        assert(v ~= "" and not v:find("%c"), "Leeres Feld oder Steuerzeichen")
        fields[i] = v
    end
    return table.concat(fields, "\t")
end

-- Run the trusted author's hooks once, collecting a finite list of calls for each lifecycle phase.
function Recipe.compile(module, id, anchor)
    assert(type(module) == "table" and module.id == id and Recipe.identifier(id), "Paketkennung prüfen")
    assert(type(module.requires) == "table" and #module.requires > 0, "Benötigte Dienste fehlen")
    local lines = {
        line("package", Recipe.format, id, module.version, module.stateVersion),
        line("requires", unpack(module.requires)),
        line("anchor", ("%.3f"):format(anchor.x), ("%.3f"):format(anchor.z),
             ("%.2f"):format(anchor.yaw), ("%.3f"):format(anchor.lift or 0)),
    }
    local function emit(name, ...)
        assert(#lines < 48, "Zu viele Einträge")
        lines[#lines + 1] = line(name, ...)
    end
    assert(type(module.start) == "function", "start fehlt")
    module.start(emit)
    emit("stop")
    if module.stop then module.stop(emit) end
    local code = table.concat(lines, "\n")
    assert(#code <= Recipe.limit, "Paket zu groß")
    return code
end

local function fields(row)
    assert(#row > 0 and not row:find("[%z\1-\8\10-\31\127]"), "Ungültige Zeile")
    local values = {}
    for v in (row .. "\t"):gmatch("([^\t]*)\t") do
        assert(v ~= "" and #values < 12, "Ungültige Feldanzahl")
        values[#values+1] = v
    end
    return values
end

local function parse(code, services)
    assert(type(code) == "string" and #code <= Recipe.limit, "Paket zu groß")
    local rows = {}
    for row in (code .. "\n"):gmatch("([^\n]*)\n") do
        assert(#rows < 48, "Zu viele Einträge")
        rows[#rows+1] = fields(row)
    end
    local head, wants = rows[1], rows[2]
    assert(head and #head == 5 and head[1] == "package" and Recipe.identifier(head[3]), "Ungültiger Paketkopf")
    assert(head[2] == tostring(Recipe.format), "Inkompatible Paketversion")
    local spec = {id = head[3], version = Recipe.integer(head[4], 999999, "Version"),
                  stateVersion = Recipe.integer(head[5], 999, "Zustandsversion"), code = code}
    assert(wants and wants[1] == "requires" and #wants > 1, "Benötigte Dienste fehlen")
    local allowed = {}
    for i = 2, #wants do
        local name = wants[i]
        assert(services.available[name], "Fehlender Dienst " .. name)
        assert(not allowed[name], "Dienst doppelt " .. name)
        allowed[name] = true
    end
    assert(rows[3] and rows[3][1] == "anchor", "Standort fehlt")
    local stopped = false
    for i = 3, #rows do
        local r = rows[i]
        if r[1] == "stop" then
            assert(not stopped and #r == 1, "Ungültiges Paketende")
            stopped = true
        else
            local action = (stopped and services.stop or services.start)[r[1]]
            assert(action, "Unbekannte Aktion " .. r[1])
            assert(not action.needs or allowed[action.needs], "Dienst nicht deklariert für " .. r[1])
            assert(#r == action.count + 1, "Falsche Feldanzahl für " .. r[1])
            action.add(spec, unpack(r, 2))
        end
    end
    assert(stopped, "Paketende fehlt")
    services.check(spec)
    return spec
end

function Recipe.read(code, services)
    local ok, result = pcall(parse, code, services)
    if ok then return result end
    return nil, (tostring(result):gsub("^.-:%d+: ", ""))
end

return Recipe
