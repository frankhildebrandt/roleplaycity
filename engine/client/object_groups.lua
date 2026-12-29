local Visibility = require("engine.client.object_visibility")
local clear = require("table.clear")
local Groups = {}
Groups.__index = Groups

function Groups.new()
    return setmetatable({
        batches = ObjectGroups.new(), shapes = {}, ids = {}, slots = {},
        active = {}, fixed = {}, mobile = {},
    }, Groups)
end

-- Pass the small LOD history to the streaming predictor in one call.
function Groups:remember(levels)
    local history = self.batches:history()
    for i, item in ipairs(self.fixed) do
        local level = history:byte(i) - 1
        levels[item] = level >= 0 and level or nil
    end
end

-- Static placements, including their ID and transform, survive a change of viewing region.
local function register(self, objects, item)
    local shape = item.shape
    local id = self.ids[shape]
    if not id then
        id = #self.shapes + 1
        self.ids[shape], self.shapes[id] = id, shape
    end
    local range, close, middle = Visibility.limits(objects, item)
    local slot = self.batches:add(id, math.min(2, #shape.levels - 1), objects.levels[item] or -1,
                                  item.cx, item.cz, item.radius, range, close, middle,
                                  item.x, item.y, item.z, item.yaw, item.scale)
    self.slots[item] = slot
    return slot
end

-- Re-evaluate only doors and movable furniture on every draw.
function Groups:refresh(objects)
    local movable = objects.dynamic and objects.dynamic.ids
    clear(self.fixed)
    clear(self.mobile)
    clear(self.active)
    self.items = objects.nearby
    for _, item in ipairs(self.items) do
        if not item.shape.levels or item.door or (movable and movable[item]) or
            (objects.labor and objects.labor.hidden[item]) then
            self.mobile[#self.mobile + 1] = item
        else
            local index = #self.fixed + 1
            self.fixed[index] = item
            self.active[index] = self.slots[item] or register(self, objects, item)
        end
    end
    self.batches:select(self.active)
end

function Groups:draw(objects, renderer, camera, sx, sz, shadow)
    if self.items ~= objects.nearby then self:refresh(objects) end
    local batches, eye = self.batches, camera.eye
    batches:collect(eye.x, eye.z, sx, sz, shadow or -1, camera.reflected or false,
                    clock.now(), objects.transition or 0)
    while true do
        local id = renderer:group(batches)
        if id == 0 then break end
        batches:bind(id, objects:asset(self.shapes[id]).model)
    end
    return self.mobile
end

return Groups
