-- Decide which findings are worth a look and name the code that has drawn them.
local Judge = {}
Judge.kinds = {
    {id = "flicker", title = "Flimmernde Flächen",
     note = "Zwei verschieden gefärbte Flächen liegen in derselben Ebene. Welche gewinnt, wechselt mit der Kamera."},
    {id = "model", title = "Modelle, die in etwas stecken",
     note = "Ein platziertes Modell ragt in ein anderes oder in die Kulisse. Schilder und Anbauten tun das oft mit Absicht."},
    {id = "graze", title = "Schleifende Schnitte",
     note = "Zwei fast parallele Flächen schneiden sich. Der Übergang wird zur langen, ausgefransten Linie."},
    {id = "pierce", title = "Ineinanderragende Kulissen",
     note = "Zwei Skripte haben unabhängig voneinander Teile gebaut, die ineinanderstecken."},
    {id = "twin", title = "Doppelte Flächen",
     note = "Gleiche Farbe, gleiche Ebene. Das sieht niemand, kostet aber Dreiecke und verrät oft ein doppeltes Teil."},
}

-- These only turn the numbers of their caller into faces.
local helpers = {kit = true, frame = true, paint = true, wall = true}
local function file(frame) return frame and frame:match("^(.-):%d+$") or frame end
local function helper(frame) return helpers[frame:match("([%w_]+)%.lua:%d+$")] end

-- The line that has chosen the place, and who has called it.
function Judge.label(stack)
    local last = #stack
    while last > 1 and helper(stack[last]) do last = last-1 end
    if last < 1 then return "unbekannt" end
    local caller = stack[last-1]
    return stack[last]:gsub("^games/linden/", "") .. (caller and " ← " .. caller:gsub("^games/linden/", "") or "")
end

-- One author has fitted the parts of a house or a bench together. Two calls that lead into different files from one
-- place know nothing about each other.
function Judge.apart(a, b)
    local k = 1
    while a[k] and a[k] == b[k] do k = k+1 end
    local one, other = a[k], b[k]
    if one and file(one) == file(other) then one, other = a[k+1], b[k+1] end
    return one ~= nil and other ~= nil and not helper(one) and not helper(other) and file(one) ~= file(other)
end

-- Whatever stands on the ground reaches into it a little. A model sinks visibly from ten centimetres on.
function Judge.wanted(finding, one, other, all)
    if not finding.seen then return false end
    if finding.kind == "twin" then return finding.size >= 0.01 end
    if finding.kind == "flicker" then return finding.size >= 0.0004 end
    if finding.kind == "graze" then return finding.size >= 0.05 end
    if all then return true end
    local model = one.id or other.id
    if finding.standing and not (model and finding.depth >= 0.1) then return false end
    return finding.depth >= 0.02 and (model ~= nil or Judge.apart(one.stack, other.stack))
end

-- Somebody has placed a model by hand or by rule, so a wrong place is the first suspicion.
function Judge.kind(finding, one, other)
    return finding.kind == "pierce" and (one.id or other.id) and "model" or finding.kind
end

-- Large and close counts most. Similar colours hide a flicker, and the eye forgives a clean edge between two things.
function Judge.score(finding)
    if finding.kind == "flicker" then return finding.share * math.min(1, 0.1 + 2*finding.contrast) end
    return finding.share
end

return Judge
