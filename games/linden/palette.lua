-- Paint and dye share saved IDs. The order within a family is only for display.
local Palette = {palette = {}, colors = {}, families = {}}

local function family(name, shades)
    local ids = {}
    for i, shade in ipairs(shades) do
        local id, label, rgb = unpack(shade)
        ids[i], Palette.colors[id], Palette.palette[id] = id, label, rgb
    end
    Palette.families[#Palette.families + 1] = {name = name, ids = ids}
end

family("Graustufen", {
    {17, "Reinweiß", 0xffffff}, {18, "Perlgrau", 0xdedad8},
    {19, "Silber", 0xb5b6be}, {20, "Zinn", 0x929498},
    {21, "Mausgrau", 0x706f72}, {22, "Graphit", 0x454448},
    {3, "Schwarz", 0x24232b}, {23, "Tiefschwarz", 0x0b0c0e},
})

family("Stahl", {
    {24, "Nebelgrau", 0xcff0f4}, {25, "Seegrau", 0x9fc4b7},
    {26, "Taubenblau", 0x819eb8}, {27, "Stahlblau", 0x557c95},
    {4, "Schiefer", 0x596573}, {28, "Basalt", 0x3c545e},
    {29, "Anthrazit", 0x2d393f}, {30, "Blauschwarz", 0x0d1d2e},
})

family("Sand", {
    {2, "Elfenbein", 0xefe9dc}, {31, "Vanille", 0xffe6ae},
    {32, "Leinen", 0xe3d3ad}, {33, "Hafer", 0xcebf9e},
    {5, "Sand", 0xc3ad87}, {34, "Kiesel", 0xb1a397},
    {35, "Taupe", 0x928171}, {36, "Torf", 0x605349},
})

family("Braun", {
    {37, "Mandel", 0xeeb687}, {38, "Karamell", 0xd99364},
    {39, "Cognac", 0xb4753a}, {40, "Haselnuss", 0x996749},
    {6, "Kastanie", 0x704332}, {41, "Kakao", 0x5f3838},
    {42, "Schokolade", 0x472a1f}, {43, "Espresso", 0x291913},
})

family("Rot", {
    {44, "Koralle", 0xff8177}, {45, "Zinnober", 0xff5135},
    {46, "Signalrot", 0xf21e2c}, {8, "Mohnrot", 0xc23c40},
    {47, "Kirschrot", 0xb40a32}, {48, "Karminrot", 0x941b25},
    {9, "Bordeaux", 0x762d47}, {49, "Ochsenblut", 0x530e1d},
})

family("Orange", {
    {50, "Pfirsich", 0xffc8a7}, {51, "Aprikose", 0xffa26d},
    {52, "Mango", 0xff9730}, {53, "Mandarine", 0xfc6b13},
    {54, "Feuerorange", 0xdf440e}, {55, "Kupfer", 0xb95624},
    {56, "Ziegelrot", 0xa53c2b}, {57, "Rostbraun", 0x812d16},
})

family("Gelb & Gold", {
    {58, "Buttergelb", 0xfff398}, {59, "Zitrone", 0xffed23},
    {60, "Sonnengelb", 0xffcd09}, {61, "Honig", 0xf3ab0d},
    {7, "Ocker", 0xd79c37}, {62, "Messing", 0xb18a20},
    {63, "Bronze", 0x9b6917}, {64, "Umbra", 0x694c11},
})

family("Oliv", {
    {65, "Pistazie", 0xdef1a5}, {66, "Limette", 0xc8f128},
    {67, "Apfelgrün", 0x98ce31}, {68, "Wiese", 0x7ead43},
    {69, "Moos", 0x77873d}, {70, "Oliv", 0x67672b},
    {71, "Feldgrau", 0x4f5c39}, {72, "Sumpfgrün", 0x323d1c},
})

family("Grün", {
    {73, "Minze", 0xb6f7c4}, {74, "Lindgrün", 0x8fe17b},
    {75, "Klee", 0x38bf62}, {15, "Salbei", 0x90aa8b},
    {76, "Smaragd", 0x00964e}, {77, "Waldgrün", 0x316c37},
    {16, "Tanne", 0x295344}, {78, "Fichte", 0x10361f},
})

family("Türkis", {
    {79, "Meerschaum", 0xa8f2ed}, {80, "Aquamarin", 0x61e5c4},
    {81, "Türkis", 0x12d0c8}, {82, "Lagune", 0x05a9b0},
    {83, "Jade", 0x20937c}, {84, "Pfauengrün", 0x027c59},
    {14, "Petrol", 0x146970}, {85, "Tiefsee", 0x06444f},
})

family("Ozean", {
    {86, "Gletscherblau", 0xafe7ff}, {87, "Cyan", 0x39e3fc},
    {13, "Eisblau", 0x9ec9da}, {88, "Himmelblau", 0x61b8f5},
    {89, "Azur", 0x0896ed}, {90, "Pazifikblau", 0x087fb6},
    {91, "Atlantikblau", 0x035a92}, {92, "Fjordblau", 0x004770},
})

family("Blau", {
    {93, "Puderblau", 0xb9cafa}, {94, "Jeansblau", 0x7c9bde},
    {95, "Leuchtblau", 0x427bff}, {12, "Kornblume", 0x416ab7},
    {96, "Königsblau", 0x2046dc}, {97, "Saphir", 0x273b94},
    {1, "Marine", 0x243958}, {98, "Mitternachtsblau", 0x16174c},
})

family("Violett", {
    {99, "Lavendel", 0xdac6ff}, {100, "Glyzinie", 0xb997ef},
    {101, "Veilchen", 0x9e68eb}, {102, "Ultraviolett", 0x8340ff},
    {103, "Amethyst", 0x7538b6}, {104, "Indigo", 0x4832a2},
    {105, "Traube", 0x4c1d73}, {106, "Aubergine", 0x2c173f},
})

family("Malve", {
    {107, "Fliederweiß", 0xf5d8fb}, {108, "Heide", 0xd7b5cf},
    {109, "Orchidee", 0xd088eb}, {110, "Mauve", 0xb280ac},
    {111, "Distel", 0x995d94}, {112, "Iris", 0x77597b},
    {11, "Pflaume", 0x60436f}, {113, "Holunder", 0x432d4b},
})

family("Pink", {
    {114, "Bonbonrosa", 0xffb0db}, {115, "Flamingo", 0xff7da7},
    {116, "Neonpink", 0xff38aa}, {117, "Fuchsia", 0xe51ed0},
    {118, "Himbeere", 0xd41363}, {119, "Magenta", 0xb01791},
    {120, "Brombeere", 0x8b0e65}, {121, "Cassis", 0x561343},
})

family("Rosé", {
    {122, "Puderrosa", 0xffd4d9}, {123, "Muschelrosa", 0xf2bcbb},
    {124, "Lachsrosa", 0xed9780}, {10, "Altrosa", 0xd18c9e},
    {125, "Wildrose", 0xcc657d}, {126, "Rosenholz", 0xa85d66},
    {127, "Hagebutte", 0x9b344f}, {128, "Weinrot", 0x5c2530},
})

return Palette
