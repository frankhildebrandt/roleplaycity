-- Drawn hair lies in numbered libraries, twenty meshes in each. The bake scripts count in the same way.
local size = 20

-- Each entry of a catalogue holds its name, length, style and mesh. Tell all drawn ones their library.
return function(catalogue)
    local drawn = 0
    catalogue.labels = {}
    for id, cut in ipairs(catalogue.cuts) do
        catalogue.labels[id] = cut[1]
        if cut[4] then
            cut.pack, drawn = 1 + math.floor(drawn / size), drawn + 1
        end
    end
    return catalogue
end
