local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- A dye swap reveals exposed knee stockings and socks even in the crease behind a bent leg.
local function capture(renderer, setup, color, trousers)
    local name = "kimmnaht-layers.raw"
    Studio.sheet(renderer, name, 6, 2, function(p, i)
        local look, distance, height = setup(p, i)
        if trousers then
            look.shoeColor, look.shoeAccent = color, color
        else
            look.stockings, look.stockingsColor = 7, color
            look.socks, look.socksColor = 2, color + 1
        end
        p.state.look = Look.encode(look)
        return distance, height, 1.5
    end)
    local path = "build/" .. name
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(path))
    return pixels
end

local function scan(a, b, index, w, h)
    local width, height = w / 6, h / 2
    local x = (index - 1) % 6 * width
    local y = math.floor((index - 1) / 6) * height
    local count, first = 0, height
    for row = 0, height - 1 do
        local offset = ((y + row) * w + x) * 4 + 1
        for at = offset, offset + width * 4 - 1, 4 do
            local r, _, blue = a:byte(at, at + 2)
            local rr, _, bb = b:byte(at, at + 2)
            if math.abs((r - rr) - (blue - bb)) > 21 then
                first = math.min(row, first)
                count = count + 1
            end
        end
    end
    return count, first / height
end

return function(renderer, cuts, setup, body, mode, trousers)
    local w, h = window.renderSize()
    local a = capture(renderer, setup, 8, trousers)
    local b = capture(renderer, setup, 12, trousers)
    assert(#a == w * h * 4 and #a == #b)
    for i, cut in ipairs(cuts) do
        local count, first = scan(a, b, i, w, h)
        local label = ("Rig %d overknee %d %s"):format(body, cut, mode)
        if trousers then
            assert(first > 0.62 and count > 100, label .. " boot should only appear below the hem")
        else
            assert(count == 0, label .. " visible hosiery in " .. count .. " pixels")
        end
    end
end
