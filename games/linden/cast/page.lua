-- The tab with all figures of the own account: the first row starts a new one, the others change to what they name.
return function(menu)
    local rows = {{title = "Neue Figur", detail = "Eigener Name, eigenes Leben, ohne Startgeld"}}
    for i, figure in ipairs(menu.view.inbox.cast.figures) do
        rows[i + 1] = {id = figure.number, title = figure.name, detail = figure.main and "Hauptcharakter" or "Nebenrolle",
                       value = figure.here and "Du" or nil, figure = figure}
    end
    local function ask(command)
        return function() menu:ask(command, nil, "cast") end
    end
    local row = rows[menu.at] or rows[1]
    local figure, page = row.figure, {rows = rows, pinned = 1, empty = "Noch keine andere Figur."}
    if not figure then
        page.main, page.hint = {label = "Anlegen", act = ask("new")}, "Deine jetzige Figur meldet sich dabei ab."
        return page
    end
    page.main = {label = "Wechseln", why = figure.here and "Diese Figur spielst du gerade." or nil,
                 act = not figure.here and ask("play " .. figure.number) or nil}
    if figure.main then
        page.hint = "Mit dem Hauptcharakter meldest du dich an."
    else
        page.extra = {label = "Als Hauptcharakter", act = ask("main " .. figure.number)}
    end
    return page
end
