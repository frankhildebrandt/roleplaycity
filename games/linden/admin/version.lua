-- The dedicated server runs in the release's world directory. Development builds have no manifest.
return function()
    local file = io.open("../release.json", "rb")
    if not file then return "lokal" end
    local header = file:read(4096) or ""
    file:close()
    local version = header:match('"version"%s*:%s*"(%d%d%d%d%.%d%d?%.%d+)"')
    local revision = header:match('"revision"%s*:%s*"(%x+)"')
    if revision and #revision == 40 then
        return (version and version .. "-" or "") .. revision:sub(1, 8)
    end
    return version or "lokal"
end
