local Mesh = require("games.linden.character.accessories.mesh")
local rubber, band, brass = 0x182b32, 0x137779, 0xf3b332
local lens, sky = 0x327887, 0xb7e6dc

-- Twin glass ports, a soft nose pocket and a second stage with a purge button and corrugated hose.
return Mesh.cached(function(mesh, look, far)
    if look.body == 2 then mesh:scale(0.94, 0.96, 0.94) end
    for side = -1, 1, 2 do
        local x = 41*side
        mesh:oval(x, 0, -157, 48, 41, 38, rubber)
        mesh:oval(x, 2, -184, 46, 37, 17, band)
        mesh:oval(x, 3, -194, 40, 31, 12, lens)
        mesh:box(side*86, 2, -81, 11, 24, 153, rubber)
        if not far then
            mesh:box(side*89, 2, -119, 13, 30, 29, brass)
            mesh:box(side*92, 3, -119, 10, 18, 19, rubber)
            mesh:tube({x-20, 7, -205}, {x-5, 23, -203}, 2.7, sky)
            mesh:tube({x-10, 5, -206}, {x+3, 19, -204}, 1.1, sky)
            mesh:tube({side*88, 2, -10}, {side*67, 2, 45}, 11, rubber)
            mesh:tube({side*67, 2, 45}, {0, 3, 68}, 11, rubber)
        end
    end
    mesh:oval(0, -23, -182, 21, 31, 24, rubber)
    mesh:box(0, 16, -196, 16, 10, 9, brass)
    mesh:tube({0,-73,-151}, {0,-73,-222}, 33, rubber, 37, 12)
    mesh:tube({0,-73,-222}, {0,-73,-228}, 30, brass, nil, 12)
    if far then return end
    mesh:tube({0,-73,-228}, {0,-73,-234}, 23, band, nil, 12)
    for i = -1, 1 do mesh:box(0, -73+i*8, -234, 24, 4, 3, rubber) end
    local path = {{24,-72,-198},{73,-78,-204},{115,-99,-186},{143,-122,-145},
                  {159,-135,-80},{166,-143,-10},{163,-149,43},{150,-171,87}}
    for i = 2, #path do mesh:tube(path[i-1], path[i], 11, rubber) end
    mesh:tube(path[1], {54,-76,-201}, 15, 0x98b2b1)
end, Mesh.eyes)
