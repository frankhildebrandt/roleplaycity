local Beds = {}
Beds.__index = Beds

local function mattress(top, pillow)
    return {top = top, head = 0.642, lumbar = 0.17, back = 0.17, neck = 0.05, runner = 0.023, pillow = pillow}
end

-- Cover and head support in model metres. Split the incline between lumbar spine and shoulders.
local surfaces = {
    krankenhaus_liege = {top = 0.869, head = 0.778, lumbar = 0.09, back = 0.44, neck = 0.14},
    strand_liege = {top = 0.42, head = 0.778, lumbar = 0.09, back = 0.44, neck = 0.14},
    krankenhaus_bett = {top = 0.825, head = 0.740, lumbar = 0.04, back = 0.06, neck = 0.14, board = 0.169},
    motel_einzelbett = mattress(0.648, 0),
    motel_doppelbett = mattress(0.648, 0.43),
    eigenheim_kojenbett = mattress(0.55, 0),
    eigenheim_sprossenbett = mattress(0.55, 0.43),
    eigenheim_polsterbett = mattress(0.55, 0.43),
    suedkap_sonnenliege = {top = 0.455, head = 0.778, lumbar = 0.10, back = 0.48, neck = 0.12},
}

-- Repeated floors reserve independent occupancy IDs without duplicating render instances.
function Beds.collect(items,offset)
    local beds = {count = #items}
    for _, item in ipairs(items) do
        local surface = surfaces[item.shape.id]
        if surface then
            local box, scale = item.shape.colliders[1], item.scale
            beds[#beds + 1] = setmetatable({
                id = offset + #beds + 1, item = item, x = item.x, z = item.z,
                y = item.y + surface.top * scale, head = surface.head * scale,
                runner = (surface.runner or 0) * scale,
                board = (surface.board or 0) * scale,
                pillow = (surface.pillow or 0) * scale, surface = surface,
                halfWidth = box.w * scale / 2, halfLength = box.d * scale / 2,
                c = math.cos(item.yaw), s = math.sin(item.yaw),
                yaw = item.yaw % (2 * math.pi) - math.pi,
            }, Beds)
        end
    end
    return beds
end

-- Number furniture in placement order, independent of streamed cells and client meshes.
function Beds.list(world)
    local objects = world and world.objects
    if not objects or not objects.all then return {} end
    if not objects.beds or objects.beds.count ~= #objects.all then
        objects.beds = Beds.collect(objects.all,0)
    end
    return objects.beds
end

function Beds:localPoint(point)
    local x, z = point.x - self.x, point.z - self.z
    return self.c*x - self.s*z, self.s*x + self.c*z
end

function Beds:point(x, z)
    return self.x + self.c*x + self.s*z, self.z - self.s*x + self.c*z
end

-- A double bed has two pillows but a single occupancy ID.
function Beds:lane(point)
    return self:localPoint(point) < 0 and -self.pillow or self.pillow
end

return Beds
