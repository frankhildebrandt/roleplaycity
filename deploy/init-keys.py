"""Initialize server-only secrets. Output is the launcher's public key in hex."""
import os
import secrets
from pathlib import Path

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey


def load_key(name: str) -> bytes:
    location = Path("/etc/roleplaycity") / name
    if not location.exists():
        with location.open("xb") as file:
            file.write(secrets.token_bytes(32))
    if location.is_symlink() or location.stat().st_mode & 0o077:
        raise PermissionError(f"Unsafe permissions on {location}")
    value = location.read_bytes()
    if len(value) != 32:
        raise ValueError(f"Invalid size of {location}")
    return value


def main() -> None:
    os.umask(0o077)
    Path("/etc/roleplaycity").mkdir(mode=0o700, exist_ok=True)
    key = Ed25519PrivateKey.from_private_bytes(load_key("signing.key"))
    load_key("identity.key")
    public = key.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    print(public.hex())


if __name__ == "__main__":
    main()
