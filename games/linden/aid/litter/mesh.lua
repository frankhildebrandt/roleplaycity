-- The stretcher on its trolley. The head lies towards -Z, whoever pushes it stands behind the feet at +Z.
local Mesh = {length = 2.02, width = 0.62, top = 0.84, handle = {x = 0.23, y = 0.97, z = 1.1}}
local orange, steel, rubber, cover, white, strap = 0xe2793a, 0xaab6b8, 0x23292c, 0x1f5f66, 0xf1f0ea, 0x2a3338

function Mesh.build(g, level)
    local near, sides = level == 0, level == 0 and 8 or 5
    g:box(0,0.775,0, 0.54,0.11,1.92,cover)
    g:box(0,0.835,-0.76, 0.46,0.1,0.34,white)
    g:box(0,0.7,0, 0.56,0.05,1.96,orange)
    for s = -1, 1, 2 do
        local x = s*0.28
        g:tube(x,0.7,-0.98, x,0.7,0.98, 0.022,0.022,sides,steel)
        g:tube(x,0.7,0.97, s*Mesh.handle.x,Mesh.handle.y,Mesh.handle.z, 0.018,0.018,sides,steel)
        for t = -1, 1, 2 do
            g:tube(x,0.17,0.72*t, x,0.66,-0.56*t, 0.018,0.018,sides,steel)
            g:tube(x-0.024,0.075,0.74*t, x+0.024,0.075,0.74*t, 0.075,0.075,near and 12 or 6,rubber)
            g:box(x,0.14,0.74*t, 0.07,0.08,0.05,steel)
        end
        g:box(x,0.87,-0.1, 0.02,0.02,0.72,steel)
        g:box(x,0.79,-0.44, 0.02,0.17,0.02,steel)
        g:box(x,0.79,0.24, 0.02,0.17,0.02,steel)
    end
    g:tube(-Mesh.handle.x,Mesh.handle.y,Mesh.handle.z, Mesh.handle.x,Mesh.handle.y,Mesh.handle.z, 0.018,0.018,sides,rubber)
    for _, z in ipairs({-0.72, 0.72}) do g:tube(-0.28,0.17,z, 0.28,0.17,z, 0.015,0.015,sides,steel) end
    for _, z in ipairs({-0.25, 0.45}) do g:box(0,0.834,z, 0.545,0.012,0.06,strap) end
end

return Mesh
