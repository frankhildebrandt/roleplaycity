local Profiles = require("engine.profiles")
local Files = require("engine.records")
local Storage = {}
Storage.__index = Storage

-- Keep real disk tests self-contained, including the world records created alongside profiles.
function Storage.new()
    local path = os.tmpname()
    os.remove(path)
    assert(os.ensureDirectory(path))
    return setmetatable({path = path, files = {}}, Storage)
end

function Storage:open()
    local store, files = Profiles.new(self.path), self.files
    function store:writeGroup(changes)
        for id in pairs(changes) do
            local domain, key = id:match("^([^/]+)/(.+)$")
            if domain then files[self.directory .. "/world-" .. domain .. "-" .. Files.hex(key) .. ".dat"] = true end
        end
        return Profiles.writeGroup(self, changes)
    end
    return store
end

function Storage:close(accounts)
    local store = Profiles.new(self.path)
    for _, name in ipairs(accounts) do assert(os.remove(store:path(name))) end
    for path in pairs(self.files) do os.remove(path) end
    os.remove(self.path)
end

return Storage
