-- The wheel arch of an upright body, in front (-1) or at the back (1). Places are Z and the height.
local Arch = {}
local black, liner = 0x1a2023, 0x12181b

-- From the front to the rear, with the straight ends below the hub.
function Arch.rim(body, sign, radius, low)
    local hull, list, count = body.hull, {}, body:steps(18, 8)
    local axle = sign*hull.axle
    if low then list[1] = {axle - radius, low} end
    for i = 0, count do
        local a = math.pi*i/count
        list[#list+1] = {axle - radius*math.cos(a), hull.hub + radius*math.sin(a)}
    end
    if low then list[#list+1] = {axle + radius, low} end
    return list
end

-- The metal above the wheel up to a level line.
function Arch.fender(body, sign, top, color)
    local rows = {}
    for i, p in ipairs(Arch.rim(body, sign, body.shape.arch.radius)) do
        rows[i] = {p, {p[1], (p[2]+top)/2}, {p[1], top}}
    end
    body:skin("wall", rows, color or body.paint)
end

-- A well of plain plastic keeps mud out of the body. One sees it from both sides.
function Arch.well(body, sign)
    local s, hull, rows, face = body.shape, body.hull, {}, {}
    for i, p in ipairs(Arch.rim(body, sign, s.arch.radius, s.low)) do
        rows[i] = {hull:at("wall", p[1], p[2], 0.004), {s.arch.depth, p[2], p[1]}}
        face[i] = rows[i][2]
    end
    face[#face+1] = face[1]
    for _, back in ipairs(body.near and {true, false} or {true}) do
        body:grid(rows, liner, back)
        body:fill(face, liner, back)
    end
end

-- The lip around the arch: a flat profile whose outer edge runs out on the metal.
function Arch.lip(body, sign)
    local s, rows = body.shape, {}
    local r, wide = s.arch.radius, s.arch.lip
    local profile = body.near and {{-0.002,0.03}, {-0.002,-0.008}, {0.004,-0.013}, {wide-0.008,-0.011}, {wide,0.002}}
        or {{0.001,-0.011}, {wide,-0.011}}
    for k, step in ipairs(profile) do
        for i, p in ipairs(Arch.rim(body, sign, r + step[1], s.low)) do
            rows[i] = rows[i] or {}
            rows[i][k] = {p[1], p[2], sink = step[2]}
        end
    end
    body:skin("wall", rows, s.arch.painted and body.paint or black)
end

return Arch
