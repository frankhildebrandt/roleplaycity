local Outline = require("games.linden.vehicles.coachwork.outline")
local dark, soft, metal, screen = 0x12181b, 0x242c30, 0xb8c1be, 0x24414c
-- Everything in front of the seats. All places count from the floor point of the driver, like the instruments and the
-- steering wheel that interior.lua adds.
local Cockpit = {}

-- The dashboard from the windscreen over its edge and a band of wood down to the knees: Z, height and the colour up to
-- the next place. A model may give the line above this band a colour of its own, like that of a "seam".
local function section(body)
    local s, spec = body.shape, body.spec
    local wood, leather = s.trim.wood, s.trim.leather
    local start = {s.cabin.cowl + 0.03 - spec.seatZ, s.cabin.base - 0.035 - spec.seatY, soft}
    if not body.near then return {start, {-0.7,1, wood}, {-0.66,0.87, dark}, {-0.72,0.7}} end
    return {start, {-0.79,1.012, soft}, {-0.7,1.004, soft}, {-0.674,0.985, soft}, {-0.667,0.957, s.trim.seam or metal}, {-0.664,0.95, wood},
            {-0.66,0.872, metal}, {-0.663,0.865, leather}, {-0.672,0.79, dark}, {-0.73,0.69, dark}, {-0.85,0.62}}
end

-- Half the width of the cabin. Above the belt or a low cowl the pillars of the windscreen lean in.
local function room(body, y, z)
    local s, hull = body.shape, body.hull
    if y < math.min(s.belt, s.cabin.base) then return s.lining end
    local v, t = hull:locate(z, y)
    return math.min(s.lining, hull:at("house", v, t, 0.04)[1])
end

-- The middle of the dashboard comes a little closer than its ends.
local function dashboard(body)
    local spec, profile, rows, count = body.spec, section(body), {}, body:steps(6, 1)
    for i = 0, count do
        rows[i+1] = {}
        for k, p in ipairs(profile) do
            local bow = k > 1 and 0.035*(1 - math.cos(math.pi/2 * i/count)) or 0
            local y, z = spec.seatY + p[2], spec.seatZ + p[1] - bow
            rows[i+1][k] = {room(body, y, z) * i/count, y, z}
        end
    end
    body:grid(rows, function(_, k) return profile[k][3] end)
end

-- A hood shades both instruments.
local function hood(body)
    local spec, rows, count = body.spec, {}, 12
    local y, z = spec.seatY + 0.927, spec.seatZ
    for i = 0, count do
        local a = math.pi * i/count
        local x, rise = math.cos(a), math.sin(a)^0.6
        rows[i+1] = {
            {spec.seatX + 0.2*x, y + 0.045 + 0.055*rise, z - 0.8}, {spec.seatX + 0.205*x, y - 0.03 + 0.14*rise, z - 0.6},
            {spec.seatX + 0.195*x, y - 0.03 + 0.13*rise, z - 0.6}, {spec.seatX + 0.19*x, y - 0.03 + 0.125*rise, z - 0.68},
        }
    end
    body:grid(rows, soft, true, true)
end

-- A raised bar along the middle with rounded edges.
local function bar(body, from, to, low, high, half, color)
    local rows = {}
    for k, z in ipairs({from, to}) do
        local loop = Outline.round({{-half,low}, {half,low}, {half,high}, {-half,high}}, 0, 0.02, 3, {1,1,1,1})
        for i, p in ipairs(loop) do
            rows[i] = rows[i] or {}
            rows[i][k] = {p[1], p[2], z}
        end
    end
    local face = {}
    for i, row in ipairs(rows) do face[i] = row[2] end
    body:grid(rows, color, true, true)
    body:fill(face, color, true, true)
end

local function console(body)
    local spec, trim, g = body.spec, body.shape.trim, body.g
    local y, z = spec.seatY, spec.seatZ
    bar(body, z - 0.75, z + 0.3, y + 0.2, y + 0.455, 0.1, dark)
    bar(body, z - 0.02, z + 0.29, y + 0.4, y + 0.515, 0.092, trim.leather)
    g:box(0, y+0.458, z-0.34, 0.16, 0.008, 0.52, trim.wood)
    g:box(0, y+0.478, z-0.3, 0.046, 0.04, 0.07, metal)
    g:box(0, y+0.985, z-0.665, 0.33, 0.15, 0.022, 0x0c1013, 0, -0.16)
    g:box(0, y+0.985, z-0.652, 0.31, 0.13, 0.004, screen, 0, -0.16)
    g:box(0, y+0.915, z-0.655, 0.24, 0.008, 0.014, metal)
end

local function mirror(body)
    local p = body.hull:house(0, 0.84)
    body.g:box(0, p[2], p[3]+0.075, 0.23, 0.062, 0.022, dark, 0, 0.12)
    body.g:box(0, p[2], p[3]+0.088, 0.215, 0.049, 0.004, 0x93a9ae, 0, 0.12)
    body.g:box(0, p[2]+0.04, p[3]+0.05, 0.022, 0.05, 0.03, dark)
end

-- The wall before the feet, which meets the lining of the doors at both ends. Where the seats stand between the wheels
-- it steps forward in the middle and leaves low housings for them below the dashboard.
local function footwell(body)
    local spec, s = body.spec, body.shape
    local x, z, low, high = s.lining, 0.03 - spec.axle + spec.radius, spec.seatY + 0.2, math.min(s.belt, s.cabin.base) - 0.03
    local back = math.max(z, s.cabin.cowl + s.cabin.post)
    local ahead, rows = math.min(z, math.max(s.cabin.cowl + 0.03, spec.seatZ - 1.05)), {}
    local top = z > spec.seatZ - 0.73 and spec.seatY + 0.7 or high
    for i, p in ipairs({{0,ahead,high}, {s.arch.front,ahead,high}, {s.arch.front,z,top}, {x,z,top}, {x,back,top}}) do
        rows[i] = {{p[1],low,p[2]}, {p[1],top,p[2]}, {p[1],p[3],ahead}}
    end
    body:grid(rows, dark, true)
end

-- The dashboard alone, with the instruments, the column of the steering wheel and the console beside the driver.
function Cockpit.panel(body)
    local spec, g = body.spec, body.g
    local x, y, z = spec.seatX, spec.seatY, spec.seatZ
    dashboard(body)
    if not body.near then return end
    hood(body)
    console(body)
    g:tube(x,y+0.86,z-0.69, x,y+0.955,z-0.45, 0.055,0.042,12,dark)
end

function Cockpit.build(body)
    Cockpit.panel(body)
    footwell(body)
    if body.near then mirror(body) end
end

return Cockpit
