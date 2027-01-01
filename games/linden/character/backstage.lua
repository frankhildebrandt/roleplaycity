-- Heavy work for figures: reading models and images, fitting meshes. A patient fitting leaves it to other threads and
-- goes on in a later frame. Everybody else gets the result at once. The callers need not know who is asking.
local Backstage = {}
local Library = {}
Library.__index = Library
local libraries, opening = {}, {}
local patient, deadline, start = false, 0, 0
-- A texture takes up to 3 ms on its way to the graphics card. It only sets out within this many seconds of a share.
local early = 0.0005

-- Go on with a patient fitting until "stop". The share of all figures in this frame began at "from". Return whether it is
-- done, and otherwise what it is waiting for.
function Backstage.resume(run, from, stop)
    patient, start, deadline = true, from, stop
    local success, result = coroutine.resume(run)
    patient = false
    if not success then error(debug.traceback(run, result), 0) end
    return coroutine.status(run) == "dead", result
end

-- Ask again for what a fitting is waiting for.
function Backstage.ready(awaited, from)
    start = from
    return awaited()
end

-- Hold a patient fitting until "ready" returns true.
function Backstage.wait(ready)
    while patient and not ready() do coroutine.yield(ready) end
end

-- End the share of this frame if its time is over.
function Backstage.rest()
    if patient and clock.now() >= deadline then coroutine.yield() end
end

-- Wait for a job and take its result to the graphics card.
function Backstage.take(job, ...)
    Backstage.wait(function() return job:ready() end)
    Backstage.rest()
    return job:take(...)
end

-- Open a model file once. Figures that need the same one share the work.
function Backstage.open(path)
    if libraries[path] then return libraries[path] end
    local rig
    if patient then
        opening[path] = opening[path] or RigJob.new(path)
        rig = Backstage.take(opening[path])
        opening[path] = nil
    else
        rig = Rig.new(path)
    end
    libraries[path] = libraries[path] or setmetatable({source = rig}, Library)
    return libraries[path]
end

function Library:part(name, weights, animated)
    if not patient then return self.source:part(name, weights, animated) end
    return Backstage.take(self.source:start(name, weights, animated))
end

-- "cloth" comes from the workshop, which may still be cutting it.
function Library:sew(name, weights, animated, cloth)
    if not patient then return self.source:sew(name, weights, animated, cloth) end
    Backstage.wait(function() return cloth:ready() end)
    return Backstage.take(self.source:startSewing(name, weights, animated, cloth))
end

function Library:has(name) return self.source:has(name) end
function Library:pose() return self.source:pose() end
function Library:field(weights) return self.source:field(weights) end

-- Put the softened view of the layers below onto a texture.
function Backstage.line(texture, layers, weights, animated)
    for _, layer in ipairs(layers) do layer.rig = layer.rig.source end
    if not patient then return Surface.lined(texture, layers, weights, animated) end
    return Backstage.take(LiningJob.new(layers, weights, animated), texture)
end

-- Let body hair grow on the finished figure.
function Backstage.hair(...)
    if not patient then return growHair(...) end
    return Backstage.take(HairJob.new(...))
end

-- Decode an image before the caller uploads it. The request has to be repeated in every frame, see Surface.trim.
function Backstage.decode(path)
    Backstage.wait(function() return Surface.prepare(path) and clock.now() < start + early end)
end

return Backstage
