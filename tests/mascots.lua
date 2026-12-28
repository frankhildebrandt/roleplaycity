local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")

local natural = {[17] = 6, [18] = 7, [19] = 2}
local suits = {[17] = 7, [18] = 5, [19] = 8}
local hoods = {[17] = 6, [18] = 5, [19] = 8}

-- Capture the transient shape at mesh lookup, before the next layer uses the same targets.
local function fitted(fit, look)
    local parts, targets = {}, {}
    local function add(name, texture, kind, color, shape, rig)
        assert(not parts[name] and texture == Fabrics.texture and kind == 15 and rig)
        local solo = targets.mascotSolo == 1
        assert(solo == (shape == look.build .. look.fitness .. ":solo"))
        parts[name] = {color = color, solo = solo}
        return parts[name]
    end
    fit(look, add, targets)
    assert(not next(targets))
    local count = 0
    for name, part in pairs(parts) do
        count = count + 1
        local printed = name:match("^costume%d") or name:match("^costumeBody%d")
        assert(part.variant == (printed and look.costumePrint or 1))
    end
    return parts, count
end

local function check(Costumes, body, suit, choice, shade)
    local look = Look.neutral()
    look.body, look.costume, look.costumeColor, look.costumePrint = body, suit, 6, 9
    look.mascotHead, look.mascotColor = choice, shade
    local head
    if choice == 1 and suits[suit] then head = suit end
    if choice > 2 then head = choice + 14 end
    assert(Costumes.head(look) == head and Costumes.masked(look) == (head ~= nil))
    assert(Costumes.mascot(look) == (suits[suit] ~= nil))
    local color = Fabrics.palette[shade - 1] or Fabrics.palette[suits[suit] and 6 or natural[head]]
    if suit == 1 then
        local pieces, count = fitted(Costumes.fitHead, look)
        assert(count == (head and hoods[head] + 1 or 0))
        if head then
            assert(pieces.costumeNeck.color == color)
            local hood = pieces["costumeHeadPlush" .. head]
            assert(hood.color == color and hood.solo == (head == 18))
        end
    elseif not head then
        local pieces, count = fitted(function(draft, add, targets)
            Costumes.fit(draft, add, {}, targets)
        end, look)
        assert(count == suits[suit] and pieces["costumeBody" .. suit].color == Fabrics.palette[6])
        assert(pieces["costumeBodyPlush" .. suit].solo == (suit == 19))
    else
        local pieces, count = fitted(Costumes.fitMascot, look)
        if head == suit and color == Fabrics.palette[6] then
            assert(count == (suit == 19 and 9 or 7) and pieces["costumePlush" .. head].color == color)
        else
            assert(count == suits[suit] + hoods[head])
            assert(pieces["costumeBodyPlush" .. suit].color == Fabrics.palette[6])
            assert(pieces["costumeHeadPlush" .. head].color == color)
            for _, part in pairs(pieces) do assert(not part.solo) end
        end
    end
    assert(look.costume == suit and look.mascotHead == choice and look.mascotColor == shade)
end

-- The attached owl mask disappears under an animal hood and returns with the exact original outfit.
local function owl(Costumes, body)
    local look = Look.neutral()
    look.body, look.costume, look.costumePrint = body, 12, 4
    local function fit(draft, add, targets)
        Costumes.fit(draft, add, {{color = 1}}, targets, {}, function() return {} end)
    end
    for _, choice in ipairs({1, 3, 4, 5, 2}) do
        look.mascotHead = choice
        local parts, count = fitted(fit, look)
        local prefix = choice > 2 and "costumeBody" or "costume"
        assert(count == 2 and parts[prefix .. "12"] and parts[prefix .. "Accent12"])
    end
end

return function(Costumes)
    assert(#Costumes.heads == 5 and #Costumes.headColors == #Fabrics.palette + 1)
    for i, label in ipairs(Fabrics.colors) do assert(Costumes.headColors[i + 1] == label) end
    for cut = 17, 19 do
        assert(Costumes.heads[cut - 14] == Costumes.names[cut])
        assert(Costumes.head({costume = cut}) == cut)
        for _, hidden in ipairs({"studio", "duty"}) do
            local look = {costume = cut, mascotHead = 4, [hidden] = true}
            assert(not Costumes.head(look) and not Costumes.masked(look) and not Costumes.mascot(look))
            assert(not Costumes.fitHead(look) and not Costumes.fitMascot(look))
        end
    end
    assert(not Costumes.head({costume = 18, swim = 8}))
    assert(Costumes.head({costume = 18, swim = 21}) == 18)
    assert(Costumes.head({costume = 18, swim = 8, mascotHead = 5}) == 19)
    assert(not Costumes.masked({costume = 12, swim = 8}))
    assert(Costumes.masked({costume = 12, mascotHead = 2}))
    for body = 1, 2 do
        owl(Costumes, body)
        for _, suit in ipairs({1, 17, 18, 19}) do
            for choice = 1, #Costumes.heads do
                for shade = 1, #Costumes.headColors do check(Costumes, body, suit, choice, shade) end
            end
        end
    end
    print("PASS mascot heads | both rigs, automatic pairs, bare suits, separate and mixed heads, all dyes")
end
