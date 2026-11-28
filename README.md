# BASIKA -- The Fashion House

## Project Overview

**BASIKA -- The Fashion House** is a luxury fashion e-commerce
application designed to deliver a modern, elegant, and user-friendly
shopping experience. The app combines a premium black, cream, and gold
visual identity with customer shopping features and a dedicated admin
panel.

The project uses a modular Flutter architecture and Firebase services
for authentication, cloud data, and notifications.

## Key Features

### Customer Application

- **Authentication:** Customer sign-up, login, email verification, and
  forgot-password flows using Firebase Authentication.
- **Onboarding:** Elegant introductory screens for new users.
- **Home & Discovery:** Personalized greeting, promotional banners,
  featured products, and product discovery.
- **Categories:** Dynamic product categories loaded from Cloud
  Firestore.
- **Product Catalogue:** Browse products with images, prices,
  discounts, and availability information.
- **Product Details:** View product information, pricing, stock
  status, and product images.
- **Search:** Search and discover products.
- **Wishlist:** Add and remove favourite products.
- **Shopping Cart:** Add products, update quantities, remove items,
  and view price summaries.
- **Checkout:** Manage delivery information, validate stock, calculate
  totals, and place orders.
- **Order Confirmation:** View order confirmation details, including
  order ID and total amount.
- **My Orders:** Review previous orders and order information.
- **Profile Management:** Manage personal information and profile
  images.
- **Address Management:** Save and manage delivery addresses.
- **Notifications:** View notifications, unread indicators, and mark
  notifications as read.
- **Push Notifications:** Firebase Cloud Messaging integration.
- **Responsive Interface:** Adaptive mobile layouts and helpful empty
  states.

### Admin Panel

- Admin authentication screens.
- Admin dashboard and overview.
- Product management.
- Category management.
- Order management and order views.
- Admin sidebar/navigation.
- Admin notification services.

## Technology Stack

---

Technology Purpose

---

Flutter Cross-platform application
development

Dart Primary programming language

Firebase Authentication Customer and admin authentication

Cloud Firestore Cloud database for products,
categories, users, carts,
wishlists, orders, and
notifications

Firebase Cloud Messaging Push notification delivery

Provider Theme state management

SharedPreferences Persistent theme preferences

Cloudinary Product image hosting

Cached Network Image Network image loading and caching

Material UI Application interface components

---

## Theme System

BASIKA supports three theme modes:

- **Light Theme:** Elegant cream, white, and gold palette.
- **Dark Theme:** Premium black and champagne-gold palette.
- **System Default:** Follows the device's appearance setting.

Theme preferences are stored using SharedPreferences. Centralized
styling helps maintain a consistent appearance throughout the
application.

## Project Structure

The main application code is organized under `lib/`:

```text
lib/
├── admin/
│   ├── auth/
│   ├── services/
│   └── widgets/
├── customer/
│   ├── auth/
│   ├── bottombar/
│   ├── home/
│   ├── onboarding/
│   ├── order/
│   ├── screens/
│   └── services/
├── basika_luxury_background.dart
├── firebase_options.dart
└── main.dart

assets/
android/
docs/
├── BASIKA.pdf
└── BASIKA_The_Fashion_House_Documentation.pdf

pubspec.yaml
pubspec.lock
README.md
```

The structure above highlights the main folders and files; the
repository contains the complete tracked source structure.

## Firebase & Backend Integration

- Firebase Authentication manages account registration and login.
- Cloud Firestore stores application data such as products,
  categories, user information, cart items, wishlists, orders, and
  notification records.
- Firebase Cloud Messaging supports push notifications.
- Cloudinary is used for product image hosting.
- Cached Network Image improves remote image loading through caching.

> **Configuration note:** To run the application, configure your own
> Firebase project and provide the required platform configuration.
> Never commit service-account private keys, `.env` secrets, or other
> private credentials. Configure Firestore Security Rules and restrict
> API keys appropriately.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Visual Studio Code or Android Studio
- Android Emulator or a physical Android device
- A configured Firebase project

## Documentation

Detailed project documentation is available in the [`docs/`](docs/)
folder:

- [BASIKA Project PDF](docs/BASIKA.pdf)
- [BASIKA -- The Fashion House
  Documentation](docs/BASIKA_The_Fashion_House_Documentation.pdf)

## Screenshots

Add application screenshots in a folder such as `screenshots/`, then
link them here. For example:

```markdown
![BASIKA Home Screen](screenshots/home-screen.png)
```

## Developer

**Bhoomika Shingala**\
Flutter Developer\
GitHub: [@bhoomikashingala](https://github.com/bhoomikashingala)

## License

This repository is presented as a developer portfolio and project
showcase. No open-source license is currently specified. Contact the
repository owner before reusing or distributing the project.

## 🚀 App Download & Live Admin Panel

### 📱 Customer Application (APK)

Download and install the BASIKA Android application.

[Download BASIKA APK](https://drive.google.com/drive/folders/1139Y1SvkUKJJfiHVtbsyA1t6tcEK40Tt?usp=sharing)

### 💻 Admin Panel (Live Website)

Access the BASIKA Admin Panel through the live website.

[Open BASIKA Admin Panel] : Hosting URL: https://cupful-canvas-firebase.web.app
