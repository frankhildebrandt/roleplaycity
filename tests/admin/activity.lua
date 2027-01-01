local Activity = require("games.linden.admin.activity")
local Tops = require("games.linden.character.tops")
local fixture = require("tests.admin.activity_scene")

local function read(activity, view, now)
    local rows, values = activity:rows(view, now), {}
    for _, row in ipairs(rows) do values[row[1]] = row[2] end
    return values, rows
end

return function(view)
    local saved = {Tops.sewing, Surface, outfitLodLoad}
    local activity, scene = Activity.new(), fixture()
    assert(#activity:rows(view, 1) == 0, "No rows without a scene")
    view = {inbox = {painter = {load = function() return 1, 4 end}}, scene = scene}
    local sewing, photos, outfits = {1, 2, 12, 3 * 1024 * 1024}, {2, 1}, {0, 5}
    Tops.sewing = function() return unpack(sewing) end
    Surface = {load = function() return unpack(photos) end}
    outfitLodLoad = function() return unpack(outfits) end

    local values, rows = read(activity, view, 1)
    assert(values.Hintergrund == "6 in Arbeit · 25 wartend", values.Hintergrund)
    assert(values.Aufbau == "Kacheln 2 · Landschaft 1 · Gras 1")
    assert(values.Laden == "Modelle 3 · Freigaben 1")
    assert(values.Figuren == "Nähen 3 · Hautfotos 3 · LOD 5 · Tattoos 5")
    assert(values.Licht == "Himmel 20 Schichten · Lampen 6")
    assert(values.Kacheln == "7 / 9 bereit · 1 offen · 1 gröber")
    assert(values.Landschaft == "3 / 4 bereit · 1 offen")
    assert(values.Objekte == "7 Gruppen · LOD 10 / 20 / 30 · 2 im Wechsel")
    assert(values.Cache == "Netze 2 · 2 / 8 MB" and values.Geladen:find("Modelle 5", 1, true))
    assert(values.Geladen:find("Schnitte 12 (3 MB)", 1, true))

    -- Four readings per second are enough. In between nothing is counted again.
    scene.uploaded = 2 * 1024 * 1024
    assert(activity:rows(view, 1.2) == rows)
    assert(read(activity, view, 1.5).Laden:find("Upload 4.0 MB/s", 1, true))

    -- Everything has arrived.
    local tiles = scene.tiles
    tiles.queue, scene.lawns.work = {}, nil
    tiles.loaded[1] = {detail = 0}
    scene.horizon.patches, scene.horizon.required, scene.horizon.queue = scene.horizon.required, nil, {}
    scene.objects.queue, scene.objects.retired = {}, {}
    scene.renderer.workload = function() return 0, 0, scene.uploaded end
    sewing, photos, outfits, view.inbox.painter = {0, 0, 12, 0}, {0, 0}, {0, 0}, nil
    values = read(activity, view, 2)
    for _, label in ipairs({"Hintergrund", "Aufbau", "Laden", "Figuren", "Licht"}) do
        assert(values[label] == "ruht", label .. " " .. values[label])
    end
    assert(values.Kacheln == "9 / 9 bereit" and values.Landschaft == "4 / 4 bereit")
    Tops.sewing, Surface, outfitLodLoad = unpack(saved, 1, 3)
end
