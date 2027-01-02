-- Where people sit on each model, in metres from its anchor. A yaw in degrees turns them away from its front.
local points = {
    autohaus_sessel = {{z = .0725}},
    bank = {{x = -.56, z = .0725}, {x = .56, z = .0725}},
    baudi_markt_stuhl = {{z = .0725}},
    bugholzstuhl = {{}},
    eigenheim_flechtstuhl = {{z = .046}},
    eigenheim_leinensofa = {{x = -.812, z = .097}, {z = .097}, {x = .812, z = .097}},
    eigenheim_samtsofa = {{x = -.425, z = .097}, {x = .425, z = .097}},
    eigenheim_terrassensessel = {{z = .076}},
    fanlounge_bierbank = {{x = -.72, z = 0}, {x = 0, z = 0}, {x = .72, z = 0}},
    fanlounge_gartensessel = {{z = 0}},
    fanlounge_klappsessel = {{z = .04}},
    fanlounge_polsterstuhl = {{z = .04}},
    fanlounge_rattansessel = {{z = .04}},
    fanlounge_rattansessel_braun = {{z = .04}},
    friseur_stuhl = {{z = .06}},
    friseur_wartebank = {{x = -.79, z = .064}, {z = .064}, {x = .79, z = .064}},
    friseur_waschplatz = {{z = .06}},
    klint_wohn_leinensofa = {{x = -.812, z = .097}, {z = .097}, {x = .812, z = .097}},
    klint_wohn_sessel = {{z = .045}},
    kneipe_barhocker = {{z = .052}},
    kneipe_polsterbank = {{x = -.47, z = .073}, {x = .47, z = .073}},
    krankenhaus_hocker = {{z = 0}},
    krankenhaus_wartestuhl = {{z = .043}},
    lichtflut_sofa = {{x = -.42, z = .097}, {x = .42, z = .097}},
    lotsen_deckstuhl = {{z = .043}},
    lotsen_dreier = {{x = -.81, z = .133}, {z = .133}, {x = .81, z = .133}},
    mode_haus_bank = {{z = .04}},
    moewenhof_sofa = {{x = -.427, z = .112}, {x = .427, z = .112}},
    motel_bank = {{x = -.44, z = .055}, {x = .44, z = .055}},
    motel_sessel = {{z = .045}},
    motel_wc = {{z = .11}},
    polizei_drehstuhl = {{z = .0725}},
    polizei_pritsche = {{z = .195}},
    polizei_stuhl = {{z = .0725}},
    polizei_umkleidebank = {{x = -.478, z = .08}, {x = .478, z = .08}},
    polizei_wartebank = {{x = -.466, z = .0725}, {x = .466, z = .0725}},
    polizei_wc = {{z = .116}},
    restaurant_bank = {{x = -.46, z = .0725}, {x = .46, z = .0725}},
    restaurant_stuhl = {{z = .035}},
    saltlight_barhocker = {{z = .052}},
    shop_hocker = {{z = 0}},
    -- Four people face each other in the water, three sit side by side in the sauna.
    suedkap_sauna = {{x = -.45, z = -.24}, {x = .12, z = -.24}, {x = .69, z = -.24}},
    suedkap_whirlpool = {{x = .5, z = .5, yaw = 45}, {x = -.5, z = .5, yaw = -45},
                         {x = .5, z = -.5, yaw = 135}, {x = -.5, z = -.5, yaw = -135}},
    tattoo_stuhl_mohn = {{z = .06}},
    tattoo_stuhl_stich = {{z = .06}},
}

-- Register the seats before the first chair of each kind is placed, also in a workshop library that knows the model.
return function(objects, ids)
    for _, id in ipairs(ids) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or assert(points[id], id)
    end
end
