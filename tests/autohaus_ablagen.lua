local Objects = require("engine.world.objects")
local abs = math.abs

-- Use the furniture's axes so the same clearances hold for every showroom rotation.
return function(world, point)
    local function find(id, at)
        local found
        for _, item in ipairs(world.objects.all) do
            if item.shape.id == id and (item.x - at.x)^2 + (item.z - at.z)^2 < 0.6^2 then
                assert(not found and item.scale == 1, id)
                found = item
            end
        end
        return assert(found, id)
    end

    local function onTop(id, furniture, height, offset)
        local at = {x = furniture.x + offset * furniture.c, z = furniture.z - offset * furniture.s}
        local item = find(id, at)
        local box = Objects.volume(item, item.shape.bounds)
        assert(#item.shape.colliders == 0 and abs(box.y - furniture.y - height) < 0.0001, id)
        local dx, dz = box.x - at.x, box.z - at.z
        local angle = item.yaw - furniture.yaw
        local c, s = abs(math.cos(angle)), abs(math.sin(angle))
        return {
            x = dx * furniture.c - dz * furniture.s, z = dx * furniture.s + dz * furniture.c,
            rx = (box.w * c + box.d * s) / 2, rz = (box.w * s + box.d * c) / 2,
        }
    end

    for _, centre in ipairs({point(6.65, -4.13), point(-6.65, -10.54)}) do
        local desk = find("autohaus_beratungstisch", centre)
        local top = desk.shape.bounds.y + desk.shape.bounds.h / 2
        assert(abs(desk.y + top - centre.y - 0.780) < 0.0001)
        local book = onTop("autohaus_polstermusterbuch", desk, top, 0)
        local fan = onTop("autohaus_lackfaecher", desk, top, 0)
        for _, box in ipairs({book, fan}) do
            assert((abs(box.x) + box.rx)^2 + (abs(box.z) + box.rz)^2 < 0.543^2, "Overhanging sample")
        end
        assert(book.z + book.rz < fan.z - fan.rz, "Samples overlap")
    end

    local centre = point(0, -11.85)
    local counter = find("autohaus_verkaufstheke", centre)
    assert(abs(counter.y + 0.806 - centre.y - 0.818) < 0.0001)
    local folder = onTop("autohaus_auftragsmappe", counter, 0.806, 1.375)
    local keys = onTop("autohaus_schluessel", counter, 0.806, 1.375)
    for _, box in ipairs({folder, keys}) do
        assert(abs(box.x) + box.rx < 1.101 / 2 and abs(box.z) + box.rz < 0.715 / 2, "Outside oak shelf")
    end
    assert(folder.x + folder.rx < keys.x - keys.rx, "Folder covers keys")
end
