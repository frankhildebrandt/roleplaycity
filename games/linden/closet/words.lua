-- Words a player may not print on a label. Stems match inside a word, whole words only on their own.
-- Everything is lower case and without umlauts. See name.lua for the folding of digits and doubled letters.
return {
    stems = {
        "arschloch", "blowjob", "faschist", "ficken", "fickt", "fotze", "fuck", "hakenkreuz", "hitler",
        "hurensohn", "judensau", "kanake", "kinderschander", "missgeburt", "mutterficker", "nazi", "neger",
        "nigga", "nigger", "nutte", "padophil", "porno", "schlampe", "schwuchtel", "siegheil", "tranny",
        "vergewalt", "whore", "wichser", "zigeuner",
    },
    whole = {
        "arsch", "bastard", "bitch", "cunt", "fag", "fagot", "fick", "fut", "gestapo", "heil", "hure", "huren",
        "jude", "juden", "kkk", "kz", "mongo", "mose", "muschi", "niga", "nute", "pedo", "penis", "pimel", "pusy",
        "rape", "schwanz", "spast", "spasti", "sperma", "ss", "titen", "vagina", "wichse",
    },
}
