# ⚡ DatHex v1.4 - Application Updater for Windows

![Windows](https://img.shields.io/badge/OS-Windows%2010%20%7C%2011-blue?logo=windows)
![Winget](https://img.shields.io/badge/Package%20Manager-Winget-0078D4)
![License](https://img.shields.io/badge/License-MIT-green)

Windows sistemlerinde yüklü olan tüm uygulamaları `winget` paket yöneticisini kullanarak güvenli, hızlı ve tek tıkla güncelleyen açık kaynaklı batch (.bat) aracı.

> 🔹 Türkçe ve İngilizce (TR/EN) dil desteği sunar.

---

## ✨ Özellikler

- 🚀 **Tek Komutla Güncelleme:** Tüm uygulamaları tek bir dokunuşla güncelleyin.
- 🔒 **Güvenli Yönetici Kontrolü:** Yönetici yetkisi gerektiğini otomatik algılar ve uyarır.
- 🌐 **Bağlantı Denetimi:** Aktif internet bağlantısını kontrol eder.
- 🔍 **Winget Otomatik Kontrol:** Sistemde `winget` kurulu değilse indirme yönergelerini sunar.
- 📋 **Güncellenebilir Liste:** Hangi uygulamaların yeni sürümü olduğunu anında listeler.
- ☁️ **Sessiz Mod (`--silent`):** Güncellemeleri arka planda kullanıcıyı rahatsız etmeden yapar.
- 🎨 **Özelleştirilebilir Tema:** CLI renklerini dilediğiniz gibi değiştirin.
- ❌ **Uygulama Hariç Tutma:** Güncellenmesini istemediğiniz özel programları listeden muaf tutun.
- 🌍 **TR / EN Dil Desteği:** Türkçe ve İngilizce dilleri arasında kolay seçim.

---

## 🧩 Kolay Kurulum

DatHex, Windows için tek bir batch (`.bat`) aracıdır. Node.js, npm veya `package.json` gerekmez.

### ✅ Ön Koşullar

- Windows 10 veya Windows 11.
- Winget (`winget` komutu). DatHex bunu başlangıçta kontrol eder; yoksa resmi App Installer sayfasını açar.
- İnternet bağlantısı. DatHex başlangıçta bağlantıyı kontrol eder.
- Yönetici yetkisi. DatHex, menüyü açmadan önce yönetici olarak çalıştırıldığını kontrol eder.
- Depoyu klonlamak için Git. Git yoksa ZIP indirme seçeneğini kullanın.

### 📋 Adım Adım Komutlar

1. PowerShell'i açın. Depoyu klonlamak için:
   ```powershell
   git clone https://github.com/an1lbayram/DatHex.git
   Set-Location .\DatHex
   ```
   Git kullanmıyorsanız GitHub deposundan **Code > Download ZIP** ile indirin, ZIP'i çıkarın ve PowerShell'de çıkarılan `DatHex` klasörüne geçin.
2. `DatHex.bat` dosyasının bulunduğu klasörde olduğunuzu doğrulayın:
   ```powershell
   Get-Item .\DatHex.bat
   ```

### ▶️ Çalıştırma

Aynı PowerShell penceresinde aracı yönetici yetkisiyle başlatın:

```powershell
Start-Process -FilePath (Join-Path (Get-Location) 'DatHex.bat') -Verb RunAs
```

UAC isteminde **Evet** deyin. Dil seçimi ekranında `[1]` English veya `[2]` Türkçe seçin; ardından `[1]` tüm uygulamaları güncelleme, `[2]` güncellenebilirleri listeleme, `[3]` renk değiştirme, `[4]` uygulamaları güncellemeden hariç tutma veya `[5]` çıkış seçeneğini kullanın. Güncelleme seçenekleri sistemdeki uygulamalara etki eder.

---

## 📄 Lisans

Bu proje [MIT Lisansı](LICENSE) ile lisanslanmıştır.

**Geliştirici:** [Anıl Bayram](https://an1lbayram.vercel.app/) | [GitHub](https://github.com/an1lbayram)
