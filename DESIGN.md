---
name: "TransGo Jakarta Design System"
description: "Sistem desain utilitarian, cerah, dan berfokus pada peta untuk pelacakan transportasi umum Jakarta secara real-time (TransJakarta, KRL, MRT, LRT)."
---

## Overview

TransGo Jakarta dirancang sebagai utilitas transportasi harian yang cepat, tenang, dan tepercaya bagi komuter Jakarta. Antarmuka mengutamakan kejelasan informasi dalam hitungan detik—bahkan saat digunakan satu tangan di halte yang ramai, di bawah terik matahari, atau pada koneksi tidak stabil.

Gaya visual memadukan **Minimalisme Fungsional** dengan **Kejelasan Kartografis**: latar belakang putih bersih (`#FFFFFF`) sebagai kanvas utama, peta menjadi elemen hero yang memenuhi layar, serta kartu dan lembar bawah (*bottom sheet*) mengambang di atasnya dengan sudut membulat lembut dan bayangan halus. Mode gelap (*dark mode*) penuh disediakan dengan warna netral gelap yang nyaman di mata pada perjalanan malam.

## Colors

Palet warna dibangun di atas fondasi netral yang tenang agar warna jalur transportasi menjadi penanda visual utama tanpa saling bersaing.

- **Primary (Aksi Utama Netral):** Menggunakan abu-abu gelap/slate netral (`#0F172A` pada mode terang, `#F8FAFC` pada mode gelap) untuk tombol aksi utama, status aktif navigasi, dan penekanan tipografi.
- **Mode Transportasi (Warna + Ikon + Label):**
  - **TransJakarta (TJ):** Biru (`#2151DA` terang / `#B7C4FF` gelap) — dipasangkan dengan ikon bus dan label `TJ`.
  - **KRL Commuter Line:** Merah (`#B91C1C` terang / `#FFB4AB` gelap) — dipasangkan dengan ikon kereta komuter dan label `KRL`.
  - **MRT Jakarta:** Hijau (`#006C4E` terang / `#6ADBAE` gelap) — dipasangkan dengan ikon metro bawah tanah dan label `MRT`.
  - **LRT Jabodebek / Jakarta:** Oranye (`#AC3400` terang / `#FFB59D` gelap) — dipasangkan dengan ikon kereta layang dan label `LRT`.
- **Status Layanan:**
  - **Tepat Waktu (`ontime`):** Hijau (`#006D30` terang / `#79DB8D` gelap).
  - **Terlambat (`delayed`):** Amber/Oranye (`#9B4500` terang / `#FFB68E` gelap).
  - **Terganggu (`disrupted`):** Merah (`#B91C1C` terang / `#FFB4AB` gelap).
  - **Luring (`offline`):** Abu-abu (`#475569` terang / `#94A3B8` gelap).

Setiap pasangan `<role>` dan `on-<role>` memenuhi rasio kontras WCAG AA (minimal 4.5:1) agar tetap terbaca di bawah sinar matahari langsung. Warna tidak pernah berdiri sendiri sebagai satu-satunya penanda; selalu pasangkan dengan ikon yang berbeda dan label teks.

```yaml
colors:
  light:
    primary: "#0F172A"
    on-primary: "#FFFFFF"
    primary-container: "#E2E8F0"
    on-primary-container: "#0F172A"
    secondary: "#334155"
    on-secondary: "#FFFFFF"
    secondary-container: "#F1F5F9"
    on-secondary-container: "#1E293B"
    background: "#FFFFFF"
    on-background: "#0F172A"
    surface: "#FFFFFF"
    surface-dim: "#F1F5F9"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F8FAFC"
    surface-container: "#F1F5F9"
    surface-container-high: "#E2E8F0"
    surface-container-highest: "#CBD5E1"
    on-surface: "#0F172A"
    on-surface-variant: "#475569"
    outline: "#64748B"
    outline-variant: "#CBD5E1"
    inverse-surface: "#0F172A"
    inverse-on-surface: "#F8FAFC"
    error: "#B91C1C"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#410002"
    tj: "#2151DA"
    on-tj: "#FFFFFF"
    tj-container: "#DCE1FF"
    on-tj-container: "#001551"
    krl: "#B91C1C"
    on-krl: "#FFFFFF"
    krl-container: "#FFDAD6"
    on-krl-container: "#410002"
    mrt: "#006C4E"
    on-mrt: "#FFFFFF"
    mrt-container: "#BDFFDF"
    on-mrt-container: "#002115"
    lrt: "#AC3400"
    on-lrt: "#FFFFFF"
    lrt-container: "#FFDBD0"
    on-lrt-container: "#390C00"
    ontime: "#006D30"
    on-ontime: "#FFFFFF"
    ontime-container: "#C5FFCA"
    on-ontime-container: "#00210A"
    delayed: "#9B4500"
    on-delayed: "#FFFFFF"
    delayed-container: "#FFDBCA"
    on-delayed-container: "#331200"
    disrupted: "#B91C1C"
    on-disrupted: "#FFFFFF"
    disrupted-container: "#FFDAD6"
    on-disrupted-container: "#410002"
    offline: "#475569"
    on-offline: "#FFFFFF"
    offline-container: "#E2E8F0"
    on-offline-container: "#0F172A"
  dark:
    primary: "#F8FAFC"
    on-primary: "#0F172A"
    primary-container: "#1E293B"
    on-primary-container: "#F8FAFC"
    secondary: "#CBD5E1"
    on-secondary: "#0F172A"
    secondary-container: "#1E293B"
    on-secondary-container: "#E2E8F0"
    background: "#0B0F17"
    on-background: "#F8FAFC"
    surface: "#0B0F17"
    surface-dim: "#0B0F17"
    surface-bright: "#1E293B"
    surface-container-lowest: "#06090F"
    surface-container-low: "#111827"
    surface-container: "#1E293B"
    surface-container-high: "#273549"
    surface-container-highest: "#334155"
    on-surface: "#F8FAFC"
    on-surface-variant: "#94A3B8"
    outline: "#64748B"
    outline-variant: "#334155"
    inverse-surface: "#F8FAFC"
    inverse-on-surface: "#0F172A"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000B"
    on-error-container: "#FFDAD6"
    tj: "#B7C4FF"
    on-tj: "#002682"
    tj-container: "#0039B5"
    on-tj-container: "#DCE1FF"
    krl: "#FFB4AB"
    on-krl: "#690005"
    krl-container: "#93000B"
    on-krl-container: "#FFDAD6"
    mrt: "#6ADBAE"
    on-mrt: "#003827"
    mrt-container: "#00513A"
    on-mrt-container: "#BDFFDF"
    lrt: "#FFB59D"
    on-lrt: "#5D1800"
    lrt-container: "#832600"
    on-lrt-container: "#FFDBD0"
    ontime: "#79DB8D"
    on-ontime: "#003916"
    ontime-container: "#005323"
    on-ontime-container: "#C5FFCA"
    delayed: "#FFB68E"
    on-delayed: "#532200"
    delayed-container: "#763300"
    on-delayed-container: "#FFDBCA"
    disrupted: "#FFB4AB"
    on-disrupted: "#690005"
    disrupted-container: "#93000B"
    on-disrupted-container: "#FFDAD6"
    offline: "#94A3B8"
    on-offline: "#0F172A"
    offline-container: "#334155"
    on-offline-container: "#E2E8F0"
```

## Typography

Sistem tipografi memadukan **Plus Jakarta Sans** untuk judul, angka ETA besar, dan nama halte/stasiun agar tampil geometris dan akrab bagi pengguna Indonesia, serta **Instrument Sans** untuk teks fungsional, daftar rute, dan metadata agar mudah dipindai pada ukuran kecil. **Source Code Pro** digunakan untuk kode koridor atau informasi teknis bila diperlukan.

Hierarki ukuran mengikuti skala tegas **24 / 20 / 16 / 14 / 12 px** dengan `tabular-nums` wajib pada semua angka waktu tunggu (ETA), jarak, dan jam operasional.

```yaml
typography:
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.4px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.25px
  title-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: -0.1px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.1px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Tata letak **Mobile-First (390×844)** dirancang untuk penggunaan satu tangan: kontrol pencarian dan filter moda berada di area atas yang jelas, peta mengisi seluruh latar, sementara daftar halte terdekat, detail kedatangan, dan aksi cepat berada di *bottom sheet* yang mudah dijangkau ibu jari. Target sentuh (*tap target*) minimum adalah **44×44 px** di seluruh komponen interaktif.

Pada layar **Tablet/Desktop (1280×1024)**, peta tetap menjadi kanvas penuh di sebelah kanan, sementara *bottom sheet* berubah menjadi panel sisi kiri mengambang selebar 400px dengan bayangan lembut.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
  tap-min: 44px
```

## Elevation & Depth

Hierarki kedalaman menggunakan **Bayangan Halus Mengambang (*Soft Ambient Shadows*)** yang dipadukan dengan lapisan permukaan tonal agar elemen UI yang mengambang di atas peta tetap terpisah jelas tanpa terasa berat:
- Elemen mengambang di atas peta (kolom pencarian, tombol lokasi, kartu kendaraan, *bottom sheet*) menggunakan `bg-light-surface dark:bg-dark-surface` dengan batas tipis `border-light-outline-variant/60 dark:border-dark-outline-variant/60` dan bayangan lembut (`shadow-lg` / `0 8px 24px rgba(15, 23, 42, 0.08)`).
- Kartu di dalam daftar menggunakan kontras tonal (`surface-container-low` di atas `surface`) dengan jarak antar kartu yang lega.

## Shapes

Sudut membulat yang ramah dan konsisten antara **12px hingga 16px** memberi kesan modern dan mudah didekati:
- Kartu utama, *bottom sheet*, dan modal: `16px` (`rounded-lg`).
- Tombol aksi utama, kolom input, dan kartu daftar: `12px` (`rounded-md`).
- Chip filter moda, lencana koridor, dan indikator status: `9999px` (`rounded-full`) atau `8px` (`rounded-DEFAULT`) untuk kode rute kompak.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Gerakan bersifat cepat, fungsional, dan hemat daya agar tidak mengganggu keterbacaan di luar ruangan. *Bottom sheet* dan kartu kendaraan masuk dengan perlambatan halus (`220ms`), sementara perubahan filter moda merespons seketika (`120ms`). Indikator pembaruan langsung (*live pulse*) menggunakan denyut halus pada titik status tanpa efek berkedip yang mengganggu.

```yaml
motion:
  tap-feedback:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  sheet-snap:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  card-pop:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

Seluruh teks antarmuka menggunakan **Bahasa Indonesia** yang ringkas, lugas, dan akrab bagi komuter harian Jakarta (menghindari istilah teknis yang kaku atau terjemahan harfiah yang janggal).

- **Nada bicara:** Tenang, langsung ke inti, dan membantu (contoh: *"Diperbarui 8 dtk lalu"*, *"Mau ke mana?"*, *"Tiba dalam 3 mnt"*).
- **Kapitalisasi:** *Sentence case* untuk judul, label tombol, dan pesan status; singkatan resmi moda (`TJ`, `KRL`, `MRT`, `LRT`) selalu huruf kapital.
- **Terminologi konsisten:** Gunakan *Halte* untuk TransJakarta, *Stasiun* untuk KRL/MRT/LRT, *Koridor/Rute* untuk jalur, *Berangkat sekarang* untuk waktu keberangkatan.
- **Format angka & waktu:** Gunakan `tabular-nums`, singkatan waktu singkat (`mnt`, `dtk`, `jam`), dan jarak meter/kilometer (`180 m`, `1,2 km`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`

## Do's and Don'ts

- **Do:** Selalu pasangkan warna moda dengan ikon khusus (`directions_bus` untuk TJ, `train` untuk KRL, `subway` untuk MRT, `tram` untuk LRT) dan label teks (`TJ`, `KRL`, `MRT`, `LRT`).
- **Do:** Pastikan setiap tombol, chip filter, dan baris halte memiliki area sentuh minimal tinggi/lebar `44px`.
- **Don't:** Jangan tampilkan layar pendaftaran/login atau gerbang akun di alur mana pun.
- **Don't:** Jangan gunakan gradien mencolok, teks di atas foto tanpa kontras tinggi, atau elemen dekoratif yang mengurangi keterbacaan di bawah sinar matahari.
