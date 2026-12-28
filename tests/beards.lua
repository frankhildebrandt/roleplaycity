local Beards = require("games.linden.character.beard_catalog")
local Dressing = require("games.linden.editor.dressing")
local Game = require("games.linden")
local Hair = require("games.linden.character.hair_catalog")
local Identity = require("games.linden.character.identity")
local Look = require("games.linden.character.look")

-- Read the mesh names from the scene description of a library and leave its geometry on disk.
local function meshes(path)
    local file = assert(io.open(path, "rb"))
    local a, b, c, d = file:read(20):byte(13, 16)
    local scene = file:read(a + 256 * (b + 256 * (c + 256 * d)))
    file:close()
    local names = {}
    for name in scene:match('"meshes":(%b[])'):gmatch('{"name":"([^"]+)"') do names[name] = true end
    return names
end

-- Every body brings all drawn cuts. Both catalogues share one mesh cache, so no name may appear twice.
local owner = {}
local function libraries(prefix, catalogue)
    for _, body in ipairs({"male", "female"}) do
        local drawn = {}
        for _, cut in ipairs(catalogue.cuts) do
            local name, pack = cut[4], cut.pack
            if pack then
                drawn[pack] = drawn[pack] or meshes(("assets/characters/%s-%s-%d.glb"):format(prefix, body, pack))
                assert(drawn[pack][name] and (owner[name] or cut) == cut, name)
                owner[name] = cut
            end
        end
    end
end
libraries("styles", Hair)
libraries("beards", Beards)

-- The skin shader draws two densities of stubble. Characters from before the later forms keep their beard.
local labels, me = {}, Game.spawn(1, "Jan")
assert(#Beards.cuts == 32 and #Beards.cuts == Look.limits.beard + Look.limits.beardCut - 1)
for id, cut in ipairs(Beards.cuts) do
    local name, length, style, _, stubble = unpack(cut, 1, 5)
    assert(not labels[name] and Beards.lengths[length] and Beards.styles[style])
    assert(not stubble or stubble == 1 or stubble == 2)
    labels[name] = true
    local look = Look.neutral()
    Dressing.set(look, "beardStyle", id)
    assert(look[id <= 7 and "beardCut" or "beard"] == 1 and Dressing.value(look, "beardStyle") == id)
    local code = Look.encode(look)
    assert(#code == (id <= 7 and 29 or 70) and Beards.chosen(Look.decode(code)) == id)
    assert(Game.action(nil, me, nil, "ch:" .. code) and me.state.look == code)
    Dressing.set(look, "beardStyle", 3)
    assert(look.beard == 3 and look.beardCut == 1)
    Dressing.set(look, "beardStyle", 1)
    assert(Look.encode(look) == Look.encode(Look.neutral()))
end

-- First visits meet every form, and only on the body that grows a beard by default.
local grown, forms = {}, 0
for i = 1, 2000 do
    local look = Look.decode(Identity.initial("Gast" .. i))
    local id = Beards.chosen(look)
    assert(look.beard == 1 or look.beardCut == 1)
    assert(id == 1 or look.body == 1)
    if not grown[id] then grown[id], forms = true, forms + 1 end
end
assert(forms == #Beards.cuts)
