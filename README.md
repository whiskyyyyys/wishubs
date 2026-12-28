# wishub

Roblox cheat — payload terenkripsi (ChaCha20), loader di repo ini.

![wishub](assets/wishub-icon-128.png)

## Pakai

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/whiskyyyyys/wishubs/main/wishub.luau"))()
```

Atau ambil `wishub.luau` dari repo, tempel di executor, Run. Loader download `wishub.enc`, dekripsi, lalu `loadstring` payload-nya.

## Isi repo

| File | Fungsi |
|---|---|
| `wishub.luau` | Loader + dekriptor ChaCha20 (satu-satunya kode plaintext) |
| `wishub.enc` | Payload wishub terenkripsi (5.18 MB) |
| `tools/encrypt.py` | Encryptor untuk build ulang payload (Python 3, tanpa dependensi) |
| `assets/` | Icon dan mark wishub |
| `extras/` | Script pendukung: FakeVR client + server relay |

## Format enkripsi

```
offset 0..3    magic  "WSU1"
offset 4..15   nonce  12 byte (acak per build)
offset 16..    ciphertext = ChaCha20(key, counter mulai 1, nonce) XOR plaintext
```

- Algoritma: ChaCha20 (20 round, sesuai referensi; dites lawan blok vektor standar dan lawan OpenSSL lewat Node).
- Key 32 byte tertanam di loader (`KEY_HEX`) dan di `tools/encrypt.py` (`DEFAULT_KEY_HEX`). Siapa pun yang bisa baca loader bisa baca key — ini lapisan enkripsi/obfuscation untuk payload, bukan secret server.
- Loader butuh library `buffer`, `bit32`, `table.clone` (tersedia di Luau modern / Potassium).
- Waktu dekripsi payload penuh di Luau CLI: ~1.4 detik.

## Build ulang payload

```powershell
python tools/encrypt.py ..\roblox-cheat\decrypted\wishub_clean.luau wishub.enc
git add wishub.enc; git commit -m "payload update"; git push
```

`wishub_clean.luau` (source plaintext) sengaja tidak masuk repo. Loader pakai cache-buster `?t=<os.time()>`, jadi `git push` langsung kepakai tanpa ganti URL.

Test vector:

```powershell
python tools/encrypt.py --selftest
```
