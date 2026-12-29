<p align="center">
  <img src="assets/hero.svg" alt="wishub — visual suite snow edition" width="100%">
</p>

<p align="center">
  <b>wishub</b> — sidebar hub dengan command bar, music player, Dynamic Island, panel melayang, dan widget home.
  Semua bisa di-theme, semua setting, bind, dan layout tersimpan antar sesi. Edisi salju navy.
</p>

<p align="center">
  <img src="assets/snow.svg" alt="" width="100%">
</p>

## Sorotan

| | |
|---|---|
| **Sidebar hub** | Semua fitur dalam satu sidebar rapi: Home, Commands, Players, Music, Scripts, Settings, Plus. |
| **Command bar** | Prefix `;` untuk memanggil command apa pun — search, pin, bind, dan autoexec. |
| **Dynamic Island** | Notifikasi dan status singkat muncul di atas tanpa menutupi layar. |
| **Music player** | Cari dan putar lagu, cover art mewarnai interface secara otomatis, lengkap dengan lyrics. |
| **Players** | Semua pemain di server: goto, spectate, ESP, target HUD, sampai aksi cepat per pemain. |
| **Panel melayang** | Aimbot, ESP, radar, fly, superfly, freecam, reanim, fakelag, rewind, timestop, dan banyak lagi. |
| **Plus** | Command khusus yang bekerja ke sesama pengguna wishub. |
| **Plugins** | Plugin Infinite Yield (`.iy`) jalan tanpa perubahan, plus API panel dan overlay sendiri. |
| **Tema & profil** | Ganti tema, wallpaper, keybind, layout, profil, custom player list, dan hotbar. |
| **Guard** | Notifikasi eksekusi real-time untuk owner: profil, avatar, dan link place. |

## Fitur lengkap

### Antarmuka
- Sidebar hub dengan deck layar penuh untuk tiap tab.
- Command bar dengan pencarian, pin, bind, dan autoexec.
- Dynamic Island, notifikasi, floating tool panel, dan widget home.
- Custom player list dan hotbar.
- Profil, tema, wallpaper, dan layout yang tersimpan otomatis.

### Visual & pemain
- ESP, radar, target HUD, dan daftar pemain lengkap.
- Aimbot panel, rewind, fakelag, timestop, dan efek visual.
- Goto, spectate, dan aksi cepat ke pemain lain dari tab Players.

### Movement & karakter
- Fly, superfly, hat fly, freecam, dan noclip.
- Reanimation, reanim pair, reanim mimic, dan animation bundle.
- Command body dan character untuk mengubah tampilan karakter.

### Musik
- Music player dengan pencarian lagu dan antrean.
- Cover art yang menyesuaikan warna interface.
- Lyrics view dan panel Spotify / Apple Music.

### Scripts & plugins
- Browser script komunitas dengan pencarian dan eksekusi.
- Dukungan plugin Infinite Yield: `;plugins`, `;addplugin`, `;reloadplugins`.
- Helper plugin: `notify`, `getPlayer`, `getRoot`, `execCmd`, `addcmd`, dan service game.
- Plugin bisa membuat panel sendiri lewat `Panel(...)` dan HUD lewat `Overlay(...)`.

### Server & utilitas
- Serverhop, friends, gamepass, UGC, automate, dan quick actions.
- Panel khusus: raknet, vc bypass, zip, touch fling, invisible, dan lainnya.
- Command utility untuk objek, dunia, view, troll, dan fun.

### Edisi salju
- Palet navy wishub dengan aksen biru es.
- Mark dan icon wishub di seluruh interface.
- Efek salju halus di UI.
- Semua fitur premium terbuka.

<p align="center">
  <img src="assets/snow.svg" alt="" width="100%">
</p>

## Mulai

Jalankan di executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/whiskyyyyys/wishubs/main/wishub.luau"))()
```

Atau ambil `wishub.luau` dari repo ini, tempel di executor, lalu Run. Loader mengunduh `wishub.enc`, mendekripsinya, dan menjalankan payload.

**Keybind default**

| Tombol | Aksi |
|---|---|
| `K` | Buka / tutup sidebar |
| `;` | Buka command bar |

Keduanya bisa diubah di Settings. Command pakai prefix `;`, contoh `;fly`.

## Isi repo

| File | Fungsi |
|---|---|
| `wishub.luau` | Loader + dekriptor ChaCha20 (satu-satunya kode plaintext) |
| `wishub.enc` | Payload wishub terenkripsi |
| `tools/encrypt.py` | Encryptor untuk build ulang payload (Python 3, tanpa dependensi) |
| `assets/` | Icon, mark, dan banner animasi wishub |

## Format enkripsi

```
offset 0..3    magic  "WSU1"
offset 4..15   nonce  12 byte (acak per build)
offset 16..    ciphertext = ChaCha20(key, counter mulai 1, nonce) XOR plaintext
```

- Algoritma: ChaCha20 (20 round, sesuai referensi; dites lawan blok vektor standar dan lawan OpenSSL lewat Node).
- Key 32 byte tertanam di loader (`KEY_HEX`) dan di `tools/encrypt.py` (`DEFAULT_KEY_HEX`). Siapa pun yang bisa baca loader bisa baca key — ini lapisan enkripsi/obfuscation untuk payload, bukan secret server.
- Loader butuh library `buffer`, `bit32`, `table.clone`.
- Waktu dekripsi payload penuh di Luau CLI: ~1.4 detik.

## Build ulang payload

```powershell
python tools/encrypt.py path\to\wishub_clean.luau wishub.enc
git add wishub.enc; git commit -m "payload update"; git push
```

`wishub_clean.luau` (source plaintext) sengaja tidak masuk repo. Loader resolve commit `main` terbaru dulu supaya cache raw CDN tidak menahan payload lama.

Test vector:

```powershell
python tools/encrypt.py --selftest
```

<p align="center">
  <img src="assets/wishub-mark-white-128.png" alt="wishub" width="72">
</p>

<p align="center">
  <sub>wishub — visual suite · snow edition</sub>
</p>
