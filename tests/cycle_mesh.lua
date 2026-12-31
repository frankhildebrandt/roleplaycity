local min, max, abs = math.min, math.max, math.abs
local Mesh = {}

-- Keep the three corners together with the lower and upper bounds.
function Mesh.face(a, b, c)
    local face = {a, b, c}
    for i = 1, 3 do face[i+3], face[i+6] = min(a[i],b[i],c[i]), max(a[i],b[i],c[i]) end
    return face
end

local function apart(a, b)
    return a[4] > b[7] or b[4] > a[7] or a[5] > b[8] or b[5] > a[8] or a[6] > b[9] or b[6] > a[9]
end

-- Intersect the segment PQ with a triangle.
local function pierces(p, q, face)
    local a, b, c = face[1], face[2], face[3]
    local dx, dy, dz = q[1]-p[1], q[2]-p[2], q[3]-p[3]
    local ux, uy, uz = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local vx, vy, vz = c[1]-a[1], c[2]-a[2], c[3]-a[3]
    local hx, hy, hz = dy*vz-dz*vy, dz*vx-dx*vz, dx*vy-dy*vx
    local det = ux*hx+uy*hy+uz*hz
    if abs(det) < 1e-14 then return false end
    local sx, sy, sz = p[1]-a[1], p[2]-a[2], p[3]-a[3]
    local s = (sx*hx+sy*hy+sz*hz)/det
    local kx, ky, kz = sy*uz-sz*uy, sz*ux-sx*uz, sx*uy-sy*ux
    local t = (dx*kx+dy*ky+dz*kz)/det
    local along = (vx*kx+vy*ky+vz*kz)/det
    return s >= 0 and t >= 0 and s+t <= 1 and along >= 0 and along <= 1
end

-- Return the first place where two meshes cross.
function Mesh.crossing(one, other)
    for _, a in ipairs(one) do
        for _, b in ipairs(other) do
            if not apart(a,b) then
                for i = 1, 3 do
                    if pierces(a[i],a[i%3+1],b) or pierces(b[i],b[i%3+1],a) then return a[i] end
                end
            end
        end
    end
end

return Mesh
