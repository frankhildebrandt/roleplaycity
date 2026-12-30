if arg and arg[3] == "poses" then return require("tests.herrenkontor_poses") end

local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")
local length = require("games.linden.character.armwear.length")
local Tailoring = require("tests.tailoring_fixture")("tailoring", function(path) return path end)

local labels = {
    {"top", "Schottmaß", 68, 79}, {"top", "Federkai", 80, 87},
    {"top", "Bruchlicht", 88, 97}, {"vest", "Kielripp", 13, 18},
}

local function department(look, slot, brand)
    for _, section in ipairs(Style) do
        if section[1][1] == slot then
            local picker = Picker.new(look, section[1], section.view)
            picker:arrange("brands")
            for i, group in ipairs(picker.groups) do
                if group.brand == brand then
                    picker:filter(i)
                    return picker
                end
            end
        end
    end
end

-- Check the actual editorial groups, ownership bits and full dye range for every new entry.
local function catalogue(body)
    local look = Look.neutral()
    look.body = body
    local owned = Ownership.initial(Look.encode(look))
    for _, row in ipairs(labels) do
        local slot, brand, first, last = unpack(row)
        local picker = assert(department(look, slot, brand), brand)
        assert(#picker.ids == last - first + 1)
        for id = first, last do
            picker:choose(id - first + 1)
            local draft = picker.draft
            Dressing.set(draft, slot .. "Color", 128)
            Dressing.set(draft, slot .. "Print", 128)
            local saved = Look.decode(Look.encode(draft))
            assert(saved[slot] == id and saved[slot .. "Color"] == 128 and saved[slot .. "Print"] == 128)
            assert(not Ownership.has(owned, slot, id))
            owned = Ownership.add(owned, saved)
            assert(Ownership.valid(owned) and Ownership.has(owned, slot, id))
        end
    end
end

-- Only a bare undershirt supplies skin. Its fit must not leak into trousers or a later shirt.
local function layers(look, path)
    local targets, parts = {underShirt = 0.25, backEase = 1, underPoint = 0}, {}
    local function add(name, file, kind, color, shape, rig)
        assert(rig == path and not parts[name])
        local part = {kind = kind, shape = shape, tuck = targets.underShirt,
                      coat = targets.underPoint, ease = targets.backEase}
        if kind == 15 then assert(file == Fabrics.texture and color == Fabrics.palette[look.vestColor]) end
        parts[name] = part
        return part
    end
    local bare = look.top == 1
    Tailoring.vest(look, add, {worn = {}}, targets, bare and "skin", 0xabcdef)
    local cloth, trim = parts["vest" .. look.vest], parts["vestTrim" .. look.vest]
    assert(cloth.kind == 15 and cloth.variant == look.vestPrint and cloth.tuck == (bare and 0 or 1))
    assert(cloth.ease == (look.top == 8 and 1 or 0))
    local fold = not bare and look.coat == 117 and look.vest >= 16 and length({top = look.top}, 1) > 0
    assert(cloth.coat == (fold and 1 or 0))
    assert(bare == (trim ~= nil) and (not trim or trim.kind == 1 and trim.shape == cloth.shape))
    assert(targets.underShirt == 0.25 and targets.backEase == 1 and targets.underPoint == 0)
end

for body, rig in ipairs({"male", "female"}) do
    catalogue(body)
    local look = Look.neutral()
    look.body, look.outfit, look.vestPrint, look.vestColor = body, 8, 128, 128
    local path = "assets/characters/tops-hansekontor-" .. rig .. ".glb"
    for vest = 13, 18 do
        look.vest, look.top, look.coat = vest, 1, 1
        layers(look, path)
        local inner = length(look, 1)
        look.top = 8
        layers(look, path)
        for top = 68, 97 do
            look.top, look.vest = top, 1
            local expected = math.max(inner, length(look, 1))
            look.vest = vest
            for _, coat in ipairs({1, 117}) do
                look.coat = coat
                local saved = Look.decode(Look.encode(look))
                assert(saved.vest == vest and saved.top == top and saved.coat == coat)
                assert(length(saved, -1) == expected and length(saved, 1) == expected)
                layers(saved, path)
            end
        end
    end
end
print("PASS Hansekontor | 36 cuts on both rigs, shop, ownership, sleeves and independent fits")
