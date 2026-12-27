-- The network accepts this alphabet directly inside player state and action strings.
local alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local symbols = {index = {}}
for i = 1, #alphabet do
    symbols[i - 1] = alphabet:sub(i, i)
    symbols.index[alphabet:byte(i)] = i - 1
end
return symbols
