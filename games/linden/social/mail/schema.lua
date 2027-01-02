-- Mailboxes of Packet Row. An address stays taken when its figure is gone, so nobody can pose as somebody else with it.
-- Both copies of a mail share the id, and each goes with the phone that owns it.
return [[
CREATE TABLE mail_accounts (
    address text PRIMARY KEY,
    number integer UNIQUE REFERENCES phones ON DELETE SET NULL
);
CREATE TABLE mails (
    owner integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    id bigint NOT NULL,
    address text NOT NULL,
    outgoing boolean NOT NULL,
    unread boolean NOT NULL,
    subject text NOT NULL,
    body text NOT NULL,
    sent_at timestamptz NOT NULL,
    PRIMARY KEY (owner, id)
);
CREATE INDEX mails_id ON mails (id);
CREATE TABLE mail_blocks (
    owner integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    address text NOT NULL,
    PRIMARY KEY (owner, address)
)
]]
