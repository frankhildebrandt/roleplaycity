local Photos = require("games.linden.character.skin_photos")
local Tops = require("games.linden.character.tops")
local Activity = {}
Activity.__index = Activity
local interval, megabyte = 0.25, 1024 * 1024

function Activity.new()
    return setmetatable({}, Activity)
end

local function count(entries)
    local n = 0
    for _ in pairs(entries) do n = n + 1 end
    return n
end

-- Name only what is left to do.
local function open(...)
    local parts = {}
    for _, part in ipairs({...}) do
        if part[2] > 0 then parts[#parts+1] = (part[3] or "%s %d"):format(part[1], part[2]) end
    end
    return #parts > 0 and table.concat(parts, " · ") or "ruht"
end

local function covered(needed, missing, coarse)
    local text = ("%d / %d bereit"):format(needed - missing - coarse, needed)
    if missing > 0 then text = text .. (" · %d offen"):format(missing) end
    if coarse > 0 then text = text .. (" · %d gröber"):format(coarse) end
    return text
end

-- Megabytes per second since the previous reading. A pause of the display starts over.
local function rate(self, bytes, now)
    local last = self.sample
    self.sample = {bytes = bytes, time = now}
    if not last or now <= last.time or now - last.time > 1 then return 0 end
    local speed = (bytes - last.bytes) / megabyte / (now - last.time)
    return speed >= 0.05 and speed or 0
end

-- Running and waiting work by its place. Work on the main thread waits for the next frame's time slice.
local function background(self, scene, painter, now)
    local tiles, objects, horizon = #scene.tiles.queue, scene.objects, scene.horizon
    local patches = horizon and select(2, horizon:progress()) or 0
    local grass = scene.lawns and scene.lawns.work and 1 or 0
    local models, retired = #objects.queue, #objects.retired
    local sky, lamps, bytes = scene.renderer:workload()
    local sewing, orders = Tops.sewing()
    local decoding, decoded = Surface.load()
    local simplifying, outfits = outfitLodLoad()
    local painting, pages = 0, 0
    if painter then painting, pages = painter:load() end
    local running = grass + math.min(sky, 1) + sewing + decoding + simplifying + painting
    local waiting = tiles + patches + models + retired + lamps + orders + decoded + outfits + pages
    return {
        {"Hintergrund", open({"", running, "%s%d in Arbeit"}, {"", waiting, "%s%d wartend"})},
        {"Aufbau", open({"Kacheln", tiles}, {"Landschaft", patches}, {"Gras", grass})},
        {"Laden", open({"Modelle", models}, {"Freigaben", retired},
            {"Upload", rate(self, bytes, now), "%s %.1f MB/s"})},
        {"Figuren", open({"Nähen", sewing + orders}, {"Hautfotos", decoding + decoded},
            {"LOD", simplifying + outfits}, {"Tattoos", painting + pages})},
        {"Licht", open({"Himmel", sky, "%s %d Schichten"}, {"Lampen", lamps})},
    }
end

-- What the surroundings of the camera need and what the caches hold for a return.
local function cached(scene)
    local groups = scene.objects.groups
    local cache = scene.tiles.cache
    local _, _, pieces, sewn = Tops.sewing()
    local rows = {{"Kacheln", covered(scene.tiles:progress())}}
    if scene.horizon then
        local needed, missing = scene.horizon:progress()
        rows[#rows+1] = {"Landschaft", covered(needed, missing, 0)}
    end
    if groups then
        local batches, near, middle, far, changing = groups.batches:tally()
        rows[#rows+1] = {"Objekte", ("%d Gruppen · LOD %d / %d / %d"):format(batches, near, middle, far)
            .. (changing > 0 and (" · %d im Wechsel"):format(changing) or "")}
    end
    if cache then
        rows[#rows+1] = {"Cache", ("Netze %d · %.0f / %.0f MB"):format(
            cache:count(), cache.bytes / megabyte, cache.limit / megabyte)}
    end
    rows[#rows+1] = {"Geladen", ("Modelle %d · Hautfotos %d · Schnitte %d (%.0f MB)"):format(
        count(scene.objects.cache), Photos.count(), pieces, sewn / megabyte)}
    return rows
end

-- Reuse the rows for a quarter of a second. A client from before these counters shows none of them.
function Activity:rows(view, now)
    local scene = view.scene
    if not scene or not scene.renderer.workload then return {} end
    if self.list and now >= self.time and now - self.time < interval then return self.list end
    self.list, self.time = background(self, scene, view.inbox.painter, now), now
    for _, row in ipairs(cached(scene)) do self.list[#self.list+1] = row end
    return self.list
end

return Activity
