local Materials = require("games.linden.scenery.materials")
-- Pillars, cornices and sills are stone, the frames and bars of windows are painted in the same colour.
local cream = 0xf1dfbc
local Kit = {trim = Materials.concrete + cream, frame = cream, slate = Materials.roof + 0x425665, iron = 0x31464b, glass = Materials.glass + 0x4b6979}
Kit.__index = Kit

function Kit.new(g, b, detail)
    return setmetatable({g = g, b = b, detail = detail}, Kit)
end

-- A half turn around Y preserves winding and puts the entrance on the street.
function Kit:box(x, y, z, w, h, d, color, roll, pitch)
    local g, b, s = self.g, self.b, self.b.facing
    g:box(b.x + s * x, b.y + y, b.z + s * z, w, h, d, color, 0, (pitch or 0) * s, (roll or 0) * s)
end

-- A dark line on a level floor that swallows this share of its light, see Geometry::joint.
function Kit:joint(x, y, z, w, d, darkness)
    local g, b, s = self.g, self.b, self.b.facing
    g:joint(b.x + s * x, b.y + y, b.z + s * z, w, d, darkness)
end

function Kit:tube(x, y, z, tx, ty, tz, r, tip, sides, color)
    local g, b, s = self.g, self.b, self.b.facing
    g:tube(b.x + s * x, b.y + y, b.z + s * z, b.x + s * tx, b.y + ty, b.z + s * tz, r, tip, sides, color)
end

function Kit:tri(x, y, z, u, v, w, a, h, c, color)
    local g, b, s = self.g, self.b, self.b.facing
    g:triangle(b.x + s * x, b.y + y, b.z + s * z, b.x + s * u, b.y + v, b.z + s * w,
               b.x + s * a, b.y + h, b.z + s * c, color)
end

-- What the callback draws hangs below this height. The heading along the hem turns with a turned frame.
function Kit:hem(top, draw, heading)
    local first = self.g:vertexCount()
    draw()
    self.g:hem(first, self.b.y + top, heading or 0)
end

-- Washing hangs from this height and swings as a whole.
function Kit:sheet(top, draw)
    local first = self.g:vertexCount()
    draw()
    self.g:sheet(first, self.b.y + top, 0)
end

-- What the callback draws flies from the pole at this place.
function Kit:flag(x, z, draw)
    local first, b = self.g:vertexCount(), self.b
    draw()
    self.g:flag(first, b.x + b.facing * x, b.z + b.facing * z)
end

function Kit:body(w, d, top, color)
    self:box(0, (top - 1.5) / 2, 0, w, top + 1.5, d, color)
    if self.detail <= 1 then self:box(0, -0.5, 0, w + 0.14, 1.92, d + 0.14, Materials.concrete + 0x928678) end
end

-- Keep the underside of the overhang closed even when the fascia is omitted.
function Kit:gable(x, z, w, d, y, top, wall, roof, alongX, flush)
    -- Stand the fascia above a closed wall cap, keeping the stepped facade flush.
    if self.detail <= 1 and not flush then y = y + 0.02 end
    local u, v = w / 2, d / 2
    if alongX then u, v = v, u end
    for s = -1, 1, 2 do
        local dx, dz = s * u, s * v
        if alongX then
            self:tri(x + dz, y, z + dx, x + dz, y, z - dx, x + dz, top, z, wall)
            self:tri(x + dz, y, z - dx, x - dz, y, z - dx, x - dz, top, z, roof)
            self:tri(x + dz, y, z - dx, x - dz, top, z, x + dz, top, z, roof)
        else
            self:tri(x - dx, y, z + dz, x + dx, y, z + dz, x, top, z + dz, wall)
            self:tri(x + dx, y, z + dz, x + dx, y, z - dz, x, top, z - dz, roof)
            self:tri(x + dx, y, z + dz, x, top, z - dz, x, top, z + dz, roof)
        end
    end
    if self.detail <= 1 then
        self:box(x, y - 0.1, z, w, 0.2, d, roof)
    else
        local left, right, back, front = x - w / 2, x + w / 2, z - d / 2, z + d / 2
        self:tri(left, y, back, right, y, back, right, y, front, roof)
        self:tri(left, y, back, right, y, front, left, y, front, roof)
    end
end

function Kit:spire(w, d, y, top, roof)
    for s = -1, 1, 2 do
        local x, z = s * w / 2, s * d / 2
        self:tri(-x, y, z, x, y, z, 0, top, 0, roof)
        self:tri(x, y, z, x, y, -z, 0, top, 0, roof)
    end
end

-- Flat facade details keep window rows cheap, including the two side walls.
local function panel(self, x, y, z, w, h, color, side, window)
    local upper = color
    if window and Materials.isPane(color) then
        color, upper = Materials.window(color)
    end
    local dx = side and 0 or (z < 0 and -w or w) / 2
    local dz = side and (x < 0 and w or -w) / 2 or 0
    local lo, hi = y - h / 2, y + h / 2
    self:tri(x - dx, lo, z - dz, x + dx, lo, z + dz, x + dx, hi, z + dz, color)
    self:tri(x - dx, lo, z - dz, x + dx, hi, z + dz, x - dx, hi, z - dz, upper)
end

-- Only these empty buildings also use plain panels for windows, except in the skyline. Coastal shop doors use Kit.glass.
local panes = {house = true, chalet = true, block = true, barn = true, depot = true, terminal = true, captain = true, terrace = true}
function Kit:panel(x, y, z, w, h, color, side)
    local kind = self.b.kind
    local furnished = panes[kind] or (kind == "frontage" and color ~= self.glass)
    local window = Materials.isFramed(color) or (furnished and (self.detail < 3 or self.b.fine) and h >= 0.9 and h <= 3.2)
    panel(self, x, y, z, w, h, color, side, window)
end

function Kit:windowColor(x, y, z, color)
    if (math.floor(3 * x + 7 * y + z) + self.b.seed) % 9 < 4 then return Materials.lit + color % 0x1000000 end
    return color
end

-- Glass of this size with a painted frame around it, which looks the same from every distance.
function Kit:framed(x, y, z, w, h, color, side)
    self:panel(x, y, z, w + 2 * Materials.casing, h + 2 * Materials.casing, Materials.framed(color), side)
end

function Kit:window(x, y, z, w, h, color)
    local s = z < 0 and -1 or 1
    self:framed(x, y, z + s * 0.055, w, h, self:windowColor(x, y, z, color))
    if self.detail == 0 then
        self:box(x, y - h / 2 - 0.08, z + s * 0.08, w + 0.35, 0.14, 0.29, self.trim)
    else
        self:panel(x, y - h / 2 - 0.08, z + s * 0.07, w + 0.35, 0.14, self.trim)
    end
end

function Kit:door(x, z, w, h, color)
    self:box(x, h / 2, z, w + 0.28, h + 0.26, 0.23, self.trim)
    self:panel(x, h / 2, z + 0.13, w, h, color)
    if self.detail ~= 0 then return end
    panel(self, x, h * 0.72, z + 0.15, w * 0.78, h * 0.36, self.glass)
    self:panel(x, h * 0.72, z + 0.16, 0.06, h * 0.36, color)
    self:box(x + w * 0.37, 1.13, z + 0.2, 0.075, 0.25, 0.11, 0xdcb464)
end

return Kit
