<div align="center">

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&size=26&pause=1000&color=1A237E&center=true&vCenter=true&width=650&lines=The+Excellent+Science+Academy+Chiniot;Offline-First+Academy+Management+App;Flutter+%7C+Admin+%E2%80%A2+Teacher+%E2%80%A2+Parent+Roles" alt="Typing SVG" />

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Offline First](https://img.shields.io/badge/Offline--First-Yes-success?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-blueviolet?style=for-the-badge)

</div>

---

## 📖 About

**The Excellent Science Academy Chiniot** app is an offline-first school management system built with Flutter. It runs a full academy's day-to-day operations — attendance, fees, exams, marks, and teacher salaries — entirely on-device, with a Supabase schema in place to sync data to the cloud.

> 🎓 *"Quality Education, Offline-First Manager."*

---

## ✨ Features

| Role | Capabilities |
|---|---|
| 🛡️ **Admin** | Manage students & teachers, mark attendance, track fees, create exams, generate salary records, view expenses |
| 👨‍🏫 **Teacher** | Subject-authorized access, enter marks for assigned subjects, view assigned classes |
| 👨‍👩‍👧 **Parent** | View their child's attendance, fees, exam results, and marks |

### Core Modules
- 🎫 **Student Management** — Roll number, class (9/10), section (Boys/Girls), optional group (Biology/CS), fee category (Regular/Concession/Free)
- 🧑‍🏫 **Teacher Management** — Subject assignment & authorization workflow, profile pictures
- 📅 **Attendance** — Daily Present / Absent / Leave tracking per student, per teacher
- 💰 **Fee Management** — Monthly dues, partial/paid/unpaid status, payment history
- 📝 **Exams & Marks** — Weekly / Monthly / Series exams per academic session, subject-wise marks entry
- 💵 **Salary Records** — Automated split: 33% academy share / 67% teacher pool, subject-wise share calculation
- 🧾 **Expense Tracking** — Categorized academy expenses
- 📄 **PDF Generation** — Result cards, fee receipts, and reports via `pdf` + `printing`
- 🌓 **Light/Dark Theme** — Custom flat design system with a navy/gold color palette

---

## 🏗️ Architecture

```mermaid
flowchart TD
    A[Flutter UI] -->|Provider| B[AuthProvider]
    A -->|Reads/Writes| C[LocalDataService]
    C -->|JSON tables| D[(SharedPreferences<br/>Local Storage)]
    C -.->|isDirty flag sync| E[(Supabase<br/>PostgreSQL)]
    B --> F{User Role}
    F -->|admin| G[Admin Dashboard]
    F -->|teacher| H[Teacher Dashboard]
    F -->|parent| I[Parent Dashboard]
    A --> J[PDFService]
    J --> K[Result Cards / Receipts / Reports]
```

The app is **offline-first**: every table (`students`, `teachers`, `fees`, `attendance`, `exams`, `marks`, `salary_records`, `expenses`, etc.) is stored locally as JSON via `SharedPreferences`, with an `is_dirty` flag on each record to track unsynced changes against the mirrored `supabase_schema.sql` PostgreSQL schema — so the app works fully offline and can sync when back online.

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart SDK ^3.12.2) |
| State Management | `provider` |
| Local Storage | `shared_preferences` (JSON-backed local DB) |
| Cloud Backend (schema) | Supabase (PostgreSQL + RLS policies) |
| PDF Generation | `pdf`, `printing` |
| Fonts | `google_fonts` |
| Image Handling | `image_picker` |
| Unique IDs | `uuid` |
| Platforms | Android, iOS, Web, Windows, macOS, Linux |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart ^3.12.2)
- Android Studio / Xcode (for mobile builds) or a browser (for web)

### Installation

```bash
git clone https://github.com/faizan-haider5/fil.git
cd fil
flutter pub get
flutter run
```

### Cloud Sync Setup (optional)
The Supabase schema is included at [`supabase_schema.sql`](./supabase_schema.sql). To enable cloud sync:
1. Create a [Supabase](https://supabase.com/) project
2. Run `supabase_schema.sql` in the SQL editor to create tables and RLS policies
3. Wire up your Supabase URL/anon key in the app's service layer

---

## 📂 Project Structure

```
lib/
├── main.dart              # App entry point & UI screens
├── constants.dart         # Color palette, spacing, styles
├── theme.dart              # Light/dark theme config
├── models/                 # Data models (Student, Teacher, Fee, Exam, Mark, ...)
├── providers/
│   └── auth_provider.dart  # Role-based auth (Admin/Teacher/Parent/Guest)
└── services/
    ├── local_data_service.dart  # Offline-first local JSON data store
    └── pdf_service.dart         # PDF generation (cards, receipts, reports)
```

---

## 📄 Database Schema

Full schema with Row-Level Security policies: [`supabase_schema.sql`](./supabase_schema.sql)

Tables: `admins`, `teachers`, `teacher_subject_authorization`, `students`, `parents`, `attendance`, `fees`, `exams`, `marks`, `salary_records`, `expenses`

---

## 👤 Author

**Faizan Haider**

---

<div align="center">

Built with 💙 in Flutter

</div>
