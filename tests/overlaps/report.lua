-- A list to work through. The same two lines of code form one entry, however often the island repeats them.
local Judge = require("tests.overlaps.judge")
local Report = {}

local function group(entries)
    local groups, list = {}, {}
    for _, entry in ipairs(entries) do
        local key = entry.kind .. "\n" .. entry.one .. "\n" .. entry.other
        local g = groups[key]
        if not g then
            g = {kind = entry.kind, one = entry.one, other = entry.other, entries = {}, size = 0, depth = 0}
            groups[key], list[#list+1] = g, g
        end
        g.entries[#g.entries+1] = entry
        g.size, g.depth = g.size+entry.size, math.max(g.depth, entry.depth)
    end
    for _, g in ipairs(list) do
        table.sort(g.entries, function(a, b) return a.score > b.score or a.score == b.score and a.id < b.id end)
        g.best = g.entries[1]
    end
    table.sort(list, function(a, b)
        return a.best.score > b.best.score or a.best.score == b.best.score and a.best.id < b.best.id
    end)
    return list
end

local function measure(g)
    if g.kind == "flicker" or g.kind == "twin" then return ("%.0f cm²"):format(g.best.size*1e4) end
    return ("%.2f m lang, %.1f cm tief"):format(g.best.size, g.best.depth*100)
end

local function place(entry) return ("%.1f,%.1f"):format(entry.x, entry.z) end

local function csv(path, entries)
    local file = assert(io.open(path, "w"))
    file:write("art;rang;x;y;z;auge_x;auge_y;auge_z;groesse;tiefe;teil_a;teil_b\n")
    for _, e in ipairs(entries) do
        file:write(("%s;%.3f;%.3f;%.3f;%.3f;%.2f;%.2f;%.2f;%.5f;%.5f;%s;%s\n"):format(e.kind, e.score, e.x, e.y, e.z,
            e.eyeX, e.eyeY, e.eyeZ, e.size, e.depth, e.one, e.other))
    end
    file:close()
end

-- Neighbouring cells share their scenery, so take the pictures in the order of the map.
local function illustrate(groups, options, tour)
    local wanted, number = {}, {}
    for _, g in ipairs(groups) do
        number[g.kind] = (number[g.kind] or 0)+1
        if number[g.kind] <= options.bilder then
            g.picture = ("%s-%02d.png"):format(g.kind, number[g.kind])
            wanted[#wanted+1] = g
        end
    end
    table.sort(wanted, function(a, b)
        local p, q = a.best, b.best
        if p.i ~= q.i then return p.i < q.i end
        return p.j < q.j or p.j == q.j and p.id < q.id
    end)
    for _, g in ipairs(wanted) do
        assert(tour:picture(g.best, options.ordner .. "/" .. g.picture), "Kein Bild für " .. g.best.id)
    end
end

function Report.write(options, names, entries, totals, tour, begun)
    table.sort(entries, function(a, b) return a.score > b.score or a.score == b.score and a.id < b.id end)
    csv(options.ordner .. "/stellen.csv", entries)
    local groups = group(entries)
    illustrate(groups, options, tour)
    local file = assert(io.open(options.ordner .. "/bericht.md", "w"))
    local summary = ("%d Standpunkte, %d Zellen, %d Stellen in %d Gruppen"):format(totals.views, totals.cells, #entries, #groups)
    file:write("# Überlappungen: ", table.concat(names, ", "), "\n\n", summary,
        ".\nOrange und Blau markieren die beiden Teile, der Ring die Stelle. Glas und Laub fehlen auf den Bildern.\n")
    print(summary)
    for _, kind in ipairs(Judge.kinds) do
        local number = 0
        for _, g in ipairs(groups) do
            if g.kind == kind.id then
                number = number+1
                if number == 1 then
                    file:write("\n## ", kind.title, "\n\n", kind.note, "\n")
                    print("\n" .. kind.title)
                end
                local title = ("%d. %s, %d×, bei %s in %.1f m Höhe"):format(number, measure(g), #g.entries, place(g.best), g.best.y)
                file:write("\n### ", title, "\n\n- `", g.one, "`\n- `", g.other, "`\n")
                local more = {}
                for i = 2, math.min(#g.entries, 6) do more[#more+1] = place(g.entries[i]) end
                if #more > 0 then file:write("- auch bei ", table.concat(more, " · "), "\n") end
                if g.picture then
                    file:write("\n![", g.picture, "](", g.picture, ")\n")
                    print(("%s\n   %s\n   %s"):format(title, g.one, g.other))
                end
            end
        end
        if number > options.bilder then print(("… und %d weitere Gruppen im Bericht"):format(number-options.bilder)) end
    end
    file:close()
    print(("\nBericht: %s/bericht.md (%.0f s)"):format(options.ordner, clock.now()-begun))
end

return Report
