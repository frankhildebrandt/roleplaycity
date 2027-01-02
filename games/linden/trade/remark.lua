-- A short line about what just happened between two people. It shares its place with the remarks of first aid.
return function(inbox, text, seconds)
    if text then inbox.aidNote = {text = text, untilTime = clock.now() + (seconds or 4)} end
end
