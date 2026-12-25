# Zafkiel — Tokisaki Kurumi (Date A Live)

"Widget Jam KDE bertema Zafkiel (刻々帝), Malaikat waktu milik Tokisaki Kurumi dari Date A Live."

<p align="center">
  <img src="docs/preview-animated.svg" alt="Zafkiel Clock Preview" width="420">
</p>

<p align="center">
  <a href="docs/index.html">Demo interaktif</a>
</p>

## Isi

- `assets/zafkiel-clock.svg` — wajah jam Zafkiel lengkap (dial + roda gigi + 3 jarum)
- `assets/layers/` — layer SVG terpisah (cincin dial, roda gigi, jarum, bagian tengah)
- `plasma-widget/` — desain widget KDE Plasma 6 (QML + SVG layer)
- `docs/index.html` — demo interaktif Zafkiel Clock (memakai aset yang sama di `assets/layers/`; untuk preview di GitHub Pages, publish dari root repo lalu buka `/docs/`)
- `docs/01-kanon-zafkiel.md` — dokumentasi kanon Tokisaki Kurumi / Zafkiel (Date A Live)

## Build widget

```sh
./build.sh          # paket .plasmoid ke dist/
./build.sh install  # pasang/upgrade ke Plasma
```
