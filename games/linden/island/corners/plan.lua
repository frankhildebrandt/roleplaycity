-- Local footprints and heights serve both the solid volumes and the tile meshes.
local function part(kind, x, z, w, h, d, y)
    return {kind = kind, x = x, z = z, w = w, h = h, d = d, y = y or 0}
end

local function seat(x, z)
    return part("bench", x, z, 2.44, 0.49, 0.64)
end

return {
    {
        id = "netzhof", from = "sued", x = 386, z = 3542,
        parts = {
            part("container", -5.42, -0.62, 2.46, 2.6, 6.1),
            part("screen", 1.04, -3.88, 10.46, 3.2, 0.28),
            part("fence", 6.07, -0.25, 0.27, 2.16, 3.52),
            part("post", -3.8, -0.1, 0.23, 3.2, 0.23),
            part("post", 2.79, -0.1, 0.23, 3.2, 0.23),
            part("awning", -0.5, -1.96, 7.24, 0.22, 4.4, 3.2),
            part("winch", 6.01, -2.91, 0.42, 5.69, 0.42),
            part("jib", 4.63, -2.91, 2.34, 0.27, 0.24, 4.925),
            part("crates", 4.54, -2.89, 2.24, 1.74, 1.38),
            part("crates", -4.85, 3.23, 2.24, 0.87, 1.38),
            part("drum", 2.76, 1.68, 0.76, 0.94, 0.76),
            seat(-0.45, -2.87),
        },
    },
    {
        id = "schoepfwerk", from = "marsch", x = 808, z = 1592,
        parts = {
            part("chimney", -4.7, -2.62, 1.96, 8.44, 1.96),
            part("brick", 0.43, -3.87, 8.38, 3.14, 0.48),
            part("ruin", -4.38, 0.06, 0.53, 1.82, 3.4),
            part("ruin", -4.38, 2.63, 0.53, 0.93, 1.74),
            part("pump", 3.53, -2.22, 3.52, 2.24, 2.18),
            part("culvert", 4.34, 1.56, 1.56, 1.56, 2.14),
            seat(-1.32, -2.56),
        },
    },
    {
        id = "funkstelle", from = "kap", x = -918, z = -6538,
        parts = {
            part("mast", -4.8, -2.62, 1.74, 10.6, 1.74),
            part("station", 1.32, -3.75, 7.38, 3.08, 0.4),
            part("station", 4.81, -1.56, 0.4, 3.08, 3.98),
            part("vent", 3.51, 0.63, 3, 3.08, 0.4),
            part("station", -2.17, 0.63, 0.4, 3.08, 0.4),
            part("roof", 1.32, -1.54, 7.96, 0.28, 5.34, 3.08),
            part("receiver", 3.4, -3.04, 1.88, 2.14, 0.86),
            part("spool", -4.18, 1.3, 1.47, 0.91, 1.47),
            part("barrier", 3.83, 3.74, 3.1, 0.8, 0.62),
            seat(0.26, -2.7),
        },
    },
}
