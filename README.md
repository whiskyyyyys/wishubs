<div align="center">

<img src="assets/hero.svg" alt="wishub — visual suite snow edition" width="100%">

<br>

**Sidebar hub untuk Roblox dengan command bar, music player, Dynamic Island, panel melayang, dan widget home.**
Semua bisa di-theme. Setting, bind, dan layout tersimpan antar sesi.

<br>

<a href="#mulai"><img src="https://img.shields.io/badge/MULAI-5%20DETIK-0EA5E9?style=for-the-badge&labelColor=0B1220" alt="Mulai"></a>
<img src="https://img.shields.io/badge/PAYLOAD-ChaCha20-6366F1?style=for-the-badge&labelColor=0B1220" alt="ChaCha20">
<img src="https://img.shields.io/badge/FORMAT-WSU1-8B5CF6?style=for-the-badge&labelColor=0B1220" alt="WSU1">
<img src="https://img.shields.io/badge/EDISI-SALJU%20NAVY-BAE6FD?style=for-the-badge&labelColor=0B1220" alt="Salju navy">

<br><br>

<a href="#sorotan">Sorotan</a> &nbsp;·&nbsp;
<a href="#fitur-lengkap">Fitur</a> &nbsp;·&nbsp;
<a href="#mulai">Mulai</a> &nbsp;·&nbsp;
<a href="#cara-kerja-loader">Cara Kerja</a> &nbsp;·&nbsp;
<a href="#isi-repo">Repo</a> &nbsp;·&nbsp;
<a href="#format-enkripsi">Enkripsi</a> &nbsp;·&nbsp;
<a href="#build-ulang-payload">Build Ulang</a> &nbsp;·&nbsp;
<a href="#troubleshooting">Troubleshooting</a>

</div>

<img src="assets/divider.svg" alt="" width="100%">

## Sorotan

<table>
<tr>
<td width="50%" valign="top">
<h3>Sidebar hub</h3>
<p>Semua fitur dalam satu sidebar rapi: Home, Commands, Players, Music, Scripts, Settings, Plus.</p>
</td>
<td width="50%" valign="top">
<h3>Command bar</h3>
<p>Prefix <code>;</code> untuk memanggil command apa pun — search, pin, bind, dan autoexec.</p>
</td>
</tr>
<tr>
<td valign="top">
<h3>Dynamic Island</h3>
<p>Notifikasi dan status singkat muncul di atas tanpa menutupi layar.</p>
</td>
<td valign="top">
<h3>Music player</h3>
<p>Cari dan putar lagu, cover art mewarnai interface secara otomatis, lengkap dengan lyrics.</p>
</td>
</tr>
<tr>
<td valign="top">
<h3>Players</h3>
<p>Semua pemain di server: goto, spectate, ESP, target HUD, sampai aksi cepat per pemain.</p>
</td>
<td valign="top">
<h3>Panel melayang</h3>
<p>Aimbot, ESP, radar, fly, superfly, freecam, reanim, fakelag, rewind, timestop, dan banyak lagi.</p>
</td>
</tr>
<tr>
<td valign="top">
<h3>Plus</h3>
<p>Command khusus yang bekerja ke sesama pengguna WISHUB.</p>
</td>
<td valign="top">
<h3>Plugins</h3>
<p>Plugin Infinite Yield (<code>.iy</code>) jalan tanpa perubahan, plus API panel dan overlay sendiri.</p>
</td>
</tr>
<tr>
<td valign="top">
<h3>Tema &amp; profil</h3>
<p>Ganti tema, wallpaper, keybind, layout, profil, custom player list, dan hotbar.</p>
</td>
<td valign="top">
<h3>Guard</h3>
<p>Notifikasi eksekusi real-time untuk owner: profil, avatar, dan link place.</p>
</td>
</tr>
<tr>
<td valign="top">
<h3>Discord webhook</h3>
<p>Log chat dan join/leave server ke webhook Discord lewat <b>Settings → Chat &amp; Identity → Logging</b>.</p>
</td>
<td valign="top">
<h3>Branding WISHUB</h3>
<p>Mark WISHUB sendiri — ikon W bertema Santa Hat, nama tampil kapital di seluruh UI.</p>
</td>
</tr>
</table>

<img src="assets/divider.svg" alt="" width="100%">

## Fitur lengkap

<details open>
<summary><b>Antarmuka</b></summary>
<br>

- Sidebar hub dengan deck layar penuh untuk tiap tab.
- Command bar dengan pencarian, pin, bind, dan autoexec.
- Dynamic Island, notifikasi, floating tool panel, dan widget home.
- Custom player list dan hotbar.
- Profil, tema, wallpaper, dan layout yang tersimpan otomatis.

</details>

<details open>
<summary><b>Visual &amp; pemain</b></summary>
<br>

- ESP, radar, target HUD, dan daftar pemain lengkap.
- Aimbot panel, rewind, fakelag, timestop, dan efek visual.
- Goto, spectate, dan aksi cepat ke pemain lain dari tab Players.

</details>

<details open>
<summary><b>Movement &amp; karakter</b></summary>
<br>

- Fly, superfly, hat fly, freecam, dan noclip.
- Reanimation, reanim pair, reanim mimic, dan animation bundle.
- Command body dan character untuk mengubah tampilan karakter.

</details>

<details open>
<summary><b>Musik</b></summary>
<br>

- Music player dengan pencarian lagu dan antrean.
- Cover art yang menyesuaikan warna interface.
- Lyrics view dan panel Spotify / Apple Music.

</details>

<details open>
<summary><b>Scripts &amp; plugins</b></summary>
<br>

- Browser script komunitas dengan pencarian dan eksekusi.
- Dukungan plugin Infinite Yield: `;plugins`, `;addplugin`, `;reloadplugins`.
- Helper plugin: `notify`, `getPlayer`, `getRoot`, `execCmd`, `addcmd`, dan service game.
- Plugin bisa membuat panel sendiri lewat `Panel(...)` dan HUD lewat `Overlay(...)`.

</details>

<details open>
<summary><b>Server &amp; utilitas</b></summary>
<br>

- Serverhop, friends, gamepass, UGC, automate, dan quick actions.
- Panel khusus: raknet, vc bypass, zip, touch fling, invisible, dan lainnya.
- Command utility untuk objek, dunia, view, troll, dan fun.

</details>

<details open>
<summary><b>Logging &amp; identitas</b></summary>
<br>

- Webhook Discord untuk chat: toggle <b>Log chat messages</b> + isi <b>Chat webhook</b>.
- Webhook Discord untuk join/leave: toggle <b>Log player join/leave</b> + isi <b>Join webhook</b>.
- Tersimpan di `wishub/settings.json` dan dikirim lewat `request` / `http_request` executor.
- Anti-spam chat, notifikasi spam, dan spatial shield.
- Nametag dan overhead diubah ke **WISHUB**, termasuk icon decal di atas kepala.

</details>

<details open>
<summary><b>Edisi salju</b></summary>
<br>

- Palet navy WISHUB dengan aksen biru es.
- Mark, icon, dan logo nametag di atas kepala memakai decal Roblox `103767399273918` lewat `rbxthumb://type=Asset&id=103767399273918&w=420&h=420` (ImageLabel in-game tidak menerima ID decal mentah), fallback glyph `W`.
- Efek salju halus di UI.
- Semua fitur premium terbuka.

</details>

<img src="assets/divider.svg" alt="" width="100%">

## Mulai

<img src="assets/terminal.svg" alt="wishub di executor" width="100%">

> [!NOTE]
> Butuh executor dengan `game:HttpGet` / `game:HttpGetAsync`, `loadstring` / `load`, `buffer`, `bit32`, `table.clone`, dan akses jaringan ke `raw.githubusercontent.com` serta `api.github.com`.

### Satu baris di executor

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/whiskyyyyys/wishubs/main/wishub.luau"))()
```

### Manual

Ambil `wishub.luau` dari repo ini, tempel di executor, lalu **Run**. Loader mengunduh `wishub.enc`, mendekripsinya, dan menjalankan payload.

### Keybind default

| Tombol | Aksi |
| :---: | --- |
| <kbd>K</kbd> | Buka / tutup sidebar |
| <kbd>;</kbd> | Buka command bar |

Keduanya bisa diubah di **Settings**. Command pakai prefix `;` — contoh `;fly`, `;goto <nama>`, `;music <judul>`.

---

## Cara kerja loader

```mermaid
flowchart LR
    A["wishub.luau"] --> B["GET commits/main"]
    B --> C{"SHA valid?"}
    C -- ya --> D["GET raw /&lt;sha&gt;/wishub.enc"]
    C -- tidak --> F["GET raw /main/wishub.enc?t=..."]
    D --> E{"Unduh sukses?"}
    E -- ya --> G["Cek magic WSU1 + nonce"]
    E -- tidak --> F
    F --> G
    G --> H["Dekripsi ChaCha20"]
    H --> I["loadstring → jalankan payload"]
```

| Tahap | Detail |
| --- | --- |
| **Resolve SHA** | `api.github.com/repos/whiskyyyyys/wishubs/commits/main` → SHA 40 karakter commit terbaru. |
| **Pin ke SHA** | Unduh `raw.githubusercontent.com/whiskyyyyys/wishubs/<sha>/wishub.enc`. Path ber-SHA tidak kena cache CDN. |
| **Fallback** | Kalau API gagal / rate limit / unduhan gagal, loader pakai `main/wishub.enc?t=<os.time()>`. |
| **Dekripsi** | Cek magic `WSU1`, baca 12-byte nonce, ChaCha20 counter mulai 1, blok 64 byte. |
| **Eksekusi** | `loadstring(source, "=wishub")` lalu jalankan. |

> [!TIP]
> Payload penuh ±5 MB, jadi eksekusi pertama butuh koneksi dan beberapa detik. Eksekusi berikutnya tetap mengunduh ulang supaya selalu dapat versi terbaru.

---

## Isi repo

| File | Fungsi |
| --- | --- |
| `wishub.luau` | Loader + dekriptor ChaCha20 — satu-satunya kode plaintext |
| `wishub.enc` | Payload wishub terenkripsi (±5 MB) |
| `tools/encrypt.py` | Encryptor untuk build ulang payload — Python 3, tanpa dependensi eksternal |
| `assets/hero.svg` | Banner utama animasi |
| `assets/divider.svg` | Divider animasi |
| `assets/terminal.svg` | Simulasi eksekusi di executor |
| `assets/snow.svg` | Divider salju animasi |
| `assets/wishub-icon*.png` | Icon WISHUB (Santa Hat W, 512 & 128) |
| `assets/wishub-logo-animated.svg` | Logo animasi — salju turun, topi bob, sparkle |
| `assets/wishub-icon-decal-512.png` / `-1024.png` | PNG opaque siap upload decal Roblox |
| `.gitignore` | Menahan source plaintext `wishub_clean.luau` tetap di luar repo |

---

## Format enkripsi

```text
┌──────────────────┬──────────┬──────────────────────────────────────────────┐
│ offset 0..3      │ 4 byte   │ magic  "WSU1"                                │
│ offset 4..15     │ 12 byte  │ nonce  acak per build                        │
│ offset 16..      │ sisa     │ ciphertext = ChaCha20(key, ctr=1, nonce)     │
│                  │          │              XOR plaintext                   │
└──────────────────┴──────────┴──────────────────────────────────────────────┘
```

- **Algoritma** — ChaCha20 20 round sesuai referensi; dites lawan blok vektor standar dan lawan OpenSSL lewat Node.
- **Counter** — mulai 1, naik per blok 64 byte; blok terakhir dipotong sesuai sisa payload.
- **Endian** — loader memakai `buffer.writeu32` native-endian (little-endian di semua target Roblox).
- **Key** — 32 byte tertanam di loader (`KEY_HEX`) dan di `tools/encrypt.py` (`DEFAULT_KEY_HEX`). Siapa pun yang bisa baca loader bisa baca key — lapisan enkripsi/obfuscation payload, bukan secret server.
- **Performa** — dekripsi payload penuh di Luau CLI ±1.4 detik.

---

## Build ulang payload

> [!IMPORTANT]
> `wishub_clean.luau` (source plaintext) sengaja tidak masuk repo.

**PowerShell**

```powershell
python tools/encrypt.py path\to\wishub_clean.luau wishub.enc
git add wishub.enc
git commit -m "payload update"
git push
```

**Bash**

```bash
python3 tools/encrypt.py path/to/wishub_clean.luau wishub.enc
git add wishub.enc && git commit -m "payload update" && git push
```

Encryptor mencetak ukuran plain, ukuran `enc`, dan nonce build. Round-trip encrypt → decrypt di-assert sebelum file ditulis.

### Test vector

```powershell
python tools/encrypt.py --selftest
# selftest ok
```

### Flag

| Flag | Fungsi |
| --- | --- |
| `--key HEX` | Pakai key 32 byte lain (default: key repo) |
| `--nonce HEX` | Pakai nonce tetap 12 byte (default: acak) |
| `--selftest` | Cek blok referensi ChaCha20 + round-trip |

> [!WARNING]
> Ganti key? Ubah di dua tempat sekaligus — `DEFAULT_KEY_HEX` di `tools/encrypt.py` dan `KEY_HEX` di `wishub.luau` — lalu build ulang payload dan commit keduanya.

---

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| --- | --- | --- |
| `wishub: empty payload response` | Executor tanpa `HttpGet`, atau jaringan diblokir | Pakai executor dengan `game:HttpGet`, cek akses ke `raw.githubusercontent.com` |
| `wishub: invalid payload header` | Response bukan `wishub.enc` (HTML error, proxy, file terpotong) | Cek URL manual, pastikan ukuran ±5 MB |
| `wishub: bad payload: ...` | `wishub.enc` tidak cocok dengan key di loader | Rebuild dengan key yang sama di kedua file |
| UI tidak muncul / error `buffer` atau `table.clone` | Fungsi executor tidak lengkap | Update executor, atau pakai yang menyediakan `buffer`, `bit32`, `table.clone` |
| Masih jalan payload lama setelah push | Cache raw CDN di path `main` | Tunggu 1–2 menit; loader normalnya sudah resolve lewat SHA commit terbaru |
| Loader lambat / gagal ambil SHA | Rate limit API GitHub (60 req/jam tanpa auth) | Loader otomatis fallback ke `main/wishub.enc?t=...` |
| Menu webhook Discord tidak muncul | Masih memuat build lama sebelum perbaikan Settings deck | Tunggu 1–2 menit atau eksekusi ulang; buka **Settings → Chat & Identity → Logging** |
| Kamera terasa kaku / patah-patah setelah execute | Build lama menambah hook metatable `game` (`__newindex`/`__namecall`) + sweep `workspace:GetDescendants()` tiap 0,2 detik dari blok ganti teks | Sudah dihapus di payload terbaru — sweep dibatasi ke karakter pemain tiap 1 detik; eksekusi ulang `wishub.luau` |

<img src="assets/divider.svg" alt="" width="100%">

<div align="center">

<img src="assets/wishub-icon-128.png" alt="WISHUB" width="72">

<br><br>

**WISHUB** — visual suite · snow edition

<sub>Sidebar hub · command bar · music player · Dynamic Island · floating panels · home widgets</sub>

</div>
