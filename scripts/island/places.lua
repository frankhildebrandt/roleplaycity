local terrain = require("games.linden.island.terrain")
local biomes = {
    grass = "Weideland", forest = "Wald", town = "Siedlung", field = "Ackerland",
    rock = "Fels", sand = "Strand", sea = "Wasser",
}

-- Offsets in screen pixels keep the close pairs at the market and harbours legible.
local labels = {
    kap = {11, -1}, pass = {12, -3}, gipfel = {-11, 0}, forst = {12, -3},
    see = {11, -12}, bad = {-11, 3}, muehle = {12, 4}, west = {12, -15},
    markt = {-13, -12}, kai = {14, -8}, marsch = {12, 0}, sued = {-13, 3},
    B01 = {-26, 0}, B02 = {0, 20}, B03 = {-22, -20}, B04 = {26, 18},
    B05 = {-22, 16}, B06 = {24, 15}, B07 = {-25, 0}, B08 = {27, -7},
}

local function marker(p, name, habitat, altitude, description, dimensions, escape)
    local offset = labels[p.id] or (p.w and {24, 0} or {11, 0})
    local x, y = offset[1], offset[2]
    local anchor = p.w and "middle" or (x < 0 and "end" or "start")
    local caption = p.w and p.id .. " · " .. name .. " · " .. dimensions or name
    local badge = p.w and '<rect x="-16" y="-9" width="32" height="18" rx="4"/>' or ""
    local dot = p.w and '<rect x="-3" y="-3" width="6" height="6"/>' or '<circle r="4.3"/>'
    return ([[
<g class="marker %s" role="button" tabindex="0" aria-label="%s" aria-pressed="false"
   data-key="%s" data-x="%d" data-z="%d" data-name="%s" data-terrain="%s" data-height="%s"
   data-desc="%s" data-size="%s" transform="translate(%d %d) scale(17)">
 <title>%s · %s · %s</title>
 <path class="leader" d="M0 0L%d %d"/>
 <circle class="touch" r="10"/><circle class="halo" r="8"/><g class="dot">%s</g>
 <g class="caption" transform="translate(%d %d)">%s<text text-anchor="%s" y="4">%s</text></g>
</g>]]):format(p.w and "lot" or "place", caption, escape(p.id), p.x, p.z, name, habitat, altitude,
        description, dimensions, p.x, p.z, caption, description, altitude, x, y, dot, x, y, badge, anchor,
        p.w and escape(p.id) or name)
end

return function(items, escape)
    local markers, rows, options, plots = {}, {}, {}, {}
    for i, p in ipairs(items) do
        local id, name, description = escape(p.id), escape(p.name), escape(p.description)
        local y, ground = terrain.sample(p.x, p.z)
        local altitude = ("%.0f m"):format(y - terrain.sea)
        local size = p.w and ("%d × %d m"):format(p.w, p.d) or ""
        local label = p.w and id .. " · " .. name .. " · " .. size or name .. " · " .. altitude
        if p.w then
            plots[i] = ('<rect x="%g" y="%g" width="%d" height="%d" data-lot="%s"/>')
                :format(p.x - p.w / 2, p.z - p.d / 2, p.w, p.d, id)
        end
        markers[i] = marker(p, name, biomes[ground], altitude, description, size, escape)
        rows[i] = ('<button data-target="%s" aria-pressed="false">%s<span>%s</span><small>%s</small>%s</button>')
            :format(id, p.w and "<b>" .. id .. "</b>" or "", name, p.w and size or altitude,
                p.w and "<em>" .. description .. "</em>" or "")
        options[i] = ('<option value="%s">%s</option>'):format(id, label)
    end
    return table.concat(markers), table.concat(rows), table.concat(options), table.concat(plots)
end
