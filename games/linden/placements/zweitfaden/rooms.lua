local function changing(place)
    place("mode_haus_matte", -3.1, -14.27)
    place("mode_haus_spiegel", -3.1, -16.365, 0, .108)
    place("mode_haus_bank", -4.785, -14.974, 90)
    place("zweitfaden_stoffbilder", -5.144, -14.84, 90, 1.34, .82)
    place("mode_haus_haken", -1.06, -13.49, -90, 1.486)
    place("krankenhaus_gruenpflanze", -1.69, -15.85, 0, 0, .83)
end

local function washroom(place)
    place("polizei_wc", -8.105, -15.925)
    place("polizei_papierhalter", -8.892, -15.509, 90, .668)
    place("polizei_waschbecken", -5.737, -13.12, -90)
    place("polizei_spiegel", -5.462, -13.12, -90, 1.18)
    place("krankenhaus_spender", -5.46, -13.72, -90, 1.362)
    place("motel_handtuchhalter", -5.46, -12.222, -90, 1.42)
    place("autohaus_treteimer", -5.755, -14.06, -90)
end

local function stock(place)
    place("zweitfaden_sortierregal", 4.8, -11.674, -90)
    place("zweitfaden_jeans", -.315, -12.98, 90)
    place("zweitfaden_tisch", 1.24, -15.634)
    place("zweitfaden_naehmaschine", 1.18, -15.583, 0, .84)
    place("zweitfaden_stapel", .494, -15.609, 12, .84)
    place("polizei_schreibtischlampe", 2.06, -15.89, -43, .84)
    place("polizei_drehstuhl", 1.285, -14.432, 180)
    place("zweitfaden_spenden", 3.311, -15.822)
    place("mode_haus_muster", 1.24, -16.395, 0, 1.47)
    place("polizei_wanduhr", 3.31, -16.395, 0, 1.96, .72)
end

local function collection(place)
    place("zweitfaden_kleider", 7.135, -15.833)
    place("zweitfaden_sortierregal", 7.195, -11.094, 180)
    place("zweitfaden_truhe", 8.469, -13.44, -90)
    place("motel_koffer", 8.444, -13.438, -86, .51)
    place("bild_lindenkai", 8.858, -13.44, -90, 1.196, .91)
end

return function(place)
    changing(place)
    washroom(place)
    stock(place)
    collection(place)
end
