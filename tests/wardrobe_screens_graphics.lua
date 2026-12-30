local Basics = require("games.linden.closet.basics")
local Catalog = require("games.linden.closet.catalog")
local Closet = require("games.linden.closet")
local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Slots = require("games.linden.editor.slots")

-- Render the real screens for closet, shop, till, tailor and creation at every supported window size.
local sizes = {{1640, 1050}, {1280, 720}, {960, 600}, {800, 500}, {560, 420}}
local shop, tailor, klint = {x = 330, z = 3454}, {x = -52.8, z = 38}, {x = -136, z = 11864}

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
    local closet = Closet.from(code)
    for _, id in ipairs({"seide", "airwear", "wind"}) do
        for _, article in ipairs(Catalog.shops[id]) do
            closet[#closet + 1] = {content = article.content, maker = article.maker, name = article.name}
        end
    end
    return closet
end

return function(renderer)
    local code = Look.encode(outfit())
    local profile = {name = "Mika Albers", age = 31, code = code}
    local editor, size
    local function image(name)
        editor:render(renderer, 0)
        assert(window.screenshot(("build/garderobe-%s-%d.png"):format(name, size)))
        window.finish()
    end
    local function open(at, sheet)
        editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
        editor.profile, editor.economy, editor.closet = profile, {}, collection(code)
        editor:open({x = at.x, z = at.z, state = {look = code}}, sheet)
    end
    local function visit(name)
        for _, slot in ipairs(Slots) do
            if slot.name == name then return editor:visit(slot) end
        end
        error(name)
    end
    local function checkout(name)
        editor:save()
        editor.form.account = {bank = 500000, cash = 50000, revision = 1}
        image(name)
        editor.form = nil
    end
    for _, bounds in ipairs(sizes) do
        size = bounds[1]
        resize(unpack(bounds))
        open(shop)
        assert(editor.mode == "shop" and editor.rack)
        image("laden")
        visit("Maske")
        image("laden-maske")
        visit("Jacke")
        editor:layout()
        editor.rack:toggle(editor.rack.items[2])
        visit("Schuhe")
        editor.rack:toggle(editor.rack.items[1])
        image("laden-neu")
        checkout("kasse")
        open(klint)
        editor.rack:browse()
        editor:layout()
        editor.rack:toggle(editor.rack.items[1])
        image("sets")
        checkout("sets-kasse")
        open(tailor)
        assert(editor.mode == "tailor" and not editor.rack)
        image("schneider")
        editor:set("top", 24)
        editor:set("topColor", 30)
        image("schneider-neu")
        editor:shift("trim")
        editor:set("top.trim.color", 9)
        editor:set("top.trim.cloth", 18)
        image("schneider-besatz")
        editor:browse(3)
        image("schneider-material")
        editor:cancel()
        visit("Jacke")
        editor:set("coat", 49)
        editor:shift("back")
        editor:set("coat.back.motif", 10)
        image("schneider-ruecken")
        editor:browse(2)
        image("schneider-motive")
        editor:cancel()
        editor:shift("chestL")
        editor:browse(2)
        image("schneider-brust")
        editor:cancel()
        visit("Oberteil")
        editor:shift("main")
        editor:browse(1)
        image("schneider-schnitte")
        editor:cancel()
        checkout("auftrag")
        open(shop, true)
        for _, name in ipairs({"Oberteil", "Jacke", "Ringe", "Hände"}) do
            visit(name)
            image("schrank-" .. name:lower():gsub("ä", "ae"))
        end
        visit("Gürtel & Harness")
        image("schrank-guertel")
        editor:open({x = 0, z = 0, state = {look = code, duty = 2}}, true)
        image("dienst")
        editor:finish()
        editor:beginCreation(false)
        editor.form, editor.registration = nil, {name = "Mika Albers", age = 31}
        editor:select(5)
        assert(Basics.closet(Look.encode(editor.draft)))
        image("neu-stil")
    end
    print("PASS wardrobe screens | shop, till, tailor, closet and creation at five window sizes")
end
