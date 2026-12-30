local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Slots = require("games.linden.editor.slots")

-- Render the real screens for wardrobe, shop and creation at every supported window size.
local sizes = {{1640, 1050}, {1280, 720}, {960, 600}, {800, 500}, {560, 420}}
local shop = {x = 330, z = 3454}

local function resize(w, h)
    window.resize(w, h)
    for _ = 1, 3 do
        window.begin()
        overlay.clear(0x10232b)
        window.finish()
    end
end

local function outfit()
    local look = Look.neutral()
    look.body, look.hair, look.skin, look.color = 2, 48, 3, 5
    for _, choice in ipairs({{"top", 20}, {"topColor", 12}, {"topPrint", 9}, {"coat", 54}, {"coatColor", 28},
            {"trouserCut", 3}, {"foundation", 5}, {"briefs", 6}, {"shoePair", 10}, {"socks", 2},
            {"ringL2", 2}, {"ringL4", 3}, {"ringR3", 2}, {"earL", 2}, {"earR", 2}}) do
        Dressing.set(look, unpack(choice))
    end
    return look
end

-- A long-time customer owns several hundred pieces.
local function collection(code)
    local owned, look = Ownership.initial(code), Look.neutral()
    for id = 2, 220 do
        look.top, look.topColor = id, id % 100 + 1
        look.coat, look.bottom, look.shoeCut = math.min(id, Look.limits.coat), math.min(id, Look.limits.bottom), id
        owned = Ownership.add(owned, look)
    end
    return owned
end

return function(renderer)
    local code = Look.encode(outfit())
    local profile = {name = "Mika Albers", age = 31, code = code, owned = collection(code)}
    local editor, size
    local function image(name)
        editor:render(renderer, 0)
        assert(window.screenshot(("build/garderobe-%s-%d.png"):format(name, size)))
        window.finish()
    end
    local function open(sheet)
        editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
        editor.profile, editor.remember, editor.economy = profile, {}, {}
        editor:open({x = shop.x, z = shop.z, state = {look = code}}, sheet)
    end
    local function visit(name)
        for _, slot in ipairs(Slots) do
            if slot.name == name then return editor:visit(slot) end
        end
        error(name)
    end
    local function catalogue(prefix)
        visit("Oberteil")
        editor:browse(1)
        for _, key in ipairs({"cuts", "occasions", "brands"}) do
            editor.picker:arrange(key)
            image(prefix .. "-" .. key)
        end
        editor:cancel()
    end
    for _, bounds in ipairs(sizes) do
        size = bounds[1]
        resize(unpack(bounds))
        open(false)
        image("laden")
        visit("Maske")
        image("laden-leer")
        visit("Gürtel")
        image("laden-guertel")
        catalogue("laden")
        editor:set("top", 150)
        visit("Oberteil")
        image("laden-neu")
        open(true)
        image("schrank")
        visit("Jacke")
        image("schrank-jacke")
        visit("Maske")
        image("schrank-leer")
        visit("Ringe")
        image("schrank-ringe")
        catalogue("schrank")
        editor:open({x = 0, z = 0, state = {look = code, duty = 2}}, true)
        image("dienst")
        editor:finish()
        editor.profile = nil
        editor:prepare(code)
        editor:select(5)
        image("neu-stil")
    end
    print("PASS wardrobe screens | shop, home and creation at five window sizes")
end
