import hashlib

def stable_seed(*parts, bits=32) -> int:
    s = "|".join(map(str, parts)).encode("utf-8")
    digest = hashlib.sha256(s).hexdigest()
    return int(digest, 16) % (2**bits)