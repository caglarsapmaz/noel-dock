<p align="center"><img src="docs/icon.png" width="128" alt="Noel Dock ikonu"></p>

<h1 align="center">Noel Dock</h1>

<p align="center"><strong>Mac'ine ve Windows'una yılbaşı gelsin. 🎄<br>Bring Christmas to your Mac and Windows PC.</strong></p>

<p align="center">
  <a href="https://www.swift.org"><img alt="Swift 5" src="https://img.shields.io/badge/SWIFT_5-F05138?style=for-the-badge&logo=swift&logoColor=white"></a>
  <a href="https://developer.apple.com/documentation/appkit"><img alt="AppKit" src="https://img.shields.io/badge/APPKIT-1F1F1F?style=for-the-badge&logo=apple&logoColor=white"></a>
  <a href="https://developer.apple.com/documentation/quartzcore"><img alt="Core Animation" src="https://img.shields.io/badge/CORE_ANIMATION-555555?style=for-the-badge&logo=apple&logoColor=white"></a>
  <a href="https://www.apple.com/macos/"><img alt="macOS 13+" src="https://img.shields.io/badge/MACOS_13+-000000?style=for-the-badge&logo=macos&logoColor=white"></a>
  <a href="#windows"><img alt="Windows 10/11" src="https://img.shields.io/badge/WINDOWS_10%2F11-0078D4?style=for-the-badge"></a>
  <img alt="Apple Silicon + Intel" src="https://img.shields.io/badge/UNIVERSAL-A2AAAD?style=for-the-badge&logo=apple&logoColor=black">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/LISANS_MIT-3DA639?style=for-the-badge&logo=opensourceinitiative&logoColor=white"></a>
  <a href="../../releases/latest"><img alt="İndir / Download" src="https://img.shields.io/github/v/release/caglarsapmaz/noel-dock?style=for-the-badge&label=%C4%B0ND%C4%B0R&color=C51111&logo=github"></a>
</p>

<p align="center"><a href="#türkçe">🇹🇷 Türkçe</a> · <a href="#english">🇬🇧 English</a></p>

<img width="1200" alt="Karlı zeminde kızakla kayan Noel Baba, kardan adam yapan ve kar topu oynayan çocuklar" src="docs/sahne.gif">

## Türkçe

**Noel Dock**, macOS ve Windows için ücretsiz, reklamsız ve açık kaynaklı bir yılbaşı uygulamasıdır. Dock'un ya da görev çubuğunun hemen üstünde Noel Baba kızağıyla karda kayar, yolda bereli çocuklarla karşılaşır.

### Özellikler

- Kızağını sallanarak hızlandırır, süzülür, sendeler; kenarda kar sıçratarak döner
- Yaklaşık dakikada bir peşine bir kar topu takılır: yuvarlandıkça yavaş yavaş büyür ve yetişince onu kızaktan uçurur, o da kalkıp geri biner
- Kardan adam yapan iki çocuk ve siper arkasından kar topu savaşı yapan iki çocuk. Noel Baba aralarından geçerken ona da atarlar.
- Kar yağışı (menüden kapatılabilir)
- Tıklamaları engellemez
- Tam ekranda, ekran kilitliyken ve uykudayken gizlenip tamamen durur
- Prizde 60, pilde 30 kare/sn hedefler ve ekranın yenilenme hızına uyar. M4 bir MacBook'ta uygulama tek çekirdeğin yaklaşık %3'ünü, ekranı çizen sistem süreci de ek olarak yaklaşık %17'sini kullanır; gizliyken bu yük kalkar.
- Saatte bir GitHub'a yeni sürüm olup olmadığını sorar, varsa ekranda bir pencereyle haber verir. Başka hiçbir yere bağlanmaz.
- Menü çubuğundaki 🎅 (Windows'ta saatin yanındaki simge): gizle, kar yağışı, açılışta başlat, çıkış
- Sistem dili Türkçe ise menü Türkçe, değilse İngilizce

### Kurulum: macOS

1. [Releases](../../releases/latest) sayfasından `NoelBaba.zip` dosyasını indir, aç ve **NoelBaba.app**'i Uygulamalar klasörüne sürükle.
2. Uygulama Apple tarafından noter onaylı değil. İlk açılışta macOS engellerse **Sistem Ayarları → Gizlilik ve Güvenlik → Yine de Aç** yolunu kullan.
3. Menü çubuğunda 🎅 simgesi belirir. İstersen oradan **Açılışta başlat**'ı işaretle.

<a id="windows"></a>

### Kurulum: Windows 10/11

1. [Releases](../../releases/latest) sayfasından `NoelDock.exe` dosyasını indir ve kalıcı bir klasöre koy. Kurulum yok, dosyayı açman yeterli.
2. Dosya imzalı değil. SmartScreen uyarırsa **Ek bilgi → Yine de çalıştır**'ı seç.
3. Saatin yanındaki simgeye sağ tıkla: gizle, kar yağışı, açılışta başlat, çıkış. Simge görünmüyorsa `^` okunun altındadır.

Noel Baba ana ekranda, görev çubuğunun üstünde kayar.

### Kaynaktan derleme

```bash
./build.sh install
```

Uygulamayı evrensel (Apple Silicon + Intel) olarak derler, `~/Applications`'a kurar ve başlatır. Intel Mac'te henüz denenmedi.

Windows sürümü ([.NET SDK](https://dotnet.microsoft.com/download) ile, Windows'ta ya da Mac'te derlenir):

```bash
dotnet build windows -c Release
```

Sonuç: `windows/bin/Release/net48/NoelDock.exe`

### Tamamen kaldırma

1. 🎅 → *Açılışta başlat* işaretini kaldır → *Çıkış*
2. `NoelBaba.app`'i çöpe at

Windows'ta: simgeden *Açılışta başlat* işaretini kaldır → *Çıkış* → `NoelDock.exe`'yi sil.

Dock ikonu süslemesi 1.2'den sonra kaldırıldı. Daha önce uyguladıysan orijinal ikonlara dönmek için: `git checkout v1.2 && ./ikonlar.sh geri`

---

## English

**Noel Dock** is a free, ad-free, open source Christmas app for macOS and Windows. Santa rides his sleigh back and forth in the snow just above your Dock or taskbar and meets kids in beanies on the way.

### Features

- Rocks his sleigh up to speed, glides, wobbles, then brakes in a spray of snow and turns around
- About once a minute a snowball chases him: it slowly grows as it rolls, then knocks him off the sleigh, and he hops back in
- Two kids building a snowman and two having a snowball fight. They throw at Santa too when he passes.
- Falling snow (can be turned off)
- Click-through: never blocks your mouse
- Hides and fully pauses in full screen, when the screen is locked or asleep
- Targets 60 fps plugged in and 30 on battery, in step with your display. On an M4 MacBook the app uses about 3% of one CPU core, plus about 17% in the system process that draws the screen; hiding Santa removes that load.
- Asks GitHub every hour whether there is a new version and tells you with a window on screen. It connects to nothing else.
- 🎅 menu bar item (on Windows, the icon next to the clock): hide, snowfall, launch at login, quit
- The menu is in Turkish on Turkish systems, English otherwise

### Install: macOS

1. Download `NoelBaba.zip` from [Releases](../../releases/latest), unzip it and drag **NoelBaba.app** into Applications.
2. The app is not notarized. If macOS blocks it on first launch, use **System Settings → Privacy & Security → Open Anyway**.
3. A 🎅 icon appears in the menu bar. Turn on **Launch at login** there if you like.

### Install: Windows 10/11

1. Download `NoelDock.exe` from [Releases](../../releases/latest) and keep it in a permanent folder. There is no installer; just open it.
2. The file is not signed. If SmartScreen warns you, choose **More info → Run anyway**.
3. Right-click the icon next to the clock: hide, snowfall, launch at login, quit. If you can't see it, look under the `^` arrow.

Santa rides on the main display, just above the taskbar.

### Build from source

```bash
./build.sh install
```

Builds a universal (Apple Silicon + Intel) app, installs it to `~/Applications` and launches it. Not yet tested on an Intel Mac.

Windows version (needs the [.NET SDK](https://dotnet.microsoft.com/download); builds on Windows or on a Mac):

```bash
dotnet build windows -c Release
```

Output: `windows/bin/Release/net48/NoelDock.exe`

### Uninstall

🎅 → untick *Launch at login* → *Quit*, then move `NoelBaba.app` to the Trash.

On Windows: untick *Launch at login* → *Quit*, then delete `NoelDock.exe`.

Dock icon decorations were removed after 1.2. If you applied them earlier, restore your original icons with: `git checkout v1.2 && ./ikonlar.sh geri`

---

## Proje yapısı / Project structure

```
noel-dock/
├── noel-baba/noel_baba.swift       # Noel Baba, çocuklar, sahne / Santa, kids, scene
├── noel-baba/uygulama_ikonu.swift  # Uygulama ikonunu çizer / draws the app icon
├── windows/Sahne.cs                # Windows: hareket / movement
├── windows/NoelBaba.cs             # Windows: pencere, çizim, menü / window, drawing, menu
├── windows/Guncelleme.cs           # Windows: yeni sürüm kontrolü / update check
├── windows/parcalar/               # Swift çizimlerinden üretilir / exported from the Swift drawings
└── build.sh                        # Uygulamayı derler / builds the app
```

Harici bağımlılık yok, her şey Swift koduyla çizilir. Çizimler değişince Windows parçalarını yenile: / No dependencies, everything is drawn in Swift. After changing a drawing, refresh the Windows parts:

```bash
swiftc noel-baba/noel_baba.swift -o /tmp/noel && /tmp/noel --parcalar windows/parcalar
```

## Lisans / License

[MIT](LICENSE) © 2026 Çağlar Sapmaz

<p align="center"><sub><b>Çağlar Sapmaz</b> tarafından geliştirildi · <a href="https://github.com/caglarsapmaz">github.com/caglarsapmaz</a></sub></p>
