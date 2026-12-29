local Fonts = {}

local function load(paths)
    for _, path in ipairs(paths) do
        if overlay.file(path) then return overlay.Font.new(path) end
    end
    return overlay.Font.new("")
end

function Fonts.new()
    return {
        sheets = {},
        body = load({
            "/System/Library/Fonts/Supplemental/Arial.ttf",
            "C:/Windows/Fonts/segoeui.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        }),
        bold = load({
            "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
            "C:/Windows/Fonts/segoeuib.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        }),
        serif = load({
            "/System/Library/Fonts/Supplemental/Georgia Bold.ttf",
            "C:/Windows/Fonts/georgiab.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",
        }),
    }
end

return Fonts
