local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local Street = require("games.linden.editor.roles.street")
local Templates = require("games.linden.editor.templates")
local first = #Templates.names - #Street

assert(os.ensureDirectory("build"))
local lookbook = arg[3] == "lookbook"
window.open(lookbook and 2100 or 1800, lookbook and 2160 or 1000, "Streetwear", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- Switch only the swatches and patterns of the same purchased cut.
local function options(slot, body)
    local straps = {{23, 46, 2}, {23, 46, 1}, {5, 33, 3}, {40, 25, 3}}
    local jeans = {{128, 1}, {27, 2}, {26, 3}, {3, 1}}
    local feet = slot == "shoes"
    local name = "street-" .. slot .. "-" .. body
    Studio.sheet(renderer, name, 4, 2, function(p, i)
        local look = Look.decode(Templates.codes[first + (feet and 13 or 14)])
        local index = (i - 1) % 4 + 1
        look.body, look.coat, look.top = body, 1, 8
        if feet then
            look.bottom = index == 1 and 29 or index == 3 and 27 or 1
            look.bottomColor = index == 3 and 26 or 17
            if look.bottom == 1 then look.skirt, look.skirtColor = 2, index == 2 and 23 or 73 end
            look.shoeColor, look.shoeAccent, look.shoePattern = unpack(straps[index])
        else
            look.bottomColor, look.boxerPattern = unpack(jeans[index])
        end
        p.state.look, p.yaw = Look.encode(look), i > 4 and 2.92 or 0.4
        p.tilt = feet and -0.32 or 0
        local scale = body == 1 and 1.075 or 1
        return (feet and 2.45 or 5.25) * scale, (feet and 0.19 or 0.58) * scale, 3
    end)
end

-- Keep the same camera and light across the front, back, walking and seated views.
local function inspect(index, body, seated)
    local look = Look.decode(Templates.codes[first + index])
    look.body = body or look.body
    local name = ("street-%02d-%d"):format(index, look.body)
    if seated then name = name .. "-seat" end
    Studio.sheet(renderer, name, 4, 2, function(p, i)
        local angles = {0, 1.35, 3.13, -0.30, 0.25, 2.7, 0.6, -0.77}
        p.yaw, p.id, p.state.look = angles[i], 1, Look.encode(look)
        if i == 6 or i == 7 then p.speed, p.lead, p.state.walk = i == 6 and 1.5 or 5.8, 60, 1 end
        if i == 8 then p.state.sitting = true end
        local scale = look.body == 1 and 1.075 or 1
        if seated then
            p.yaw, p.lead, p.speed, p.state.sitting = (i - 1) * 0.52, nil, 0, true
            p.tilt = i < 5 and -0.08 or 0.14
            return 3.95 * scale, 0.61 * scale, 3
        end
        if i == 4 or i == 5 then return 4.0 * scale, (i == 4 and 1.27 or 0.87) * scale, 3 end
        if i == 8 then return 6.6 * scale, 0.64 * scale, 3 end
        return 8.4 * scale, 0.86 * scale, 3
    end)
end

local slot = arg[3]
if lookbook then
    local font = require("engine.client.fonts").new()
    local UI = require("games.linden.ui.panel")
    local swapped = arg[4] == "swap"
    Studio.sheet(renderer, swapped and "Streetwear-swap" or "Streetwear", 4, 4, function(p, i)
        local look = Look.decode(Templates.codes[first+i])
        if swapped then look.body = 3 - look.body end
        p.state.look = Look.encode(look)
        local scale = look.body == 1 and 1.075 or 1
        p.yaw, p.id = i%2 == 0 and -0.22 or 0.19, 1
        return 19.13 * scale, 0.8 * scale, 3
    end, function(i, x, y, w, h)
        local cy = y + h/2 - 43
        local width = font.bold:width(Street[i][1], 23, 0) + 77
        overlay.rect(x - width/2, cy-20, width, 40, 10, 0xee11232a)
        UI.label(font.bold, ("%02d"):format(i), x-width/2+14, cy, 19, 0x91e2c6, 32)
        UI.label(font.bold, Street[i][1], x+17, cy, 23, 0xfff9ee, w-75, "center")
    end)
elseif slot == "shoes" or slot == "jeans" then
    for body = 1, 2 do options(slot, body) end
elseif tonumber(slot) then
    inspect(tonumber(slot), tonumber(arg[4]), arg[5] == "seat")
else
    for index = 1, #Street do
        if slot == "fit" then
            inspect(index, 1)
            inspect(index, 2)
        else
            inspect(index)
        end
    end
end
print("PASS streetwear | " .. (slot or "models"))
