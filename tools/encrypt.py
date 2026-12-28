"""wishub payload encryptor.

Format (wishub.enc):
    bytes 0..3    magic  b"WSU1"
    bytes 4..15   nonce  12 random bytes
    bytes 16..    ciphertext = ChaCha20(key, counter=1, nonce) XOR plaintext

The matching decryptor lives in wishub.luau (same key, same counter start).
Usage:
    python encrypt.py <plain.luau> <out.enc> [--key HEX] [--nonce HEX]
    python encrypt.py --selftest
"""
from __future__ import annotations

import argparse
import secrets
import struct
import sys
from pathlib import Path

MAGIC = b"WSU1"
DEFAULT_KEY_HEX = "847cccdaef1b748b10e5594b792707b392a7eefacbc8748d439fb21008cb90ca"
COUNTER_START = 1
MASK = 0xFFFFFFFF


def _rotl(v: int, n: int) -> int:
    return ((v << n) | (v >> (32 - n))) & MASK


def _qr(x: list[int], a: int, b: int, c: int, d: int) -> None:
    xa, xb, xc, xd = x[a], x[b], x[c], x[d]
    xa = (xa + xb) & MASK
    xd = _rotl(xd ^ xa, 16)
    xc = (xc + xd) & MASK
    xb = _rotl(xb ^ xc, 12)
    xa = (xa + xb) & MASK
    xd = _rotl(xd ^ xa, 8)
    xc = (xc + xd) & MASK
    xb = _rotl(xb ^ xc, 7)
    x[a], x[b], x[c], x[d] = xa, xb, xc, xd


def chacha20_block(key: bytes, counter: int, nonce: bytes) -> bytes:
    state = [
        0x61707865, 0x3320646E, 0x79622D32, 0x6B206574,
        *struct.unpack("<8I", key),
        counter & MASK,
        *struct.unpack("<3I", nonce),
    ]
    w = state[:]
    for _ in range(10):
        _qr(w, 0, 4, 8, 12)
        _qr(w, 1, 5, 9, 13)
        _qr(w, 2, 6, 10, 14)
        _qr(w, 3, 7, 11, 15)
        _qr(w, 0, 5, 10, 15)
        _qr(w, 1, 6, 11, 12)
        _qr(w, 2, 7, 8, 13)
        _qr(w, 3, 4, 9, 14)
    return struct.pack("<16I", *((w[i] + state[i]) & MASK for i in range(16)))


def chacha20_xor(key: bytes, nonce: bytes, data: bytes, counter: int = COUNTER_START) -> bytes:
    out = bytearray(len(data))
    mv = memoryview(data)
    blk = chacha20_block(key, counter, nonce)
    pos = 0
    n = len(data)
    while pos < n:
        end = min(pos + 64, n)
        chunk = mv[pos:end]
        ks = blk[: end - pos]
        for i in range(end - pos):
            out[pos + i] = chunk[i] ^ ks[i]
        pos = end
        if pos < n:
            counter = (counter + 1) & MASK
            blk = chacha20_block(key, counter, nonce)
    return bytes(out)


def encrypt(plain: bytes, key: bytes, nonce: bytes | None = None) -> bytes:
    if len(key) != 32:
        raise ValueError("key must be 32 bytes")
    if nonce is None:
        nonce = secrets.token_bytes(12)
    if len(nonce) != 12:
        raise ValueError("nonce must be 12 bytes")
    return MAGIC + nonce + chacha20_xor(key, nonce, plain)


def decrypt(blob: bytes, key: bytes) -> bytes:
    if blob[:4] != MAGIC:
        raise ValueError("bad magic")
    nonce = blob[4:16]
    return chacha20_xor(key, nonce, blob[16:])


def selftest() -> None:
    key = bytes(range(32))
    nonce = bytes.fromhex("000000000000004a00000000")
    block = chacha20_block(key, 1, nonce)
    want = bytes.fromhex(
        "224f51f3401bd9e12fde276fb8631ded"
        "8c131f823d2c06e27e4fcaec9ef3cf78"
        "8a3b0aa372600a92b57974cded2b9334"
        "794cba40c63e34cdea212c4cf07d41b7"
    )
    assert block == want, "ChaCha20 reference block failed"
    key = secrets.token_bytes(32)
    msg = bytes(range(256)) * 3 + b"tail"
    blob = encrypt(msg, key)
    assert decrypt(blob, key) == msg, "round-trip failed"
    print("selftest ok")


def main() -> int:
    ap = argparse.ArgumentParser(description="Encrypt the wishub Luau payload (ChaCha20).")
    ap.add_argument("input", nargs="?", help="plaintext .luau file")
    ap.add_argument("output", nargs="?", help="output .enc file")
    ap.add_argument("--key", default=DEFAULT_KEY_HEX, help="32-byte key as hex (default: repo key)")
    ap.add_argument("--nonce", default=None, help="12-byte nonce as hex (default: random)")
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()
    if args.selftest:
        selftest()
        return 0
    if not args.input or not args.output:
        ap.error("input and output are required")
    key = bytes.fromhex(args.key)
    nonce = bytes.fromhex(args.nonce) if args.nonce else None
    src = Path(args.input)
    plain = src.read_bytes()
    blob = encrypt(plain, key, nonce)
    assert decrypt(blob, key) == plain
    dst = Path(args.output)
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(blob)
    print(f"{src} -> {dst}: {len(plain)} bytes plain, {len(blob)} bytes enc, nonce {blob[4:16].hex()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
