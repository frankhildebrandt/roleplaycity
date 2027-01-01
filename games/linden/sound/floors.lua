-- What people walk on inside the placed buildings, read from the colours of their floors. Decks also lie in the open.
local kinds = {
    wood = [[
        autohaus_anbau baudi_haus_nebenraum cafe_linde eigenheim_deichhaus eigenheim_kuestenvilla ganghof_seilerei
        ganghof_wohnhaus kneipe_anbau kneipe_haus lichtflut_haus lotsen_brise lotsen_fjord lotsen_kutter lotsen_sund
        marsch_kelterei mode_haus_wind moewenhof_haus motel_halle motel_rezeption motel_zimmer motel_zimmermodul
        pizzeria_keller polizei_dienstetage polizei_landwache polizei_leitungsetage restaurant_haus seehaus
        speicher_haus tattoo_haus_stich wald_imkerei wald_kiosk wald_kurklinik wald_wintergarten zweitfaden_haus
    ]],
    tile = [[
        asphalt_remise asphalt_trafohaus autohaus_halle baudi_haus_halle baudi_haus_lager fishery_batterie fishery_halle
        fishery_wache friseur_haus ganghof_blechwerk krankenhaus_haus krankenhaus_ostfluegel marsch_glashaus
        lindwurm_haus marsch_pumpenhaus marsch_stall mode_haus_fundstueck mode_haus_havn mode_haus_seide pizzeria_ausbau
        polizei_miniposten polizei_stadtwache polizei_zellentrakt restaurant_seitenfluegel shop_anbau shop_laden
        speicher_ausbau story_annahme story_faerberei story_waage story_waschhaus tattoo_haus_mohn waescherei_ausbau
        wald_halle
    ]],
    deck = "lotsen_deck marsch_buehne marsch_steg marsch_tanzdiele motel_aussengang motel_laubengang motel_vorhalle wald_buehne",
}
local floors = {}
for kind, list in pairs(kinds) do
    for id in list:gmatch("%S+") do floors[id] = kind end
end

-- An annex or a cellar lies within the footprint of its house. The highest floor below the feet counts.
return function(objects, x, z, y)
    local list = objects and objects.footprints and objects.footprints:at(x, z)
    local kind, top
    for _, bounds in ipairs(list or {}) do
        local item = bounds.object
        local floor = item and floors[item.shape.id]
        if floor and item.y < y + 0.5 and (not top or item.y >= top) then
            local dx, dz = x - bounds.x, z - bounds.z
            local u, v = dx * bounds.cos - dz * bounds.sin, dx * bounds.sin + dz * bounds.cos
            if math.abs(u) < bounds.w / 2 and math.abs(v) < bounds.d / 2 then kind, top = floor, item.y end
        end
    end
    return kind
end
