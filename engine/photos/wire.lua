-- One reliable ENet frame fits in 16 KiB. Bound the outstanding bytes well
-- below the gateway's UDP budget, leaving room for movement, voice and retries.
local Wire = {limit = 1536 * 1024, chunk = 9600, rate = 120 * 1024, window = 3}
Wire.results = {sent = true, kept = true, refused = true, invalid = true, busy = true, offline = true, unknown = true}

function Wire.packet(key, body, prefix)
    return (prefix or "photo ") .. key .. " " .. body
end

function Wire.header(data)
    local key, index = data:match("^([1-9]%d*) ()")
    if key and #key <= 7 then return key, data:sub(index) end
end

return Wire
