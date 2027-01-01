-- Says whether a key goes down now or repeats while somebody holds it.
return function(code)
    return input.pressed(code) or input.repeated(code)
end
