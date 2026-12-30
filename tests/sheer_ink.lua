local Ink = require("games.linden.tattoos.codec")
local Studio = require("tests.studio")

local designs = {}
for _, region in ipairs({11, 16, 19, 20, 25, 26, 37, 38, 39, 40}) do
    local mark = Ink.default()
    mark.motif, mark.dye, mark.size = 12, 2, 8
    designs[region] = mark
end
local ink = assert(Ink.encode(designs))

-- Count pixels darkened by the same abdominal tattoo on both sides of the figure.
local function visibility(renderer, body, figure)
    local function frame(code)
        return Studio.sheet(renderer, nil, 4, 2, function(p, i)
            p.ink, p.yaw = code, i > 4 and math.pi or 0
            figure(p, function(look)
                look.top, look.bottom, look.dress, look.dressColor = 1, 1, 6, 9
                look.dressCloth = 14 + (i - 1) % 4
                if i % 4 == 0 then look.dressCloth, look.dressSheer = 16, 2 end
            end)
            return 3.5, body == 1 and 1.16 or 1.06
        end)
    end
    local bare, marked = frame(nil), frame(ink)
    local w, h = marked.width / 4, marked.height / 2
    for i = 1, 8 do
        local x, y = ((i - 1) % 4 + 0.5) * w, (i > 4 and 1.5 or 0.5) * h
        local changed, jumps = 0, 0
        for row = math.floor(y - h * 0.10), math.floor(y + h * 0.06) do
            for col = math.floor(x - w * 0.12), math.floor(x + w * 0.12) do
                local index = 4 * (row * marked.width + col) + 1
                local red = bare.pixels:byte(index)
                if red - marked.pixels:byte(index) > 25 then changed = changed + 1 end
                if math.abs(red - bare.pixels:byte(index + 4)) > 40 then jumps = jumps + 1 end
            end
        end
        print("ink", body, i, changed, jumps)
        -- Fine yarn blends across a pixel. Only seams and buttons should leave hard edges on the plain panel.
        if i % 4 == 1 then assert(jumps < w * h * 0.003, "Grainy fine net") end
        if i % 4 == 0 then assert(changed == 0, "Ink visible through opaque backing")
        else assert(changed > w * h * 0.001, "Missing ink through net " .. i) end
    end
end

-- Compare the same marks on skin, through open cloth and behind a closed lining.
return function(renderer, body, figure)
    visibility(renderer, body, figure)
    Studio.sheet(renderer, "stoffe-ink-" .. body, 5, 2, function(p, i)
        local column = (i - 1) % 5 + 1
        p.yaw, p.ink = i > 5 and math.pi or 0, ink
        figure(p, function(look)
            look.hair, look.top, look.bottom, look.lower = 9, 1, 1, 5
            if column == 1 then return end
            if column == 4 then
                look.top, look.bottom = 20, 31
                look.topCloth, look.bottomCloth = 16, 16
                return
            end
            look.dress, look.dressColor, look.dressCloth = 5, 9, 16
            if column == 3 then look.bra, look.briefs = 17, 1 end
            if column == 5 then look.dressSheer = 2 end
        end)
        return 3.5, body == 1 and 1.16 or 1.06
    end)
    Studio.sheet(renderer, "stoffe-ink-motion-" .. body, 6, 2, function(p, i)
        local column = (i - 1) % 6 + 1
        p.yaw, p.ink = i > 6 and 1.3 or 0.38, ink
        p.speed, p.lead, p.state.walk = 1.55, 55, 1
        figure(p, function(look)
            look.hair, look.top, look.bottom, look.lower = 9, 1, 1, 5
            if column <= 3 then
                look.dress, look.dressColor, look.dressCloth = 6, 9, 13 + column
            elseif column == 4 then
                look.top, look.topCloth, look.topColor, look.bottom = 20, 16, 9, 31
                look.bra, look.braChestCover = 14, 7
            elseif column == 5 then
                look.top, look.bottom, look.bottomCloth = 20, 31, 16
            else
                look.dress, look.dressColor, look.dressCloth = 5, 9, 16
                look.fullness, look.hipWidth, look.armSize = 9, 9, 9
            end
        end)
        return 5.3, body == 1 and 1.06 or 0.96, 3
    end)
end
