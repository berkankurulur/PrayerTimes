# 🕌 PrayerTimes — iOS App

A lifestyle iOS application that provides accurate daily prayer times, Qibla direction, and prayer notifications based on the user's location.

> 📱 Currently under App Store review

---

## ✨ Features

- 📍 **Location-based prayer times** — Automatically detects user location to calculate accurate daily prayer times
- 🔔 **Prayer notifications** — Sends local notifications to remind users before each prayer
- 🧭 **Qibla direction** — Built-in compass to find the direction of Mecca
- 📅 **Weekly view** — Browse upcoming prayer times for the whole week
- ⚙️ **Settings** — Customizable preferences for calculation method and notification preferences

---

## 🛠 Tech Stack

| Technology | Usage |
|---|---|
| SwiftUI | UI framework |
| URLSession | REST API networking |
| CoreLocation | User location detection |
| UserNotifications | Local prayer reminders |
| MVVM | Architecture pattern |

---

## 📸 Screenshots

*(Coming soon after App Store approval)*

---

## 🚀 Getting Started

1. Clone the repository
```bash
git clone https://github.com/berkankurulur/PrayerTimes.git
```
2. Open `PrayerTimes.xcodeproj` in Xcode
3. Select your target device or simulator
4. Build and run (`Cmd + R`)

> **Note:** Location permissions are required for prayer time calculation.

---

## 📡 API

Prayer times are fetched from a public prayer times API using `URLSession` and decoded with `Codable`.

---

## 👨‍💻 Developer

**Berkan Kurulur** — iOS Developer  
[GitHub](https://github.com/berkankurulur) · [LinkedIn](https://linkedin.com/in/berkankurulur) · kurulurberkan@gmail.com
