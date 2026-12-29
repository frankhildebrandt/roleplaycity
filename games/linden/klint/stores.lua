-- The three north-side thresholds face Ravenmere Park. Persist their order for door IDs.
local function store(id, name, description, x, color, ink, mark, light)
    return {
        id=id, name=name, description=description, origin={x=x, z=11773, yaw=0},
        x=x, z=11776.5, yaw=0, color=color, ink=ink, mark=mark, light=light,
    }
end

local stores = {
    store("klintrook", "Rook Market", "24/7 · Lebensmittel und Getränke", 341, 0x16433e, 0xffc15e, "rook", 0xfff1cf),
    store("klintmorrow", "Morrow's", "Restaurant am Ravenmere Park", 379, 0x52292a, 0xf2cc91, "fork", 0xffb974),
    store("klintcutler", "Cutler & Pike", "Bekleidung und Anprobe", 437, 0x20262b, 0xd4b583, "lapel", 0xffdbac),
}
local clothier = stores[3]
clothier.service = "shop"
function clothier.sales(x, z)
    return math.abs(x) < 7 and z < -0.35 and z > -12
end

return stores
