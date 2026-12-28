local Layer = require("games.linden.tattoos.layer")
local pageBytes = Layer.bytes * Layer.batch
local Painting = {}

local function publish(inbox, id, stream)
    inbox.ink[id] = {base = stream.base, count = stream.count, token = stream.token, canvas = stream.canvas}
end

function Painting.forget(inbox, id)
    if inbox.loading and inbox.loading[id] then
        inbox.painter:cancel(id)
        inbox.loading[id] = nil
    end
    inbox.streams[id], inbox.ink[id] = nil, nil
end

-- Keep the active canvas on the main thread. A remote journal is painted offscreen until complete.
function Painting.append(inbox, id, stream, data)
    if InkCanvas and data ~= "" then
        if not inbox.ink[id] then
            inbox.painter = inbox.painter or InkLoader.new()
            inbox.loading = inbox.loading or {}
            inbox.loading[id] = stream
            for start = 1, #data, pageBytes do
                inbox.painter:append(id, data:sub(start, start + pageBytes - 1))
            end
            return
        end
        stream.canvas = stream.canvas or InkCanvas.new()
        for start = 1, #data, pageBytes do
            assert(stream.canvas:append(data:sub(start, start + pageBytes - 1)))
        end
    end
    if stream.loaded == stream.count then publish(inbox, id, stream) end
end

-- Never wait for a worker or show a partially painted figure.
function Painting.flush(inbox)
    if not inbox.loading then return end
    for id, stream in pairs(inbox.loading) do
        if stream.loaded == stream.count then
            local canvas = inbox.painter:take(id)
            if canvas then
                stream.canvas, inbox.loading[id] = canvas, nil
                publish(inbox, id, stream)
            end
        end
    end
end

return Painting
