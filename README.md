# GeoAttend

GeoAttend is a smart geo-fenced attendance management application built using Flutter and Firebase.
The system automatically records attendance based on a user's real-time GPS location relative to an authorized workplace area.

Designed for organizations and institutions, GeoAttend helps automate attendance tracking, reduce proxy attendance, and provide secure location-based monitoring.

---

## Features

### Authentication System

* User Registration
* Secure Login & Logout
* Firebase Authentication
* Session Persistence
* Role-Based Access

### Geo-Fenced Attendance

* Automatic Check-In
* Automatic Check-Out
* Real-Time GPS Tracking
* Office Radius Detection
* Multiple Attendance Sessions Per Day

### Employee Features

* Attendance History
* Session Duration Tracking
* Attendance Reminders
* Manual Attendance Requests
* QR-Based Backup Attendance

### Employer/Admin Features

* Employee Monitoring Dashboard
* Manage Office Locations
* Attendance Reports
* Approve/Reject Requests
* Field Work Assignment

### Smart Security Features

* Mock GPS Detection
* Impossible Speed Detection
* Device Verification
* Root Device Detection

### Offline Support

* Local Attendance Storage
* Automatic Sync When Internet Returns

---

## Technology Stack

### Frontend

* Flutter
* Dart

### Backend

* Firebase Authentication
* Cloud Firestore
* Firebase Cloud Messaging

### Device APIs

* GPS Location Services
* Internet Connectivity
* Device Permissions

---

## System Workflow

```text
Employee enters office area
        ↓
GPS location detected
        ↓
Geo-fence validation
        ↓
Automatic Check-In
        ↓
Attendance stored in Firebase
```

---

## Project Structure

```text
GeoAttend/
│
├── android/
├── lib/
├── test/
├── pubspec.yaml
├── pubspec.lock
├── .gitignore
├── README.md
└── SYSTEM_SPECIFICATION.md
```

---

## Installation

### Clone Repository

```bash
git clone https://github.com/Pankhuri-kri/GeoAttend.git
```

### Navigate to Project

```bash
cd GeoAttend
```

### Install Dependencies

```bash
flutter pub get
```

### Run Application

```bash
flutter run
```

---

## Firebase Setup

This project uses Firebase as the backend service.

Required Firebase services:

* Firebase Authentication
* Cloud Firestore
* Firebase Cloud Messaging

Make sure Firebase is configured properly before running the application.

---

## Future Improvements

* AI-Based Attendance Insights
* Face Verification
* Advanced Analytics Dashboard
* Biometric Authentication
* Dark Mode
* Web Admin Panel

---

## Screenshots

Add application screenshots here.

Example:

* Login Screen
* Employee Dashboard
* Attendance History
* Geo-Fence Detection
* Employer Dashboard

---

## Author

Pankhuri Kumari

---

## License

This project is developed for educational and learning purposes.
