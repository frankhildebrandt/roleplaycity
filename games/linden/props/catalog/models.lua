-- Mass in kg at the authored scale. Only loose, single-place furniture is eligible.
return {
    stuhl = {mass = 6, seat = true},
    bugholzstuhl = {mass = 4, seat = true},
    restaurant_stuhl = {mass = 6, seat = true},
    baudi_markt_stuhl = {mass = 5, seat = true},
    polizei_stuhl = {mass = 7, seat = true},
    polizei_drehstuhl = {mass = 13, seat = true},
    krankenhaus_wartestuhl = {mass = 9, seat = true},
    krankenhaus_hocker = {mass = 5, seat = true},
    kneipe_barhocker = {mass = 4, seat = true},
    shop_hocker = {mass = 6, seat = true},
    autohaus_sessel = {mass = 14, seat = true},
    motel_sessel = {mass = 18, seat = true},
    mode_haus_bank = {mass = 12, seat = true},

    -- Attachment heights are local Y offsets from the unscaled root origin.
    pflanzkuebel = {mass = 28, parts = {zitrusbaum = 0.55}},
    kneipe_pflanzfass = {mass = 24, parts = {kneipe_strandhafer = 0.51}},
    autohaus_kuebel = {mass = 30, parts = {autohaus_strandhafer = 0.7065}},
    motel_kuebel = {mass = 19, parts = {motel_strandrose = 0.455}},
    polizei_topf = {mass = 22, parts = {polizei_hortensie = 0.532, polizei_gruenlilie = 0.532}},
    -- The tapered foot clears the office chair beside it in the clinic's east wing.
    krankenhaus_gruenpflanze = {mass = 17, diameter = 0.46},

    aufsteller = {mass = 7},
    shop_aufsteller = {mass = 7},
    restaurant_tafel = {mass = 9},
    autohaus_preisaufsteller = {mass = 8},
    autohaus_treteimer = {mass = 2},
    shop_abfalleimer = {mass = 2},
    baudi_markt_baguettekorb = {mass = 8},
    friseur_rollwagen = {mass = 9, parts = {friseur_tuecher = 0.212, friseur_farbschale = 0.868}},
    waescherei_wagen = {mass = 14, parts = {waescherei_ladung = 0.239}},
    krankenhaus_rollwagen = {mass = 16, parts = {krankenhaus_monitor = 0.9415, krankenhaus_schale = 0.9415}},
}
