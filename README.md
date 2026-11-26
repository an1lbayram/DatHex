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

## 💻 Sistem Gereksinimleri

1. **Windows 10 veya Windows 11**
2. **Winget (Windows Paket Yöneticisi):** Windows 10/11 sistemlerde varsayılan olarak yüklü gelir. (Yüklü değilse [App Installer](https://apps.microsoft.com/detail/9nblggh4nns1) üzerinden edinebilirsiniz).
3. **Yönetici Yetkisi:** Sistem paketlerini güncellemek için gereklidir.

---

## 🚀 Kurulum ve Çalıştırma

### ⚡ Tek Satırda Kurulum ve Çalıştırma (Hızlı Başlangıç)

PowerShell pencerenizi **Yönetici Olarak** açıp aşağıdaki komutu yapıştırın:

```powershell
git clone https://github.com/an1lbayram/DatHex.git; cd DatHex; Start-Process DatHex.bat -Verb RunAs
```

*(Git kurulu değilse, doğrudan bat dosyasını indirip çalıştırabilirsiniz):*
```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/an1lbayram/DatHex/main/DatHex.bat" -OutFile "DatHex.bat"; Start-Process DatHex.bat -Verb RunAs
```

---

### 📋 Adım Adım Kurulum (Hiç Bilmeyenler İçin)

#### 1️⃣ Projeyi İndirin
- [GitHub Deposu](https://github.com/an1lbayram/DatHex) sayfasından yeşil **Code** butonuna tıklayıp **Download ZIP** deyin.
- İndirilen ZIP dosyasını klasöre çıkartın.
*(Veya terminalden `git clone https://github.com/an1lbayram/DatHex.git` yazın).*

#### 2️⃣ Klasöre Geçin
Dosyaları çıkarttığınız klasörü açın. İçinde `DatHex.bat` dosyasını göreceksiniz.

#### 3️⃣ Yönetici Olarak Çalıştırın
- `DatHex.bat` dosyasına **sağ tıklayın**.
- **"Yönetici olarak çalıştır"** (Run as Administrator) seçeneğine tıklayın.
- Çıkan Windows onay penceresine **Evet** deyin.

#### 4️⃣ Dili Seçin ve Kullanmaya Başlayın
Uygulama açıldığında:
1. Dil tercihinizi seçin (`1` - Türkçe, `2` - English).
2. Menüden yapmak istediğiniz işlemi seçin:
   - `[1]` Tüm uygulamaları güncelle
   - `[2]` Güncellenebilir uygulamaları listele
   - `[3]` CLI rengini değiştir
   - `[4]` Belirli uygulamaları hariç tut
   - `[5]` Çıkış

---

## 📄 Lisans

Bu proje [MIT Lisansı](LICENSE) ile lisanslanmıştır.

**Geliştirici:** [Anıl Bayram](https://an1lbayram.vercel.app/) | [GitHub](https://github.com/an1lbayram)
