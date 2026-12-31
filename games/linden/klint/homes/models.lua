-- One shared model for every kind of furniture, for as long as a loaded storey uses it.
local Models = {}
Models.__index = Models

function Models.new()
    return setmetatable({list={}},Models)
end

-- Another storey may load the same model during the pause. An unfinished set can be released at any time.
function Models:fill(batches,items,pause)
    for _,p in ipairs(items) do
        local file = p.shape.file
        local batch = batches[file]
        if not batch then
            if not self.list[file] then pause() end
            local shared = self.list[file] or {model=StaticModel.new(file),users=0}
            self.list[file] = shared
            shared.users = shared.users+1
            batch = {model=shared.model,stream={}}
            batches[file] = batch
        end
        local t = batch.stream
        local i = #t
        t[i+1],t[i+2],t[i+3],t[i+4],t[i+5] = p.x,p.y,p.z,p.yaw,p.scale
    end
end

function Models:release(batches)
    for file in pairs(batches or {}) do
        local shared = self.list[file]
        shared.users = shared.users-1
        if shared.users==0 then
            shared.model:release()
            self.list[file] = nil
        end
    end
end

function Models:draw(renderer,batches)
    for _,batch in pairs(batches) do renderer:objects(batch.model,0,batch.stream) end
end

return Models
