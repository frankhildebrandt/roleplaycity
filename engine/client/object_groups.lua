local Visibility = require("engine.client.object_visibility")
local clear = require("table.clear")
local Groups = {}
Groups.__index = Groups

function Groups.new()
    return setmetatable({batches = ObjectGroups.new(), shapes = {}, fixed = {}, mobile = {}}, Groups)
end

-- Keep the previous detail for the next streaming prediction and visibility query.
function Groups:remember(levels)
    for i, item in ipairs(self.fixed) do
        local level = self.batches:previous(i)
        levels[item] = level >= 0 and level or nil
    end
end

-- Door poses and furniture can change between frames. The rest can share immutable native transforms.
function Groups:refresh(objects)
    local batches, ids = self.batches, {}
    local movable = objects.dynamic and objects.dynamic.ids
    batches:clear()
    clear(self.shapes)
    clear(self.fixed)
    clear(self.mobile)
    self.items = objects.nearby
    for _, item in ipairs(self.items) do
        local shape = item.shape
        if not shape.levels or item.door or (movable and movable[item]) then
            self.mobile[#self.mobile + 1] = item
        else
            local id = ids[shape]
            if not id then
                id = #self.shapes + 1
                ids[shape], self.shapes[id] = id, shape
            end
            self.fixed[#self.fixed + 1] = item
            local range, close, middle = Visibility.limits(objects, item)
            batches:add(id, math.min(2, #shape.levels - 1), objects.levels[item] or -1,
                        item.cx, item.cz, item.radius, range, close, middle,
                        item.x, item.y, item.z, item.yaw, item.scale)
        end
    end
end

function Groups:draw(objects, renderer, camera, sx, sz, shadow)
    if self.items ~= objects.nearby then self:refresh(objects) end
    local batches, eye = self.batches, camera.eye
    for i = 1, batches:collect(eye.x, eye.z, sx, sz, shadow or -1, camera.reflected or false) do
        local shape = self.shapes[batches:shape(i)]
        renderer:group(objects:asset(shape).model, batches, i)
    end
    return self.mobile
end

return Groups
