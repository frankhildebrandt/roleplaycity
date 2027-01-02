-- The log of the created articles: who created, changed, retired or issued what. It keeps every entry.
return require("games.linden.records.chronicle").extend({
    table = "created_goods_log", columns = {"good", "deed", "amount", "detail", "author", "account"},
    numbers = {good = true, amount = true}, most = math.huge, size = 20,
    deeds = {created = "Angelegt", changed = "Geändert", issued = "Ausgegeben", retired = "Zurückgezogen",
             restored = "Wieder freigegeben"},
})
