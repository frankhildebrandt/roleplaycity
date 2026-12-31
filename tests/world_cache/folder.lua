-- A directory of its own for one test, with a few tools for the files in it.
local Folder = {}
Folder.__index = Folder

function Folder.new()
    local path = os.tmpname()
    os.remove(path)
    path = path .. "-world"
    assert(os.ensureDirectory(path))
    return setmetatable({path = path, names = {}}, Folder)
end

function Folder:at(name)
    self.names[#self.names + 1] = name
    return self.path .. "/" .. name
end

function Folder:write(name, text)
    local path = self:at(name)
    local file = assert(io.open(path, "wb"))
    file:write(text)
    file:close()
    return path
end

function Folder:read(name)
    local file = io.open(self.path .. "/" .. name, "rb")
    if not file then return end
    local text = file:read("*a")
    file:close()
    return text
end

-- The names of the files in a directory without any others below it.
function Folder:list(name)
    local windows = package.config:sub(1, 1) == "\\"
    local path = self.path .. "/" .. name
    local pipe = assert(io.popen(windows and 'dir /b "' .. path:gsub("/", "\\") .. '"' or 'ls "' .. path .. '"'))
    local names = {}
    for line in pipe:lines() do names[#names + 1] = line end
    pipe:close()
    return names
end

return Folder
