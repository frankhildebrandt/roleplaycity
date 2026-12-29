-- The menu is for roleplay. No balance or inventory mutations.
return {
    id = "tiedje", version = 1, stateVersion = 1,
    requires = {"world", "menu", "app", "command", "interaction", "timer"},
    start = function(add)
        add("menu", "Tiedje am See", "07:30", "19:00")
        add("item", "Filterkaffee", "2,40")
        add("item", "Cappuccino", "3,20")
        add("item", "Franzbrötchen", "2,60")
        add("item", "Beerentarte", "4,20")
        add("app", "Tiedje")
        add("command", "kaffee")
        add("interaction", 2.3)
        add("special", 30)

        local top = 0.779
        add("object", "bistrotisch", 0, 0, 0, 0)
        for _, side in ipairs({-1, 1}) do
            add("object", "cappuccino", side * 0.31, 0.01, top, side * 90)
        end
        add("object", "pflanzkuebel", 0.82, -0.55, 0, 0)
        add("object", "zitrusbaum", 0.82, -0.55, 0.55, 38)
        add("object", "blumenvase", -0.05, -0.2, top, 0)
        add("object", "tulpen", -0.05, -0.2, top + 0.084, 0)
        add("object", "dessertteller", 0, 0.2, top, 0)
        add("object", "beerentarte", 0, 0.2, top + 0.012, -22)
    end,
    stop = function(add)
        add("notice", "Tiedje hat den Stand am See abgebaut.")
    end,
}
