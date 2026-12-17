# 📋 Baithak & Brews — Completed (Zero-Server) vs. Pending Features List

## ✅ Completed Without Any External Server
- **Free QR Digital Menu (`docs/index.html` + GitHub Pages):** Mobile-ready menu with all 25 dish photos, search, categories, `EN / ગુજરાતી` toggle, Jain badges, and guest order calculator.
- **Built-in Cafe Wi-Fi Live Waiter Pad (`lib/services/local_sync_server.dart`):** Counter PC runs its own local `dart:io` HTTP server (`http://<local-ip>:8080`) so staff phones on the same cafe Wi-Fi can send live orders directly to the counter PC without Firebase/Supabase/external server.
- **Offline POS, Cash Calculator, Expenses, Inventory & P&L:** Both Flutter App (`baithak_brews_pos`) and Cross-Platform CLI (`baithak_cli`) work 100% offline with JSON Backup/Restore, CSV export, `EN / ગુજ` toggle, Owner PIN (`1234`), and full keyboard shortcuts.
- **GitHub Actions CI/CD:** Separate workflows for Tests/CLI, Android APK/AAB, iOS (No-Codesign IPA), macOS Desktop App, Windows Desktop App, and GitHub Pages (`docs/`).

---

## ⏳ PENDING (Requires External Server, Hardware, or Paid Accounts)

| # | Pending Feature | Status | Kyu Pending Hai (Requirement) | Current Workaround Ready |
| :-: | :--- | :---: | :--- | :--- |
| **1** | **Internet Cloud Live Sync (Outside Cafe / Multi-Branch)** | `PENDING` | External cloud database/backend server chahiye (VPS + Dart/SQLite API, ya Firebase/Supabase). | Cafe ke andar **Wi-Fi Live Server** (`http://IP:8080`) + bahar ke liye **JSON Backup/Restore** ya Tailscale free tunnel. |
| **2** | **Direct Thermal Printer (58mm / 80mm ESC/POS Auto-Print)** | `PENDING` | Physical Bluetooth/USB thermal printer hardware shop par testing & pairing ke liye chahiye. | Bill & KOT screen preview + 1-tap **Copy for WhatsApp**. |
| **3** | **Play Store / App Store Live Publishing (Signed Release)** | `PENDING` | Paid Google Play Console (\$25) & Apple Developer (\$99/yr) accounts + signing keystores chahiye. | GitHub Actions me unsigned iOS `.ipa` aur Android `.apk` builds ready hain. |
| **4** | **Automated WhatsApp Business API Broadcasts** | `PENDING` | Meta WhatsApp Business Cloud API approval + webhook server chahiye. | Manual 1-tap **Copy Receipt for WhatsApp** ready hai. |
| **5** | **Customer Phone CRM & Loyalty Points** | `PENDING` | Central database sync hone par multi-device loyalty history best kaam karti hai. | Table guest count aur bill history active hai. |
| **6** | **Live GitHub Pages Activation (One-Time Toggle)** | `PENDING` | GitHub Repo **Settings → Pages** me Source = **GitHub Actions** (ya `main / docs`) select karna baaki hai. | `docs/index.html` + `pages.yml` already added! |

