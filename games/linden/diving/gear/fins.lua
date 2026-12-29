local Mesh = require("games.linden.character.accessories.mesh")
local rubber, blade, trim = 0x162831, 0x139792, 0xffc442

-- A cupped blade, two stiff ribs and a toe box wrap each animated foot.
return Mesh.cached(function(mesh, look, far)
    if look.body == 2 then mesh:scale(0.94, 0.94, 0.92) end
    mesh:oval(0,-54,-130, 73,63,121, rubber)
    mesh:box(0,-99,-271, 150,22,280, rubber)
    mesh:box(0,-99,-460, 181,19,174, blade)
    for side = -1, 1, 2 do
        mesh:tube({side*50,-61,56}, {side*65,-62,-120}, 12, rubber)
        mesh:tube({side*64,-64,-165}, {side*93,-93,-563}, 16, rubber, 11)
        mesh:tube({side*60,-71,-227}, {side*81,-83,-539}, 8, trim, 5)
        mesh:box(side*51,-95,-545, 83,16,51, rubber)
        if not far then
            mesh:tube({side*58,-61,45}, {0,-48,66}, 11, trim)
            mesh:box(side*36, -93, -355, 35, 18, 319, blade)
            mesh:box(side*35, -87, -478, 19, 12, 96, trim)
            mesh:box(side*65, -62, -45, 20, 31, 49, blade)
        end
    end
    mesh:box(0,-95,-399, 19,23,250, rubber)
end)
