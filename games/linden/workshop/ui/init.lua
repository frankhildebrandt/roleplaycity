local Layout = require("games.linden.workshop.ui.layout")
local stage = require("games.linden.workshop.ui.stage")
local panel = require("games.linden.workshop.ui.panel")
local UI = {}
UI.__index = UI

function UI.new(fonts)
    return setmetatable({fonts = fonts}, UI)
end

function UI:capacity()
    return Layout.metrics().capacity
end

function UI:stageWidth()
    return Layout.metrics().stage
end

function UI:hit(view, x, y)
    return Layout.new(view):hit(x, y)
end

function UI:draw(view)
    local layout = Layout.new(view)
    local hover = layout:hit(input.position())
    stage(self.fonts, layout, view, hover)
    panel(self.fonts, layout, view, hover)
end

return UI
