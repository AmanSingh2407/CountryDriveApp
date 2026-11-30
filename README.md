# CountryDrive Mobile App (Flutter)

A production-grade, dual-panel mobile application for **CountryDrive** — India's premier self-drive vehicle rental marketplace (cars, SUVs, motorcycles, and scooters). Ported directly from the CountryDrive React web ecosystem (Customer Portal + Host Partner Portal) connecting to a unified backend.

---

## 📱 Dual-Panel Architecture (Zero Admin Panel)

This single mobile app contains exactly **TWO** dedicated panels with seamless 1-tap workspace switching and persistent user preferences:

```
┌────────────────────────────────────────────────────────┐
│               CountryDrive Mobile Engine               │
│                                                        │
│  ┌─────────────────────────┐  ┌─────────────────────┐  │
│  │ 1. USER PANEL           │  │ 2. VENDOR PANEL     │  │
│  │    (Customer Renter)    │  │    (Host Owner)     │  │
│  └─────────────────────────┘  └─────────────────────┘  │
│               ▲                         ▲              │
│               └────────┬────────────────┘              │
│                        │                               │
│              [AppPanelProvider Switch]                 │
└────────────────────────────────────────────────────────┘
```

### 1. USER PANEL (Customer Mode)
- **Vehicle Catalog & Instant Discovery**:
  - Filter by Vehicle Type: `All`, `Cars (4W)`, `Two-Wheelers (2W)`.
  - Category Pills: `Hatchback`, `Sedan`, `SUV / 4x4`, `Motorcycle`, `Scooter`.
  - Fuel Filters: `Petrol`, `Diesel`, `Electric (EV)`, `Hybrid`.
  - Sort by: Nearest Hub GPS Distance, Hourly Price (Low/High), Host Rating.
- **Vehicle Dossier & Dynamic Pricing**:
  - Full specifications, included KM per hour, extra KM charges, refundable security deposit hold.
  - Interactive Date & Time Range Pickers with real-time rental duration computation.
  - Rental Mode Selector: `Self-Drive` vs `With-Driver`.
  - Live Fare Quote Breakdown matching server formulas:
    $$\text{Base Fare} = \text{Hours} \times \text{Rate}$$
    $$\text{Tax} = (\text{Base} + \text{Platform Fee ₹99}) \times 18\% \text{ GST}$$
    $$\text{Grand Total} = \text{Total Payable} + \text{Security Deposit Hold}$$
- **Instant Checkout & Razorpay Flow**:
  - Customer KYC Verification gate.
  - Coupon Code applicator (`COUNTRY10` for 10% off, `FIRSTDRIVE` for 15% off up to ₹250).
  - CountryDrive Wallet deduction toggle.
  - Simulated Razorpay Payment sheet supporting Google Pay, PhonePe, Paytm UPI, Debit/Credit Card, and Netbanking.
- **Trip Lifecycle Management**:
  - **Upcoming**: Generates unique Booking ID (e.g. `BK-94821`) and secret **4-digit Handover PIN** to share with the host at vehicle pickup.
  - **Active Trip Console**: Live telemetry, distance driven odometer tracker, fuel tank gauge %, 24x7 Emergency SOS roadside assistance.
  - **Completed & Inspection**: Review pre/post digital inspection logs, damage notes, and automated security deposit refund status.
- **Customer KYC & Wallet Hub**:
  - Driving License & Aadhaar verification with Digilocker/Selfie match.
  - Wallet balance top-up and instant 1-tap checkout.

---

### 2. VENDOR PANEL (Host / Vehicle Owner Mode)
- **High-Conversion Host Landing & Earnings Calculator**:
  - Clean hero render (`vendor-hero.png`) and 4-step workflow graphic (`Vendor-Process.png`).
  - Interactive Earnings Calculator:
    - Vehicle Type: `Car (4W)` vs `Two-Wheeler (2W)`.
    - Category: `SUV`, `Sedan`, `Hatchback`, `Motorcycle`, `Scooter`.
    - Single intuitive slider: **Days Available per Month** (4 to 30 days).
    - Big bold estimated host earnings (e.g. **₹36,000 / month** for SUV @ 15 days).
    - Solid orange CTA: *"Start Listing Your Vehicle"*.
- **Host Command Center**:
  - 4 Key Metrics: Active Fleet count, Live Trips on road, Month-to-date Net Earnings (80% share), Host Rating (★ 4.92 Superhost).
- **Fleet Management & Availability Blocking**:
  - Full vehicle inventory list with hourly & daily package rates.
  - 1-Tap toggle switch to make vehicles `Available` or `Blocked` from search instantly.
- **5-Step Add Vehicle Wizard**:
  1. Category & Basic Info (Make, Model, Variant, Year).
  2. Registration Number, Fuel Type & Transmission.
  3. Pickup City & Hub selection (Koramangala, Indiranagar, HSR, Whitefield).
  4. Pricing, Daily package rates, Extra KM rate & Security deposit.
  5. RC Document & Comprehensive Insurance attachment.
- **Digital Handover & Return Inspection Hub**:
  - **Handover**: Host inputs customer's secret 4-digit PIN, records starting odometer & fuel %, conducts 360° checklist (bumpers, body panels, windshield, interior, spare tyre/toolkit) and hands over keys.
  - **Return**: Final odometer, fuel check, damage severity assessment (None, Minor, Moderate, Major), and deposit release.
- **80/20 Commercial Split & Bank Settlements Hub**:
  - Live ledger of all completed rentals displaying Gross Rental, 20% CountryDrive fee, and 80% Host Net Payable.
  - Filter pills: `All Completed`, `Pending Payout`, `Disbursed`.
  - **Verified Receiving Bank Details Card**:
    - Account Number (with 1-click copy).
    - IFSC Code (with 1-click copy).
    - Bank Name & Beneficiary Name.
    - UPI ID (with 1-click copy).
    - **1-Click "Copy All Details for NEFT / IMPS"** utility for immediate netbanking paste.
    - 1-Click Payout Disbursal simulator with bank UTR transaction reference.

---

## 🎨 Brand Design Tokens

| Token | Hex Code | Purpose |
| --- | --- | --- |
| Primary Orange | `#FF7900` | Primary CTAs, active highlights, badges |
| Orange Dark | `#E86B00` | Button pressed & hover states |
| Soft Orange | `#FFF3E8` | Pill backgrounds, subtle badge fills |
| Dark Navy | `#102A43` | Headings, hero banners, dark contrast cards |
| Background Canvas | `#F7F9FC` | Clean neutral page canvas |
| Surface White | `#FFFFFF` | Card backgrounds, elevated components |
| Success Green | `#059669` | Earnings, verified status badges |
| Trust Blue | `#2563EB` | Customer safety & digital inspections |

---

## 📂 Project Directory Structure

```text
lib/
├── core/
│   ├── constants/
│   │   ├── app_assets.dart           # Official 3D icons, vehicle studio renders, banners
│   │   └── app_colors.dart           # CountryDrive color tokens
│   ├── theme/
│   │   └── app_theme.dart            # Material 3 typography, card & button themes
│   └── utils/
│       ├── currency_formatter.dart   # Indian Rupee formatting (₹)
│       └── date_formatter.dart       # Trip duration & date formatting
├── models/
│   ├── booking_model.dart            # Booking ticket, status, fare snapshot, 80/20 split
│   ├── host_earnings_model.dart      # Bank account, NEFT format text, settlements
│   ├── inspection_model.dart         # 360° checklist, odometer, fuel %, damage severity
│   ├── user_model.dart               # Customer profile, KYC status, wallet
│   └── vehicle_model.dart            # Fleet specifications, rates, hub location
├── panels/
│   ├── user_panel/                   # CUSTOMER PORTAL
│   │   ├── user_panel_root.dart      # Customer BottomNavBar scaffold
│   │   ├── user_home_screen.dart     # Hero banner, category browser, nearby hubs
│   │   ├── user_catalog_screen.dart  # Filterable vehicle marketplace
│   │   ├── user_vehicle_detail_screen.dart # Schedule picker, specs, fare quote
│   │   ├── user_checkout_screen.dart # Coupons, wallet, price summary
│   │   ├── user_booking_success_screen.dart # Handover PIN, directions
│   │   ├── user_trips_screen.dart    # Tabbed trips: Upcoming, Active, Completed
│   │   ├── user_trip_detail_screen.dart # Handover PIN, host contact, invoice
│   │   ├── user_live_trip_screen.dart # Real-time telemetry, SOS, end trip
│   │   ├── user_kyc_screen.dart      # Driving license & Aadhaar verification
│   │   └── user_profile_screen.dart  # Profile, wallet topup, switch to host
│   └── vendor_panel/                 # HOST PARTNER HUB
│       ├── vendor_panel_root.dart    # Host BottomNavBar scaffold
│       ├── vendor_landing_screen.dart # High-conversion landing & earnings calculator
│       ├── vendor_dashboard_screen.dart # Overview metrics & immediate queue
│       ├── vendor_fleet_screen.dart  # Fleet list & availability blocking toggle
│       ├── vendor_add_vehicle_wizard.dart # 5-step guided vehicle onboarding
│       ├── vendor_bookings_screen.dart # Request handling & inspection triggers
│       ├── vendor_inspection_screen.dart # Digital handover & return inspection
│       ├── vendor_settlements_screen.dart # 80/20 split ledger & bank copy utilities
│       └── vendor_profile_screen.dart # Host settings & switch to customer
├── providers/
│   ├── app_panel_provider.dart       # Global panel switcher (User <-> Vendor)
│   ├── auth_provider.dart            # Auth session, KYC submission, wallet
│   ├── booking_provider.dart         # Dynamic pricing engine & trip lifecycle
│   ├── vehicle_provider.dart         # Catalog filtering & host fleet actions
│   └── vendor_provider.dart          # Host calculator & bank settlements
├── services/
│   └── mock_data_service.dart        # Authentic vehicle fleet, bookings & settlements
├── widgets/
│   ├── app_brand_bar.dart            # Unified brand bar with 1-tap panel switcher
│   ├── fare_breakdown_sheet.dart     # Transparent itemized fare breakdown modal
│   ├── razorpay_simulation_sheet.dart# Razorpay checkout sheet (UPI, Card, Netbanking)
│   ├── status_badge.dart             # Status pills (Available, Active, Verified, etc.)
│   └── vehicle_card.dart             # Mobile vehicle card with rates and CTA
└── main.dart                         # MultiProvider setup & root switcher
```

---

## 🚀 Running the Application

### Prerequisites
- Flutter SDK `3.44.4` (or newer)
- Dart `3.12.2` (or newer)

### Run Tests
```bash
flutter test
```

### Run on Mobile / Emulator
```bash
flutter run
```
