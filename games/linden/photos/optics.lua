-- The arithmetic of a full-frame camera. The height of the photograph is 24 mm, distances are metres.
local Optics = {height = 24, circle = 0.03, pupil = 0.05}
local atan, deg, log, max, rad, tan = math.atan, math.deg, math.log, math.max, math.rad, math.tan

-- "share" is the part of the window height that belongs to the photograph, see Optics.crop().
function Optics.focal(fov, share)
    return Optics.height / (2 * tan(rad(fov) / 2) * (share or 1))
end

function Optics.fov(focal, share)
    return deg(2 * atan(Optics.height / (2 * focal * (share or 1))))
end

-- The part of the height and width of the window that a 16:9 photograph covers.
function Optics.crop(width, height)
    return math.min(1, width / height * 9 / 16), math.min(1, height / width * 16 / 9)
end

-- The radius of the disc that a point at infinity becomes, as a share of the height of the photograph.
function Optics.disc(focal, stop, focus)
    local length = focal / 1000
    return length * length / (2 * stop * max(focus - length, Optics.pupil)) * 1000 / Optics.height
end

-- The radius of the opening in metres, which is how far the rays of one point spread over the lens.
function Optics.opening(focal, stop)
    return focal / 1000 / (2 * stop)
end

-- The nearest and the farthest distance that still look sharp. The farthest one is infinite beyond the hyperfocal one.
function Optics.zone(focal, stop, focus)
    local length = focal / 1000
    local hyperfocal = length * focal / (stop * Optics.circle) + length
    local reach = focus * (hyperfocal - length)
    return reach / (hyperfocal + focus - 2 * length), focus < hyperfocal and reach / (hyperfocal - focus) or math.huge
end

-- The exposure value at ISO 100. One more halves the light.
function Optics.value(stop, seconds, iso)
    return (log(stop * stop / seconds) - log(iso / 100)) / log(2)
end

local function adapt(row, r, g, b) return row[1] * r + row[2] * g + row[3] * b end

-- The colour of a glowing body in linear sRGB, after the fit by Kim et al. 2002.
local function glow(kelvin)
    local t = 1000 / kelvin
    local x = kelvin <= 4000 and ((-0.2661239 * t - 0.2343589) * t + 0.8776956) * t + 0.179910
        or ((-3.0258469 * t + 2.1070379) * t + 0.2226347) * t + 0.240390
    local y = kelvin <= 2222 and ((-1.1063814 * x - 1.34811020) * x + 2.18555832) * x - 0.20219683
        or kelvin <= 4000 and ((-0.9549476 * x - 1.37418593) * x + 2.09137015) * x - 0.16748867
        or ((3.0817580 * x - 5.87338670) * x + 3.75112997) * x - 0.37001483
    local X, Z = x / y, (1 - x - y) / y
    return max(0.01, adapt({3.2406, -1.5372, -0.4986}, X, 1, Z)), max(0.01, adapt({-0.9689, 1.8758, 0.0415}, X, 1, Z)),
        max(0.01, adapt({0.0557, -0.2040, 1.0570}, X, 1, Z))
end

-- How much red, green and blue count when this light shall look white. The island is white at 6500 K.
function Optics.balance(kelvin)
    local r, g, b = glow(kelvin)
    local r0, g0, b0 = glow(6500)
    r, g, b = r0 / r, g0 / g, b0 / b
    local bright = 0.2126 * r + 0.7152 * g + 0.0722 * b
    return r / bright, g / bright, b / bright
end

return Optics
