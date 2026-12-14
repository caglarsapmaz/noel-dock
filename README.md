<p align="center"><img src="docs/icon.png" width="128" alt="Noel Dock ikonu"></p>

<h1 align="center">Noel Dock</h1>

<p align="center"><strong>Mac'ine yılbaşı gelsin. 🎄<br>Bring Christmas to your Mac.</strong></p>

<p align="center">
  <a href="https://www.swift.org"><img alt="Swift 5" src="https://img.shields.io/badge/SWIFT_5-F05138?style=for-the-badge&logo=swift&logoColor=white"></a>
  <a href="https://developer.apple.com/documentation/appkit"><img alt="AppKit" src="https://img.shields.io/badge/APPKIT-1F1F1F?style=for-the-badge&logo=apple&logoColor=white"></a>
  <a href="https://developer.apple.com/documentation/quartzcore"><img alt="Core Animation" src="https://img.shields.io/badge/CORE_ANIMATION-555555?style=for-the-badge&logo=apple&logoColor=white"></a>
  <a href="https://www.apple.com/macos/"><img alt="macOS 13+" src="https://img.shields.io/badge/MACOS_13+-000000?style=for-the-badge&logo=macos&logoColor=white"></a>
  <img alt="Apple Silicon + Intel" src="https://img.shields.io/badge/UNIVERSAL-A2AAAD?style=for-the-badge&logo=apple&logoColor=black">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/LISANS_MIT-3DA639?style=for-the-badge&logo=opensourceinitiative&logoColor=white"></a>
  <a href="../../releases/latest"><img alt="İndir / Download" src="https://img.shields.io/github/v/release/caglarsapmaz/noel-dock?style=for-the-badge&label=%C4%B0ND%C4%B0R&color=C51111&logo=github"></a>
</p>

<p align="center"><a href="#türkçe">🇹🇷 Türkçe</a> · <a href="#english">🇬🇧 English</a></p>

<img width="1200" alt="Karlı zeminde kayan Noel Baba, kardan adam yapan ve kar topu oynayan çocuklar" src="docs/sahne.gif">

## Türkçe

**Noel Dock** iki parçadan oluşan ücretsiz, reklamsız ve açık kaynaklı bir macOS yılbaşı temasıdır:

1. **Noel Baba uygulaması:** Dock'un hemen üstünde karlı bir zeminde Noel Baba kayıp durur, yolda bereli çocuklarla karşılaşır.
2. **Dock ikonları:** Dock'undaki uygulamalara her biri farklı Noel süslemeleri ekler.

### Noel Baba

- İtip hızlanır, süzülür, sendeler, bazen düşüp kalkar; kenarda kar sıçratarak geri döner
- Kardan adam yapan iki çocuk ve siper arkasından kar topu savaşı yapan iki çocuk. Noel Baba aralarından geçerken ona da atarlar.
- Kar yağışı (menüden kapatılabilir)
- Tıklamaları engellemez
- Tam ekranda, ekran kilitliyken ve uykudayken gizlenip tamamen durur
- Pilde 30, prizde 60 kare/sn. Görünürken tek çekirdeğin yaklaşık %3'ünü kullanır (M serisi bir MacBook'ta).
- Menü çubuğundaki 🎅: gizle, kar yağışı, açılışta başlat, çıkış
- Sistem dili Türkçe ise menü Türkçe, değilse İngilizce

### Kurulum (Noel Baba)

1. [Releases](../../releases/latest) sayfasından `NoelBaba.zip` dosyasını indir, aç ve **NoelBaba.app**'i Uygulamalar klasörüne sürükle.
2. Uygulama Apple tarafından noter onaylı değil. İlk açılışta macOS engellerse **Sistem Ayarları → Gizlilik ve Güvenlik → Yine de Aç** yolunu kullan.
3. Menü çubuğunda 🎅 simgesi belirir. İstersen oradan **Açılışta başlat**'ı işaretle.

### Dock ikonları

<img width="1200" alt="Noel süslemeli Dock ikonları örneği" src="docs/ikonlar.png">

Süslemeler: Noel Baba şapkası, ren geyiği boynuzu, hediye kurdelesi, ışıklar, çobanpüskülü, cüce şapkası, atkı, bere, çam girlandı, silindir şapka.

İkonlar senin kendi uygulamalarından, senin Mac'inde üretilir. **macOS'un Terminal uygulamasında** çalıştır (Command Line Tools gerekir: `xcode-select --install`):

```bash
git clone https://github.com/caglarsapmaz/noel-dock.git
cd noel-dock
./ikonlar.sh
```

Orijinal ikonlara dönmek için:

```bash
./ikonlar.sh geri
```

Bilmen gerekenler:

- macOS, Terminal'in uygulamaları değiştirmesine izin vermeni isteyebilir: *Gizlilik ve Güvenlik → Uygulama Yönetimi → Terminal*. İkonlar `✗` dönerse bu izni açıp tekrar çalıştır.
- Yöneticiye ait uygulamalar (App Store'dan kurulanlar gibi) için şifren istenir.
- Finder, Mesajlar, Takvim gibi sistem uygulamaları macOS koruması (SIP) yüzünden **değiştirilemez**.
- Betik, Dock'undaki uygulamalara daha önce elle koyduğun özel ikonları da kaldırır.
- Bazı uygulamalar güncellenince ikonu sıfırlanır; betiği tekrar çalıştırman yeterli.

### Kaynaktan derleme

```bash
./build.sh install
```

Uygulamayı evrensel (Apple Silicon + Intel) olarak derler, `~/Applications`'a kurar ve başlatır. Intel Mac'te henüz denenmedi.

### Tamamen kaldırma

1. `./ikonlar.sh geri`
2. 🎅 → *Açılışta başlat* işaretini kaldır → *Çıkış*
3. `NoelBaba.app`'i çöpe at

---

## English

**Noel Dock** is a free, ad-free, open source Christmas theme for macOS:

1. **Santa app:** Santa slides back and forth on a snowy path just above your Dock and meets kids in beanies on the way.
2. **Dock icons:** adds a different Christmas decoration to each app in your Dock.

### Santa

- Pushes off, glides, wobbles, sometimes falls and gets back up, then brakes in a spray of snow and turns around
- Two kids building a snowman and two having a snowball fight. They throw at Santa too when he passes.
- Falling snow (can be turned off)
- Click-through: never blocks your mouse
- Hides and fully pauses in full screen, when the screen is locked or asleep
- 30 fps on battery, 60 fps plugged in. About 3% of one CPU core while visible on an M-series MacBook.
- 🎅 menu bar item: hide, snowfall, launch at login, quit
- The menu is in Turkish on Turkish systems, English otherwise

### Install (Santa)

1. Download `NoelBaba.zip` from [Releases](../../releases/latest), unzip it and drag **NoelBaba.app** into Applications.
2. The app is not notarized. If macOS blocks it on first launch, use **System Settings → Privacy & Security → Open Anyway**.
3. A 🎅 icon appears in the menu bar. Turn on **Launch at login** there if you like.

### Dock icons

Decorations: Santa hat, reindeer antlers, gift ribbon, string lights, holly, elf hat, scarf, beanie, pine garland, top hat.

Icons are generated on your Mac from your own apps. Run it in the **macOS Terminal app** (needs the Command Line Tools: `xcode-select --install`):

```bash
git clone https://github.com/caglarsapmaz/noel-dock.git
cd noel-dock
./ikonlar.sh          # apply
./ikonlar.sh geri     # restore the original icons
```

- macOS may ask you to allow Terminal to modify apps: *Privacy & Security → App Management → Terminal*. If you see `✗`, enable it and run again.
- Apps owned by the administrator (App Store installs, for example) ask for your password.
- System apps such as Finder, Messages and Calendar **cannot** be changed because of System Integrity Protection.
- The script also removes custom icons you had set yourself on apps in your Dock.
- Some apps reset their icon when they update; just run the script again.

### Build from source

```bash
./build.sh install
```

Builds a universal (Apple Silicon + Intel) app, installs it to `~/Applications` and launches it. Not yet tested on an Intel Mac.

### Uninstall

`./ikonlar.sh geri`, then 🎅 → untick *Launch at login* → *Quit*, and move `NoelBaba.app` to the Trash.

---

## Proje yapısı / Project structure

```
noel-dock/
├── noel-baba/noel_baba.swift       # Noel Baba, çocuklar, sahne / Santa, kids, scene
├── noel-baba/uygulama_ikonu.swift  # Uygulama ikonunu çizer / draws the app icon
├── ikonlar/noel_ikon.swift         # İkon süslemeleri / icon decorations
├── ikonlar/ikon_uygula.swift       # İkonu uygular, geri alır / applies and restores
├── build.sh                        # Uygulamayı derler / builds the app
└── ikonlar.sh                      # Dock ikonlarını süsler / decorates Dock icons
```

Harici bağımlılık yok, her şey kodla çizilir. / No dependencies, everything is drawn in code.

## Yasal uyarı / Disclaimer

Görsellerdeki uygulama logoları ilgili şirketlerin ticari markalarıdır; bu proje onlarla bağlantılı değildir. Depoda ayrı üçüncü taraf ikon dosyası dağıtılmaz.

App logos shown in the screenshots are trademarks of their respective owners. This project is not affiliated with or endorsed by any of them, and ships no separate third-party icon files.

## Lisans / License

[MIT](LICENSE) © 2026 Çağlar Sapmaz

<p align="center"><sub><b>Çağlar Sapmaz</b> tarafından geliştirildi · <a href="https://github.com/caglarsapmaz">github.com/caglarsapmaz</a></sub></p>
