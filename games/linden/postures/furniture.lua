-- What a seat offers, measured at its model in metres from the point a person sits on.
--   front, back   way to the front edge and to the backrest
--   top           height of the backrest above the floor
--   arm, side     height of the armrests and half the room between them
--   half          half the width of a seat that has no model of its own
local function plain(front, back)
    return {front = front, back = back or front}
end

local function chair(front, back, top)
    return {front = front, back = back, top = top}
end

local function armchair(front, back, top, arm, side)
    return {front = front, back = back, top = top, arm = arm, side = side}
end

local sofa = chair(0.39, 0.29, 0.92)
local lounge = armchair(0.28, 0.24, 0.96, 0.65, 0.27)
local recliner = armchair(0.27, 0.24, 1.40, 0.79, 0.27)
local rattan = armchair(0.44, 0.20, 1.23, 0.62, 0.22)
local ironhook = armchair(0.38, 0.18, 1.04, 0.71, 0.23)
local dresser = armchair(0.26, 0.20, 1.18, 0.74, 0.27)

return {
    bench = {front = 0.27, back = 0.22, top = 0.93, half = 0.69},
    quay = {front = 0.22, back = 0.27, top = 0.93, half = 0.69},
    folding = {front = 0.22, back = 0.21, top = 0.85, half = 0.24},
    asphalt_reifensitz = plain(0.33),
    asphalt_sitzreihe = chair(0.24, 0.24, 0.77),
    autohaus_sessel = armchair(0.28, 0.25, 0.91, 0.66, 0.27),
    bank = chair(0.29, 0.26, 0.94),
    baudi_markt_stuhl = chair(0.24, 0.26, 0.88),
    bugholzstuhl = chair(0.24, 0.17, 1.02),
    eigenheim_flechtstuhl = chair(0.24, 0.24, 0.94),
    eigenheim_leinensofa = sofa,
    eigenheim_samtsofa = sofa,
    eigenheim_terrassensessel = armchair(0.29, 0.22, 1.04, 0.65, 0.30),
    fanlounge_bierbank = plain(0.14),
    fanlounge_gartensessel = armchair(0.38, 0.26, 1.11, 0.62, 0.25),
    fanlounge_klappsessel = armchair(0.27, 0.20, 1.12, 0.64, 0.20),
    fanlounge_polsterstuhl = armchair(0.27, 0.20, 1.03, 0.65, 0.20),
    fanlounge_rattansessel = rattan,
    fanlounge_rattansessel_braun = rattan,
    fishery_rang = chair(0.24, 0.18, 0.87),
    friseur_stuhl = dresser,
    friseur_waschplatz = armchair(0.24, 0.18, 0.90, 0.74, 0.27),
    friseur_wartebank = chair(0.29, 0.16, 1.08),
    gezeiten_stuhl = chair(0.20, 0.21, 1.00),
    gezeiten_stuhl_strauss = chair(0.20, 0.21, 1.00),
    inselgut_bank = chair(0.24, 0.26, 0.92),
    inselgut_bank_weiss = chair(0.24, 0.26, 0.94),
    ironhook_armchair_blue = ironhook,
    ironhook_armchair_chestnut = ironhook,
    klint_wohn_leinensofa = sofa,
    klint_wohn_sessel = lounge,
    kneipe_barhocker = plain(0.21),
    kneipe_polsterbank = chair(0.27, 0.16, 1.13),
    krankenhaus_hocker = plain(0.21),
    krankenhaus_wartestuhl = armchair(0.24, 0.20, 0.96, 0.68, 0.24),
    lichtflut_sofa = chair(0.36, 0.25, 0.92),
    lotsen_deckstuhl = armchair(0.24, 0.20, 1.10, 0.67, 0.21),
    lotsen_dreier = chair(0.39, 0.25, 0.94),
    mode_haus_bank = plain(0.24),
    moewenhof_sofa = chair(0.36, 0.24, 0.96),
    motel_bank = chair(0.27, 0.24, 0.93),
    motel_sessel = lounge,
    motel_wc = chair(0.27, 0.20, 0.85),
    polizei_drehstuhl = armchair(0.24, 0.22, 1.08, 0.66, 0.24),
    polizei_pritsche = plain(0.24, 0.55),
    polizei_stuhl = chair(0.24, 0.27, 0.90),
    polizei_umkleidebank = plain(0.24),
    polizei_wartebank = chair(0.24, 0.22, 0.95),
    polizei_wc = chair(0.27, 0.20, 0.91),
    restaurant_bank = chair(0.27, 0.16, 1.21),
    restaurant_stuhl = chair(0.24, 0.21, 0.96),
    saltlight_barhocker = plain(0.21),
    shop_hocker = chair(0.27, 0.18, 0.80),
    story_bogenbank = chair(0.27, 0.23, 0.99),
    story_stamm = plain(0.22),
    stuhl = chair(0.24, 0.23, 0.94),
    suedkap_sauna = chair(0.27, 0.30, 0.95),
    suedkap_whirlpool = plain(0.21),
    tattoo_stuhl_mohn = recliner,
    tattoo_stuhl_stich = recliner,
    wald_rangbank = chair(0.27, 0.20, 0.93),
}
