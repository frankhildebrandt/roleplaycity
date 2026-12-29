local Objects = require("engine.world.objects")
local Selection = require("games.linden.labor.selection")
local Frame = {}
Frame.__index = Frame

local function number(n, max)
    assert(type(n) == "number" and math.abs(n) <= max, "Ungültiges Maß in der Bauprobe")
    return n
end

function Frame.new(world, anchor, models)
    local library, assets = {}, {}
    for id, asset in pairs(models) do
        library[id], assets[asset.shape] = asset.shape, asset
    end
    setmetatable(library, {__index = world.objects.library})
    local group = world.objects:group(anchor)
    group.world = {library=library, height=world.objects.height}
    return setmetatable({world=world, anchor=anchor, group=group, assets=assets, models=models,
                         items={}, hidden={}, boxes={}, names={}}, Frame)
end

-- Coordinates and angles are relative to the anchor or the object selected for replacement.
function Frame:add(key, id, p, source)
    assert(not self.sealed, "Alte Bauprobe")
    assert(type(key) == "string" and #key > 0 and #key <= 128 and not self.names[key], "Doppelte Objektkennung")
    assert(#self.items < 64, "Maximal 64 Objekte in einer Bauprobe")
    assert(self.group.world.library[id], "Modell erst mit linden_model_reload laden")
    local group = self.group
    if source then
        group = self.world.objects:group({x=source.x, z=source.z, yaw=math.deg(source.yaw)})
        group.world = self.group.world
    end
    local offset = {x=number(p.x or 0, 128), z=number(p.z or 0, 128), yaw=number(p.yaw or 0, 1e6),
                    scale=number(p.scale or (source and source.scale) or 1, 100)}
    local item = group:preview(id, offset)
    local base = source and source.y or self.world:height(self.anchor.x, self.anchor.z) + self.anchor.lift
    item.y = (p.ground and self.world:height(item.x, item.z) or base) + number(p.lift or 0, 128)
    self.items[#self.items+1], self.names[key] = item, item
    if p.solid ~= false then
        for _, b in ipairs(item.shape.colliders) do
            self.boxes[#self.boxes+1] = Objects.volume(item, b)
        end
    end
end

function Frame:hide(ref)
    assert(not self.sealed, "Alte Bauprobe")
    local item = Selection.find(self.world, ref, self.anchor)
    assert(not self.hidden[item], "Objekt bereits geändert")
    self.hidden[item] = true
    return item
end

function Frame:visit(left, back, right, front, visit)
    for _, box in ipairs(self.boxes) do
        if box.x+box.rx >= left and box.x-box.rx <= right and box.z+box.rz >= back
            and box.z-box.rz <= front and visit(box) then return true end
    end
end

-- Give project code values and commands only. Never expose the session, renderer or simulation.
function Frame:api(me, context)
    local a = self.anchor
    local distance = math.sqrt((me.x-a.x)^2 + (me.z-a.z)^2)
    context.distance, context.x, context.z, context.yaw = distance, a.x, a.z, a.yaw
    context.player = {x=me.x, z=me.z, yaw=math.deg(me.yaw), speed=me.speed or 0}
    context.prop = function(key, id, p) self:add(key, id, p or {}) end
    context.hide = function(ref) self:hide(ref) end
    context.replace = function(ref, id, p)
        local old = self:hide(ref)
        self:add(ref, id or old.shape.id, p or {}, old)
    end
    context.sky = function(hour, p)
        assert(not self.sealed, "Alte Bauprobe")
        p = p or {}
        self.hour = number(hour, 24) % 24
        self.weather = {math.max(0, number(p.clouds or 0.17, 1)), math.max(0, number(p.rain or 0, 1)),
                        math.max(0, number(p.fog or 0.035, 1)), math.max(0, number(p.wet or p.rain or 0, 1))}
    end
    context.walk = function(factor)
        assert(not self.sealed, "Alte Bauprobe")
        self.walk = math.max(0, number(factor, 1))
    end
    context.prompt = function(label, radius)
        assert(not self.sealed, "Alte Bauprobe")
        assert(type(label) == "string" and #label <= 100 and not label:find("%c"), "Ungültiger Hinweis")
        if distance <= number(radius or 3, 32) then self.prompt = label end
    end
    return context
end

return Frame
