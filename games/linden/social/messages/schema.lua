-- One row for every copy of a message. Both copies share the id, and each goes with the phone that owns it.
return [[
CREATE TABLE messages (
    owner integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    id bigint NOT NULL,
    peer integer NOT NULL,
    outgoing boolean NOT NULL,
    unread boolean NOT NULL,
    body text NOT NULL,
    sent_at timestamptz NOT NULL,
    PRIMARY KEY (owner, id)
);
CREATE INDEX messages_id ON messages (id)
]]
