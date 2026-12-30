-- The lining below open cloth has to hide the skin on every cut, not only on the ones it was drawn for.
local Corvane = require("games.linden.character.corvane")
local Look = require("games.linden.character.look")
local Materials = require("games.linden.character.materials")
local Openwork = require("games.linden.character.openwork")
local Studio = require("tests.studio")
local Swimwear = require("games.linden.character.swimwear")
local columns, rows = 6, 4
local jersey, net, thinnest = 3, 16, 7

window.open(1500, 1200, "Futter", true)
window.limit(0)
local renderer = Renderer.new(512, require("engine.client.shader"))

-- Find the bikini that is sewn like the first selectable lining.
local function bikini(slot, half)
    for index = 2, Look.limits[slot] do
        local cut, pack = Swimwear.source({[slot] = index}, slot)
        if cut == Materials.linings[half][1].cut and not pack then return index end
    end
    error("The smallest lining has no " .. slot)
end
local top, bottom = bikini("swimTop", "ChestCover"), bikini("swimBottom", "HipCover")

local function base(body, skin)
    local look = Look.neutral()
    look.body, look.skin, look.hair, look.outfit, look.trousers = body, skin, 9, 8, 8
    look.bra, look.briefs, look.lower = 1, 1, 5
    return look
end

local function capture(body, skin, back, dress)
    local picture = Studio.sheet(renderer, nil, columns, rows, function(p, i)
        local look = base(body, skin)
        dress(look, i)
        p.id, p.yaw, p.state.look = 1, back and math.pi or 0, Look.encode(look)
        return 6.4, body == 1 and 1.18 or 1.08, 2
    end)
    return picture.pixels
end

local function differing(light, dark, visit)
    for offset = 1, #light, 4 do
        if math.abs(light:byte(offset) - dark:byte(offset)) > 12 then visit((offset - 1) / 4) end
    end
end

-- Colour only the two minimum patches under a reference dress. Real outfits choose their own lining.
local function minimum(body, back, dye)
    local cover = Openwork.cover
    Openwork.cover = function() return 7, dye end
    local pixels = capture(body, 1, back, function(look)
        look.dress, look.dressCloth, look.dressSheer = 6, net, thinnest
    end)
    Openwork.cover = cover
    return pixels
end

-- A real bikini sits further from the body than the inset patches, so allow for its wider rim.
local function covered(body, back, bare)
    local w, h = window.renderSize()
    local function dyed(color)
        return function(look)
            -- Male figures have no lining on the chest, so only the lower half counts there.
            look.swimTop, look.swimTopColor = top, body == 1 and 1 or color
            look.swimBottom, look.swimBottomColor = bottom, color
        end
    end
    local dye, area = {}, {}
    local red = bare and minimum(body, back, 0xff0000) or capture(body, 1, back, dyed(46))
    local blue = bare and minimum(body, back, 0x0000ff) or capture(body, 1, back, dyed(12))
    differing(red, blue, function(pixel) dye[pixel] = true end)
    local margin = math.max(1, math.floor(h / (bare and 600 or 150)))
    for pixel in pairs(dye) do
        local inside = true
        for dy = -margin, margin, margin do
            for dx = -margin, margin, margin do inside = inside and dye[pixel + dy * w + dx] end
        end
        area[pixel] = inside or nil
    end
    return area
end

local function cuts(slot)
    local all = {}
    for cut in pairs(Corvane.cuts[slot]) do all[#all + 1] = cut end
    table.sort(all)
    return all
end

-- Every tile wears one top or body and one brief.
local bras, briefs = cuts("bra"), cuts("briefs")
local gowns, lined, plain = cuts("dress"), {}, {}
for i = 1, math.max(#bras, #briefs) do
    lined[i] = {bra = bras[(i - 1) % #bras + 1], briefs = briefs[(i - 1) % #briefs + 1]}
end
-- A dress inherits the covers from the underwear. Without it only the minimum patches apply.
for _, cut in ipairs(gowns) do
    lined[#lined + 1] = {dress = cut, bra = 2, briefs = 3}
    plain[#plain + 1] = {dress = cut}
end

local failures, glimpses, solids = {}, 0, 0
local function check(chosen)
    for _, view in ipairs({{1, false}, {1, true}, {2, false}, {2, true}}) do
        local body, back = unpack(view)
        local w, h = window.renderSize()
        local area, count = covered(body, back, chosen == plain), 0
        for _ in pairs(area) do count = count + 1 end
        assert(count > 24 * 60, "Missing reference")
        for start = 1, #chosen, columns * rows do
            local function wear(cloth, stage)
                return function(look, i)
                    for slot, cut in pairs(chosen[start + i - 1] or chosen[start]) do
                        look[slot], look[slot .. "Cloth"], look[slot .. "Sheer"] = cut, cloth, stage
                    end
                end
            end
            -- A thong leaves parts of the area bare in any cloth. Only the pixels its solid twin hides count.
            local solid, open = wear(jersey, 2), wear(net, thinnest)
            local bare, seen = {}, {}
            differing(capture(body, 1, back, solid), capture(body, 6, back, solid), function(pixel)
                bare[pixel], solids = true, solids + 1
            end)
            differing(capture(body, 1, back, open), capture(body, 6, back, open), function(pixel)
                glimpses = glimpses + 1
                local edge = bare[pixel] or bare[pixel - 1] or bare[pixel + 1] or bare[pixel - w] or bare[pixel + w]
                if edge or not area[pixel] then return end
                local tile = 1 + math.floor(pixel % w / (w / columns)) + columns * math.floor(pixel / w / (h / rows))
                seen[tile] = (seen[tile] or 0) + 1
            end)
            for tile, n in pairs(seen) do
                local garment = chosen[start + tile - 1]
                -- The border may shift by a pixel where a capelet or a wide front hangs well clear of the body.
                if garment and n > 0.02 * count / (columns * rows) then
                    failures[#failures + 1] = ("Body %d %s, dress %s, bra %s, briefs %s: %d pixels of skin"):format(
                        body, back and "back" or "front", garment.dress or "-", garment.bra or "-", garment.briefs or "-", n)
                end
            end
        end
    end
end
check(lined)
check(plain)
assert(#failures == 0, table.concat(failures, "\n"))
-- The net has to show skin elsewhere, or the comparison would prove nothing.
assert(glimpses > 1.1 * solids, "The open cloth shows nothing")
print(("PASS lining | %d outfits in net on two rigs, front and back"):format(#lined + #plain))
