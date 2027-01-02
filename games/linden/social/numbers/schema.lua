-- Numbers that nobody gets again, because others may still have them in a contact book, a conversation or a file. Nothing
-- here tells whose number it was. The trigger also covers deletions by hand and by the previous server. That server does not
-- know the table, so after a rollback it may still give such a number away.
return [[
CREATE TABLE retired_numbers (number integer PRIMARY KEY);
CREATE FUNCTION retire_number() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO retired_numbers VALUES (OLD.number) ON CONFLICT DO NOTHING;
    RETURN OLD;
END $$;
CREATE TRIGGER phones_retire AFTER DELETE ON phones FOR EACH ROW EXECUTE FUNCTION retire_number();
INSERT INTO retired_numbers SELECT number FROM (
    SELECT number FROM contacts UNION SELECT number FROM calls UNION SELECT peer FROM messages
    UNION SELECT substring(body FROM '^card ([0-9]{6}) ')::integer FROM messages
    UNION SELECT writer FROM records UNION SELECT writer FROM tickets UNION SELECT person FROM exhibits
    UNION SELECT substring(owner FROM '^[0-9]{6}$')::integer FROM towed_cars
    UNION SELECT substring(mark FROM '^[0-9]{6}$')::integer FROM traces WHERE kind = 'blood'
) AS known WHERE number BETWEEN 100000 AND 999999 AND number NOT IN (SELECT number FROM phones)
]]
