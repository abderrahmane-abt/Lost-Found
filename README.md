<div align="center">

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=28&pause=1000&color=3B82F6&center=true&vCenter=true&width=600&lines=Lost+%26+Found+ESTSB+%F0%9F%93%B1;Helping+students+find+what+matters." alt="Typing SVG" />

<br/>

[![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Material 3](https://img.shields.io/badge/Material%203-Design-757575?style=for-the-badge&logo=material-design&logoColor=white)](https://m3.material.io)
[![Provider](https://img.shields.io/badge/Provider-State%20Management-5C6BC0?style=for-the-badge)](https://pub.dev/packages/provider)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

<br/>

*Mobile app for ESTSB students to report and recover lost items.*

</div>

---

## 🎯 Overview

| Property | Value |
|---|---|
| 📱 Platform | Flutter (iOS & Android) |
| 👥 Target Users | ~300 ESTSB students |
| 🏗️ Architecture | Frontend-only with local persistence (SQLite) |
| 🔧 State Management | Provider |
| 🎨 Design System | Material 3 |
| 🌓 Theme | Dark & Light mode |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>= 3.0.0`
- Dart SDK `>= 3.0.0`

### Install & Run

```bash
# Clone the repository
git clone https://github.com/Moorix101/lost-found-estsb.git
cd lost-found-estsb

# Install dependencies
flutter pub get

# Run on connected device or emulator
flutter run

# Build release APK
flutter build apk --release
```

---

## 🗂️ Project Structure

```
lib/
├── main.dart                         # App entry, navigation state machine
├── theme/
│   └── app_theme.dart                # Material 3 theme, colors, dark/light
├── models/
│   ├── user_model.dart               # User data model
│   └── post_model.dart               # Post data model (Lost/Found)
├── providers/
│   ├── user_provider.dart            # Auth/user state
│   ├── post_provider.dart            # Feed and post management
│   └── theme_provider.dart           # Dark/light mode toggle
├── data/
│   └── mock_data.dart                # Mock users, posts, departments, floors
├── screens/
│   ├── splash_screen.dart            # Animated splash with ESTSB branding
│   ├── onboarding_screen.dart        # 4-page tutorial with animations
│   ├── account_creation_screen.dart  # Fake ESTSB Connect auth
│   ├── home_screen.dart              # Main feed with tabs (All / Lost / Found)
│   ├── create_post_screen.dart       # Multi-field post creation form
│   ├── pending_approval_screen.dart  # Admin simulation + countdown
│   ├── post_detail_screen.dart       # Full post view with hero image
│   └── my_posts_screen.dart          # User profile + post management
└── widgets/
    ├── post_card.dart                # Rich post card with type badges
    └── user_avatar.dart              # Avatar with initials fallback
```

---

## ✨ Features

### 🔄 Complete App Flow

| Step | Screen | Description |
|------|--------|-------------|
| 1 | **Splash** | Animated logo with scale + fade transitions |
| 2 | **Onboarding** | 4 illustrated pages with smooth page indicators |
| 3 | **Auth** | Fake ESTSB Connect login with loading animation |
| 4 | **Home Feed** | Tabbed feed: All · Lost · Found with pull-to-refresh |
| 5 | **Create Post** | Full form with type toggle, location & photo picker |
| 6 | **Pending** | Countdown timer + admin simulation button |
| 7 | **Post Detail** | Hero image, full info, contact CTA |
| 8 | **My Profile** | Stats, pending posts, manage own posts |

### 🎨 UI/UX Highlights

- Material 3 design system throughout
- Full dark & light mode support
- Animated transitions between screens
- Pulsing animation on pending state
- Scale-in animation on approval confirmation
- Rich post cards with colored LOST/FOUND badges
- Smooth page indicator dots on onboarding
- Pull-to-refresh with simulated delay

### 🤖 Admin Simulation

Since this is a frontend-only demo:

- Posts start as `PENDING` after creation
- **Auto-approve countdown:** 8 seconds
- **Manual trigger:** "Simuler approbation admin" button
- Approved posts immediately appear in the main feed
- Hidden approve button also available in profile screen

---

## 🎨 Design Tokens

| Token | Light | Dark |
|-------|-------|------|
| Primary | `#1A56DB` | `#3B82F6` |
| Lost (Red) | `#EF4444` | `#EF4444` |
| Found (Green) | `#10B981` | `#10B981` |
| Pending (Amber) | `#F59E0B` | `#F59E0B` |
| Background | `#F8FAFC` | `#0F172A` |
| Card | `#FFFFFF` | `#1E293B` |

---

## 📊 Mock Data

- **8 pre-seeded posts** (4 lost, 4 found) — all approved, across different locations
- **5 mock users** from different departments
- **4 floors** with realistic room names in French
- **7 departments** matching ESTSB offerings

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| [`provider`](https://pub.dev/packages/provider) | Lightweight state management |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | Typography |
| [`smooth_page_indicator`](https://pub.dev/packages/smooth_page_indicator) | Onboarding dots |
| [`flutter_animate`](https://pub.dev/packages/flutter_animate) | Micro-animations |
| [`shimmer`](https://pub.dev/packages/shimmer) | Loading skeletons |
| [`uuid`](https://pub.dev/packages/uuid) | Unique post IDs |

---

<div align="center">

Built with ❤️ for ESTSB students ·[ Higher School of Technology SB](https://www.estsb.ucd.ac.ma/)

</div>
