import hashlib
import hmac
import secrets
import sys
from datetime import datetime

SECRET = b"NED-METALLURGY-ZIA-UL-MURSALEEN-2026-KEY-V1"


def generate_key() -> str:
    id_hex = secrets.token_hex(4).upper()
    sig_hex = hmac.new(SECRET, id_hex.encode("utf-8"), hashlib.sha256).hexdigest()[:8].upper()
    return f"NEDDM-{id_hex[:4]}-{id_hex[4:]}-{sig_hex[:4]}-{sig_hex[4:]}"


def verify_key(key: str) -> bool:
    clean = key.strip().upper().replace(" ", "")
    parts = clean.split("-")
    if len(parts) != 5 or parts[0] != "NEDDM":
        return False
    id_hex = parts[1] + parts[2]
    sig_hex = parts[3] + parts[4]
    if len(id_hex) != 8 or len(sig_hex) != 8:
        return False
    expected = hmac.new(SECRET, id_hex.encode("utf-8"), hashlib.sha256).hexdigest()[:8].upper()
    return hmac.compare_digest(sig_hex, expected)


def main():
    count = 1
    label = ""
    if len(sys.argv) > 1:
        try:
            count = max(1, int(sys.argv[1]))
        except ValueError:
            label = " ".join(sys.argv[1:])
    if len(sys.argv) > 2:
        label = " ".join(sys.argv[2:])

    print("=" * 56)
    print("  NED Download Manager - License Key Generator")
    print("  Zia Ul Mursaleen | Dept. of Metallurgical Engineering")
    print("  NED University of Engineering & Technology")
    print("=" * 56)
    print()

    keys = [generate_key() for _ in range(count)]
    stamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    log_path = "generated-keys.txt"
    with open(log_path, "a", encoding="utf-8") as f:
        for k in keys:
            assert verify_key(k)
            line = f"{k}  | {stamp}" + (f" | {label}" if label else "")
            print(f"  {k}")
            f.write(line + "\n")

    print()
    print(f"Saved {count} key(s) to {log_path}")


if __name__ == "__main__":
    main()
