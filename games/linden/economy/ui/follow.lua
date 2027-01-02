-- A second menu takes the place of the first one. Without an article its caption is the heading.
return function(ui, id, caption, choices)
    ui.menu = {id = id, row = 1, x = ui.menuX, y = ui.menuY, choices = choices, caption = caption}
end
