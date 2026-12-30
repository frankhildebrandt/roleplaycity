-- Millimetres from the shoulder. Sleeve length runs from shoulder (0) via elbow (1) to wrist (2).
-- Style, drop, front, back, neck width, shoulder width, sleeve, ease, binding, hem, cuff, gathering.
local version = 2
local patterns = {
    [270] = {"crew", 288, 26, 4, 88, 0, 1.86, 6, 11, 16, 18, 0},
    [271] = {"raglan", 278, 22, 4, 88, 0, 0.98, 8, 15, 11, 15, 0},
    [272] = {"tee", 296, 34, 8, 88, 0, 0.47, 9, 12, 10, 10, 0},
    [273] = {"gothic", 318, 27, -8, 78, 0, 1.84, 6, 6, 11, 42, 9},
    [274] = {"bandeau_shirt", 297, 96, -12, 80, 0, 1.84, 6, 0, 12, 42, 9},
    [275] = {"torn", 322, 78, 66, 0, 0, 0.52, 10, 5, 5, 8, 0},
    [276] = {"crochet", 290, 74, 60, 100, 140, 0, 6, 10, 9, 9, 0},
    [277] = {"ladder", 446, 56, 40, 92, 136, 0, 5, 10, 12, 10, 0},
    [278] = {"halter_v", 336, 88, 118, 60, 90, 0, 5, 9, 14, 7, 0},
    [279] = {"halter_high", 292, -46, 112, 57, 86, 0, 5, 26, 14, 7, 0},
}

for id, pattern in pairs(patterns) do
    pattern.version, pattern.id = version, id
    pattern.key = table.concat(pattern, ",") .. ":" .. version
end

return patterns
