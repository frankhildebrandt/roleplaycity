local Local = require("engine.packages.local_source")
local Program = require("games.linden.labor.program")
local Models = require("games.linden.labor.models")
local Lab = {}
Lab.__index = Lab

function Lab.new()
    return setmetatable({models={}, generation=0}, Lab)
end

function Lab:reset()
    for _, asset in pairs(self.models) do asset.model:release() end
    self.models, self.program, self.frame, self.failure, self.last = {}, nil, nil, nil, nil
end

-- Evaluate the actual first frame before committing code, state, transforms or private colliders.
function Lab:reload(path, id, anchor, world, me, fresh)
    local current = not fresh and self.program and self.program.id == id and self.program
    local next, err = Local.try(Program.open, path, id, anchor, current)
    if not next then return nil, err end
    local frame, reason = Local.try(Program.evaluate, next, world, me, self.models, 0, "load")
    if not frame then return nil, reason end
    self.program, self.frame, self.failure, self.last = next, frame, nil, nil
    self.generation = self.generation+1
    return self:status()
end

-- A new export replaces the old GPU model only after the Lua probe accepts the new geometry.
function Lab:model(root, id, world, me)
    local n = 0
    for _ in pairs(self.models) do n = n+1 end
    if n >= 8 and not self.models[id] then return nil, "Acht Modelle geladen. Probe zuerst zurücksetzen." end
    local next, err = Local.try(Models.open, root, id, world.objects.library[id])
    if not next then return nil, err end
    local old = self.models[id]
    self.models[id] = next
    if self.program then
        local frame, reason = Local.try(Program.evaluate, self.program, world, me, self.models, 0, "model", id)
        if not frame then
            self.models[id] = old
            next.model:release()
            return nil, reason
        end
        self.frame, self.failure = frame, nil
    end
    if old then old.model:release() end
    self.generation = self.generation+1
    return ("%s · %d LOD · %d Kollisionen · nur lokal"):format(id, #next.shape.levels, #next.shape.colliders)
end

function Lab:step(world, me, dt, event, value)
    if not self.program then return nil, "Erst eine Bauprobe laden" end
    if self.failure then return nil, self.failure end
    local frame, err = Local.try(Program.evaluate, self.program, world, me, self.models, dt, event, value)
    if not frame then
        self.failure = err
        return nil, err
    end
    self.frame = frame
    return true
end

function Lab:advance(world, me, now, interact)
    if self.program and self.frame.world ~= world then self:reset() end
    if not self.program or self.failure then return end
    local elapsed = self.last and now - self.last or 0
    if self.last and elapsed < 1/60 and not interact then return end
    self.last = now
    return self:step(world, me, math.min(0.1, math.max(0, elapsed)), interact and self.frame.prompt and "use" or nil)
end

function Lab:visible(me)
    local p = self.program
    if p and not self.failure and (me.x-p.anchor.x)^2 + (me.z-p.anchor.z)^2 < 32^2 then
        p.seen = true
    end
end

function Lab:status()
    local lines = {"Lokales Lua-Labor · Fassung " .. self.generation}
    local p, frame = self.program, self.frame
    if p then
        local a = p.anchor
        lines[#lines+1] = ("%s · %.3f %.3f %.2f %.3f · %d Modelle · %d Körper"):format(
            p.id, a.x, a.z, a.yaw, a.lift, #frame.items, #frame.boxes)
        if frame.prompt then lines[#lines+1] = "Y · " .. frame.prompt end
    end
    local details = {}
    for id in pairs(self.models) do details[#details+1] = "GLB " .. id end
    for key, value in pairs(p and p.state or {}) do
        details[#details+1] = key .. "=" .. tostring(value):gsub("%c", " "):sub(1, 80)
    end
    table.sort(details)
    for i = 1, math.min(22, #details) do lines[#lines+1] = details[i] end
    if self.failure then lines[#lines+1] = "Angehalten · " .. self.failure end
    return table.concat(lines, "\n")
end

return Lab
