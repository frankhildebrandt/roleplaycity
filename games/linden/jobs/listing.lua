-- The people a new server starts with. The operator lists them in a file, one job for each figure.
local first = {polizei = 0, klinik = 5, werkstatt = 10}

-- Accept only plain data from the operator, never executable configuration.
local function parse(text)
    local list = {}
    for line in text:gmatch("[^\n]+") do
        line = line:gsub("#.*", "")
        if line:find("%S") then
            local account, group, grade = line:match("^%s*([%w_%-]+:[01])%s+(%a+)%s+([1-5])%s*$")
            if not account or #account > 18 or not first[group] or list[account] then return end
            list[account] = first[group] + tonumber(grade)
        end
    end
    return list
end

-- Read one bounded file into the numbers of the ranks. A missing or ambiguous one never grants a rank.
return function(path)
    local file = path and io.open(path, "rb")
    if not file then return {} end
    local data, err = file:read(256 * 1024 + 1)
    file:close()
    local list = not err and #(data or "") <= 256 * 1024 and parse(data or "")
    if not list then io.stderr:write("Invalid duty roster. Nobody was assigned from it.\n") end
    return list or {}
end
