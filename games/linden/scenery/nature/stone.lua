local Materials = require("games.linden.scenery.materials")
local Stone = {}
local sin, cos, abs = math.sin, math.cos, math.abs
local granite = Materials.palette(Materials.rock, {
    {0x5c5e59, 0x777a76, 0x838682, 0x93968d, 0xb7b8ac},
    {0x555859, 0x686f70, 0x787e81, 0x8c9393, 0xa2aca9},
    {0x6a6259, 0x82796d, 0x918879, 0xa09784, 0xbcb19c},
    {0x595b50, 0x717467, 0x808275, 0x8e9282, 0xb6b799},
})

local function band(g, a, b, c, d, color)
    g:triangle(a.x,a.y,a.z, b.x,b.y,b.z, c.x,c.y,c.z, color)
    g:triangle(a.x,a.y,a.z, c.x,c.y,c.z, d.x,d.y,d.z, color)
end

-- Keep only two radial sections in memory while stitching the faces around the ridge.
local function section()
    return {foot = {}, lip = {}, seam = {}, shoulder = {}, cap = {}}
end

local function flank(g, a, b, detail, colors, cut, k, quartz)
    local color = colors[cut < 0 and 2 or 3]
    if detail == 2 then
        band(g, a.foot, a.cap, b.cap, b.foot, color)
        return
    end
    if detail == 0 then
        band(g, a.foot, a.lip, b.lip, b.foot, colors[2])
        local trace = quartz and colors[5] or colors[1]
        band(g, a.lip, a.seam, b.seam, b.lip, cut > 0.08 and trace or color)
        band(g, a.seam, a.shoulder, b.shoulder, b.seam, color)
    else
        band(g, a.foot, a.shoulder, b.shoulder, b.foot, color)
    end
    band(g, a.shoulder, a.cap, b.cap, b.shoulder, colors[k > 0.35 and 4 or 3])
end

-- Cut sloping facets around an off-centre ridge, retaining the same planes at a distance.
local function stone(g, x, y, z, w, h, d, seed, detail, colors)
    local sides = detail == 0 and 14 or 7
    local tilt = seed * 1.87
    local sx, sz = 0.11 * cos(tilt), 0.11 * sin(tilt)
    local topX, topZ = x + w * sx, z + d * sz
    local block = 0.14 + 0.15 * (seed % 5)
    local a, b = section(), section()
    for i = 0, sides do
        local angle = seed + (i % sides) * 2 * math.pi / sides
        local u, v = cos(angle), sin(angle)
        local k = cos(angle - tilt)
        local cut = sin(angle * 3 + seed * 0.71)
        local radius = (0.48 + 0.039 * cut) / math.max(abs(u), abs(v))^block
        local cap = (0.53 + 0.07 * (seed % 4) + 0.09 * cut) * radius
        local foot = radius * (detail == 0 and 1 or 1.045)
        if detail == 2 then cap = cap + radius * 0.064 end
        b.foot.x, b.foot.y, b.foot.z = x + w * u * foot, y - h * 0.46, z + d * v * foot
        b.cap.x, b.cap.z = topX + w * u * cap, topZ + d * v * cap
        b.cap.y = y + h * (0.849 + 0.099 * k + 0.047 * sin(angle * 4))
        if detail < 2 then
            local r = radius * (0.91 + 0.1 * k + 0.08 * sin(angle * 5 + seed))
            b.shoulder.x = x + w * (u * r + sx * 0.23)
            b.shoulder.y = y + h * (0.48 + 0.17 * k + 0.094 * cut)
            b.shoulder.z = z + d * (v * r + sz * 0.23)
        end
        if detail == 0 then
            local edge = radius * (1.025 + 0.04 * sin(angle * 5))
            b.lip.x, b.lip.z = x + w * u * edge, z + d * v * edge
            b.lip.y = y + h * (0.21 + 0.125 * k + 0.047 * cut)
            b.seam.x, b.seam.z = x + w * u * (edge - 0.006), z + d * v * (edge - 0.006)
            b.seam.y = b.lip.y + h * (0.014 + 0.009 * cut)
        end
        if i > 0 then
            flank(g, a, b, detail, colors, cut, k, seed % 3 == 0)
            g:triangle(a.cap.x,a.cap.y,a.cap.z, topX,y+h,topZ, b.cap.x,b.cap.y,b.cap.z, colors[4])
        end
        a, b = b, a
    end
end

function Stone.boulder(g, x, y, z, rock, detail)
    stone(g, x, y, z, rock.w, rock.h, rock.d, rock.variant, detail, granite[rock.variant % #granite + 1])
end

-- Sample every fragment at its own position, especially on steep mountainsides.
function Stone.fragments(g, cell, rock, height)
    local seed = rock.variant
    local colors = granite[seed % #granite + 1]
    for i = 1, 5 do
        local a = seed * 1.7 + i * 2.4
        local s = (0.25 + 0.065 * sin(a * 31)) / i^0.63
        local r = 0.46 + 0.052 * sin(a)
        local x, z = rock.x + rock.w * r * cos(a), rock.z + rock.d * r * sin(a)
        stone(g, x - cell.x, height(x, z), z - cell.z, rock.w * s, rock.h * s * 0.74, rock.d * s, seed + i, 2, colors)
    end
end

function Stone.scree(g, cell, x, z, seed, height)
    local radius = 0.1 + seed * 0.38
    local colors = granite[math.floor(seed * #granite) + 1]
    for i = 1, 3 do
        local a = seed * 57 + i * 2.4
        local r = i == 1 and 0 or radius * (1 + sin(a) * 0.37)
        local size = radius / i
        local u, v = x + r * cos(a), z + r * sin(a)
        stone(g, u - cell.x, height(u, v), v - cell.z, size * 1.8, size * 0.76, size * 1.5, a, 2, colors)
    end
end

return Stone
