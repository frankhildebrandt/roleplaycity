-- A second menu takes the place of the first one. Without an article its caption is the heading. It closes by itself once
-- "valid" is given and answers no.
return function(ui, id, caption, choices, valid)
    ui.menu = {id = id, row = 1, x = ui.menuX, y = ui.menuY, choices = choices, caption = caption, valid = valid}
end
