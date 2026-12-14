# QR Transit Alert — Personalized Destination Tracking and Alerting for Public Transport

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%5E3.7.0-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Publication](https://img.shields.io/badge/Publication-Indiana%20Journal%20of%20Multidisciplinary%20Research%20Vol.%206%2C%20Issue%204%20(2026)-1f425f?style=for-the-badge)](https://doi.org/10.5281/zenodo.21623415)
[![DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.21623415-blue?style=for-the-badge&logo=zenodo&logoColor=white)](https://doi.org/10.5281/zenodo.21623415)

**QR Transit Alert** is an integrated dual-application mobile system built with Flutter, designed to assist public transport commuters in avoiding missed stops caused by inattention, fatigue, or drowsiness. The project consists of two synchronized mobile applications:

- **`conductor_app/`** — The **Conductor App** for issuing QR-encoded tickets, printing thermal receipts, managing bus stops and routes, and monitoring passenger exit statuses in real time.
- **`passenger_app/`** — The **Passenger App** for scanning ticket QR codes, displaying digital tickets, tracking live GPS routes, and delivering proximity-based wake-up alerts.

---

## Introduction

This work introduces a practical mobile system designed to assist public transportation commuters in avoiding missed stops due to inattention or drowsiness. By encoding destination coordinates into ticket QR codes, the Passenger App extracts destination details upon scanning and initiates real-time GPS tracking, displaying both the bus route and the traveler's current location on an interactive map.

When the bus comes within **1 kilometer** of the passenger's destination stop, the software delivers repeated alerts every **30 seconds**. If the passenger acknowledges the alert, the alarms stop and the conductor is notified of the confirmed exit. Otherwise, if the passenger fails to respond, a missed-stop notification is automatically sent to the conductor. Additionally, the system supports low-battery background operation and digital ticketing—safeguarding user privacy, reducing manual ticket inspection, and improving overall trip safety.

---

## Problem & Proposed Solution

### The Problem
Daily commuters and long-distance bus passengers frequently miss their intended stops due to sleeping, distraction, poor visibility at night, or unfamiliarity with routes. At the same time, conductors must manually track passenger drop-off points across crowded buses, leading to human error, delays, and passenger inconvenience.

### The Proposed Solution
QR Transit Alert bridges the gap between passengers and conductors through lightweight QR ticketing and automated GPS geofencing:
1. **QR-Based Destination Encoding**: The Conductor App generates a ticket containing a QR code with the destination stop coordinates and ticket metadata.
2. **Automated Proximity Alerting**: Once scanned by the Passenger App, a battery-efficient foreground/background service monitors GPS distance to the destination and triggers repeating 30-second alerts within a 1 km radius.
3. **Closed-Loop Conductor Feedback**: Passenger acknowledgments immediately silence alarms and update Cloud Firestore; unacknowledged or missed stops trigger real-time alerts on the Conductor App.

---

## Applications Overview

### 1. Passenger App (`passenger_app/`)

The Passenger App empowers commuters with automated stop reminders, live route visualization, and digital ticket management without requiring continuous manual screen checking.

#### Key Features
- **QR Ticket Scanning**: Scans printed or displayed QR tickets using the device camera (`mobile_scanner`) or gallery images (`image_picker`) to extract destination coordinates and ticket ID.
- **Digital Ticket Display**: Stores and renders an interactive digital ticket card with stop name, destination coordinates, and ticket ID.
- **Real-Time GPS & Route Map**: Displays the passenger's live location, route polyline, and destination marker on OpenStreetMap (`flutter_map` + `geolocator`).
- **1 km Proximity Repeating Alerts**: Triggers high-priority repeating notifications every 30 seconds (`awesome_notifications`) once within 1,000 meters of the destination.
- **One-Tap Acknowledgment**: Pressing **OK** on the alert stops repeating alarms, ends the active journey, and updates the passenger's status in Firebase.
- **Low-Battery Background Operation**: Uses `flutter_foreground_task` to keep GPS tracking reliable even when the screen is off or the app is minimized.
- **Journey History & Profile**: Saves local passenger details and past journeys via `shared_preferences`.

#### Screenshot

<p align="center">
  <img src="screenshots/passenger_app.jpeg" alt="Passenger App Screenshot" width="300" />
</p>

---

### 2. Conductor App (`conductor_app/`)

The Conductor App streamlines ticket issuance, route configuration, and real-time passenger drop-off monitoring for bus conductors.

#### Key Features
- **Ticket & QR Generation**: Generates digital and printable tickets with embedded QR codes (`qr_flutter`) and unique ticket IDs (`uuid`), calculating fares based on configurable per-kilometer rates.
- **Bluetooth Thermal Printing**: Connects to portable Bluetooth thermal printers (`blue_thermal_printer`) to print physical tickets with QR codes.
- **Live Bus & Route Map**: Tracks the bus's live GPS location and renders the active route between stops using OpenStreetMap (`flutter_map`) and OSRM polylines.
- **Stop & Route Management**: Allows conductors to add bus stops via map picker, configure bus details, and define ordered bus routes stored in Cloud Firestore.
- **Real-Time Passenger Status Monitoring**: Streams active passengers from Firestore and displays exit acknowledgments and missed-stop statuses.
- **Conductor Proximity & Missed-Stop Alerts**: Notifies the conductor (`awesome_notifications`) when the bus approaches a stop with alighting passengers or when a passenger misses their stop.
- **Light & Dark Theme Support**: Includes a theme toggle (`provider`) for comfortable day and night operation.

#### Screenshot

<p align="center">
  <img src="screenshots/conductor_app.jpeg" alt="Conductor App Screenshot" width="300" />
</p>

---

## How Both Applications Work Together

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                         CONDUCTOR APP                                   │
│  1. Configures route & stops in Cloud Firestore                         │
│  2. Generates ticket with destination coordinates in QR code            │
│  3. Prints physical ticket (optional) via Bluetooth thermal printer     │
└──────────────────────────────────┬──────────────────────────────────────┘
                                   │ QR Code Scan
                                   ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         PASSENGER APP                                   │
│  4. Scans QR code & displays Digital Ticket                             │
│  5. Starts low-battery background GPS tracking & live route map         │
│  6. Within 1 km of destination -> triggers repeating alerts every 30s   │
└────────────────────────┬───────────────────────────┬────────────────────┘
                         │ Passenger taps OK         │ No response / Missed
                         ▼                           ▼
           ┌──────────────────────────┐  ┌──────────────────────────────┐
           │ Stops alarms, ends trip, │  │ Missed-stop status synced to │
           │ updates Firestore status │  │ Cloud Firestore & Conductor  │
           └──────────────────────────┘  └──────────────────────────────┘
```

---

## Download the Applications

Pre-built Android APK releases are available on GitHub for quick installation and testing without building from source.

[![GitHub Release](https://img.shields.io/github/v/release/Sachin-Ananthakrishna/qr-transit-alert?style=for-the-badge&logo=github&label=Latest%20Release)](https://github.com/Sachin-Ananthakrishna/qr-transit-alert/releases/tag/v1.0.0)
[![Platform](https://img.shields.io/badge/Platform-Android%20APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Sachin-Ananthakrishna/qr-transit-alert/releases/tag/v1.0.0)

### 1. Passenger App (`v1.0.0`)
Scan QR tickets, view your digital ticket and live GPS route on OpenStreetMap, and receive repeating 30-second proximity alerts within 1 km of your destination stop.

[![Download Passenger App APK](https://img.shields.io/badge/Download-Passenger--App--v1.0.0.apk-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Sachin-Ananthakrishna/qr-transit-alert/releases/download/v1.0.0/Passenger-App-v1.0.0.apk)

### 2. Conductor App (`v1.0.0`)
Issue QR-encoded bus tickets, print receipts via Bluetooth thermal printers, manage routes and stops, and monitor real-time passenger exit and missed-stop alerts.

[![Download Conductor App APK](https://img.shields.io/badge/Download-Conductor--App--v1.0.0.apk-02569B?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Sachin-Ananthakrishna/qr-transit-alert/releases/download/v1.0.0/Conductor-App-v1.0.0.apk)

> **All Releases:** Browse release notes, previous builds, and future updates on the [GitHub Releases](https://github.com/Sachin-Ananthakrishna/qr-transit-alert/releases) page (current release: [`v1.0.0`](https://github.com/Sachin-Ananthakrishna/qr-transit-alert/releases/tag/v1.0.0)).

---

## Technology Stack

### Core & State Management
[![Flutter](https://img.shields.io/badge/Flutter-Cross--Platform-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%5E3.7.0-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev/)
[![Provider](https://img.shields.io/badge/State%20Management-Provider-7B1FA2?style=flat-square)](https://pub.dev/packages/provider)

### Backend & Cloud Services
[![Firebase Core](https://img.shields.io/badge/Firebase-Core-FFCA28?style=flat-square&logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Cloud Firestore](https://img.shields.io/badge/Cloud%20Firestore-Real--Time%20DB-FF9100?style=flat-square&logo=firebase&logoColor=white)](https://firebase.google.com/docs/firestore)
[![Firebase Realtime Database](https://img.shields.io/badge/Firebase-Realtime%20DB-FFA000?style=flat-square&logo=firebase&logoColor=white)](https://firebase.google.com/docs/database)

### Maps, Location & Routing
[![OpenStreetMap](https://img.shields.io/badge/Maps-OpenStreetMap%20(flutter__map)-7EBC6F?style=flat-square&logo=openstreetmap&logoColor=white)](https://www.openstreetmap.org/)
[![Geolocator](https://img.shields.io/badge/GPS-Geolocator-4285F4?style=flat-square&logo=googlemaps&logoColor=white)](https://pub.dev/packages/geolocator)
[![LatLong2](https://img.shields.io/badge/Geo-LatLong2-2E7D32?style=flat-square)](https://pub.dev/packages/latlong2)
[![OSRM](https://img.shields.io/badge/Routing-OSRM%20%2F%20Polyline-00897B?style=flat-square)](https://project-osrm.org/)

### QR Code, Printing & Notifications
[![QR Flutter](https://img.shields.io/badge/QR%20Generator-qr__flutter-000000?style=flat-square&logo=qrcode&logoColor=white)](https://pub.dev/packages/qr_flutter)
[![Mobile Scanner](https://img.shields.io/badge/QR%20Scanner-mobile__scanner-1565C0?style=flat-square)](https://pub.dev/packages/mobile_scanner)
[![Bluetooth Thermal Printer](https://img.shields.io/badge/Hardware-Blue%20Thermal%20Printer-0082FC?style=flat-square&logo=bluetooth&logoColor=white)](https://pub.dev/packages/blue_thermal_printer)
[![Awesome Notifications](https://img.shields.io/badge/Alerts-Awesome%20Notifications-E53935?style=flat-square)](https://pub.dev/packages/awesome_notifications)
[![Foreground Task](https://img.shields.io/badge/Background-Flutter%20Foreground%20Task-546E7A?style=flat-square)](https://pub.dev/packages/flutter_foreground_task)

---

## Project Folder Structure

```text
qr-transit-alert/
├── conductor_app/                  # Conductor Flutter application
│   ├── android/                    # Android platform configuration
│   ├── assets/                     # App icons and static assets
│   ├── ios/                        # iOS platform configuration
│   ├── lib/
│   │   ├── models/                 # Passenger and Stop data models
│   │   ├── screens/                # Home, Ticket, Printer, Passenger, Stop & Route screens
│   │   ├── services/               # Firebase, Bluetooth, Location, Notification & Theme services
│   │   ├── widgets/                # Reusable UI widgets (ticket display, calculator, tiles)
│   │   └── main.dart               # Conductor app entry point
│   └── pubspec.yaml                # Conductor app dependencies
│
├── passenger_app/                  # Passenger Flutter application
│   ├── android/                    # Android platform configuration
│   ├── assets/                     # App icons and static assets
│   ├── ios/                        # iOS platform configuration
│   ├── lib/
│   │   ├── data/                   # Local storage helper (SharedPreferences)
│   │   ├── models/                 # Ticket, Passenger, Stop & History models
│   │   ├── screens/                # Home, QR Scanner, Profile, Digital Ticket & Developer screens
│   │   ├── services/               # Firebase, Foreground GPS, Location, Notification & Route services
│   │   ├── utils/                  # Distance calculator, constants & theme provider
│   │   ├── widgets/                # Map view, profile form & ticket display widgets
│   │   └── main.dart               # Passenger app entry point
│   └── pubspec.yaml                # Passenger app dependencies
│
├── screenshots/                    # Application screenshots
│   ├── conductor_app.jpeg          # Conductor App home & live map view
│   └── passenger_app.jpeg          # Passenger App alert & digital ticket view
│
├── .gitignore                      # Root Git ignore rules
└── README.md                       # Project documentation
```

---

## Setup & Running Instructions

Both applications are independent Flutter projects and can be built and run separately.

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.7.0`)
- Android Studio / VS Code with Flutter & Dart plugins
- A Firebase project with **Cloud Firestore** enabled
- Android device or emulator (physical devices recommended for GPS, camera QR scanning, and Bluetooth thermal printing)

### Firebase Configuration
For security, Firebase credential files (`google-services.json`, `GoogleService-Info.plist`) are excluded from version control. Before building either app:
1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Register two Android apps matching the application IDs in `android/app/build.gradle.kts`:
   - **Conductor App**: `com.mite.ticket_track`
   - **Passenger App**: `com.mite.deep_sleep`
3. Download each `google-services.json` and place them in:
   - `conductor_app/android/app/google-services.json`
   - `passenger_app/android/app/google-services.json`

### Running the Conductor App
```bash
cd conductor_app
flutter pub get
flutter run
```

### Running the Passenger App
```bash
cd passenger_app
flutter pub get
flutter run
```

---

## Research Publication

This project is part of the published research work:

> **Title:** Personalized Destination Tracking and Alerting Using QR Ticketing and GPS for Public Transport  
> **Publication:** Indiana Journal of Multidisciplinary Research, Volume 6, Issue 4 (2026).  
> **DOI:** [https://doi.org/10.5281/zenodo.21623415](https://doi.org/10.5281/zenodo.21623415)

[![Zenodo DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.21623415-blue?style=for-the-badge&logo=zenodo&logoColor=white)](https://doi.org/10.5281/zenodo.21623415)

---

## Contributors

- **[Sachin Ananthakrishna](https://github.com/Sachin-Ananthakrishna)**
- **[Vighnesh](https://github.com/vighnesh1477)**
