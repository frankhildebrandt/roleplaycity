-- Every shop keeps one style. Its own label sells the occasions it is known for, lines adds collections of island
-- brands and brands adds guest labels with a price tier of their own. The level multiplies the everyday prices.
-- Append new shops, as the order numbers equal cuts.
return {
    {
        site = "fundstueck", maker = "fundstueck", level = 0.7, occasions = {"Verspielt"},
        lines = {"kaitakt", "kaikerbe", "kippbeton", "risslaut", "kantenlaerm", "saumlaeufer"},
        slogan = "Laut, leicht und unter Preis.",
    },
    {
        site = "wind", maker = "sturmspule", level = 1, occasions = {"Strand"},
        lines = {"sturmspule", "kaimasche", "tidenbruch", "kaimarsch", "gusskai", "flutwarte"},
        slogan = "Gegenwind steht dir.",
    },
    {
        site = "seide", maker = "paspel", level = 1.7, occasions = {"Schlicht"},
        lines = {"paspel", "sielmond", "samtbug"}, slogan = "Vom Anleger aufs Parkett.",
    },
    {
        site = "havn", maker = "havn", level = 2.7, occasions = {"Extravagant"}, lines = {"kimmnaht"},
        slogan = "Ein Stück. Eine Haltung.",
    },
    {
        site = "klintcutler", maker = "cutler", level = 1.6, occasions = {"Business"}, lines = {"kordt", "fleetleder"},
        slogan = "Sitzt, bevor du sitzt.",
    },
    {
        site = "airwear", maker = "mercer", level = 1.2, occasions = {"Sommer"}, lines = {"prielklee", "deichfalte"},
        brands = {{maker = "plainfare", level = 0.9, occasions = {"Alltag"}}}, slogan = "Passt in jede Ablage.",
    },
    {
        site = "zweitfaden", maker = "zweitfaden", level = 0.6, occasions = {"Pool"}, lines = {"faltensteg", "ulenruh"},
        slogan = "Schon einmal geliebt.",
    },
    {
        site = "klintstoop", maker = "stoopline", level = 0.8, occasions = {"Street"}, lines = {},
        brands = {
            {maker = "strobelle", level = 1.1, occasions = {"Club"}},
            {maker = "pennyloom", level = 0.8, occasions = {"Retro"}},
        },
        slogan = "Best seats on the block.",
    },
    {
        site = "klintoffgrain", maker = "offgrain", level = 2.5, occasions = {"Avantgarde"}, lines = {},
        brands = {
            {maker = "ironhook", level = 1, occasions = {"Sport"}},
            {maker = "kilnhand", level = 1, occasions = {"Arbeit"}},
        },
        slogan = "Cut against it.",
    },
    {site = "corvane", maker = "corvane", occasions = {}, lines = {}},
    {site = "thornbuckle", maker = "thornbuckle", occasions = {}, lines = {}},
    {
        site = "seradine", maker = "seradine", level = 1.7, occasions = {"Abend"}, lines = {"kreidehaus", "sielmond"},
        slogan = "Bis der Vorhang fällt.",
    },
    {
        site = "pechdraht", maker = "pechdraht", level = 1.4, occasions = {},
        lines = {"pechdraht", "kaikerbe", "spillholz", "rostbluete", "klinkertritt", "gusskai", "nachtniet"},
        slogan = "Durch die Nacht genietet.",
    },
    {
        site = "klangbeton", maker = "klangbeton", level = 1.1, occasions = {},
        lines = {"klangbeton", "steinkamm", "prielsprung", "sielkant", "rinnensteg", "saumlaeufer"},
        slogan = "Der Block hört mit.",
    },
}
