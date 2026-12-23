# Orvana — Flutter E-Commerce Application

A full-stack mobile and web e-commerce application built with **Flutter**, **Provider**, **Firebase (Authentication & Cloud Firestore)**, and **Paymob** payment integration (Test Mode ready for production keys).

> **Academic Project:** Professional Training in Mobile Apps — Final Project Submission

---

## Features

### Customer
- **Real Authentication:** Email/Password, Google Sign-In (Android & Web via popup), and Apple Sign-In powered by Firebase Auth.
- **Product Browsing:** Home screen with Flash Deals, Best Sellers, New Arrivals, Categories, and Search/Filter.
- **Shopping Cart & Coupons:** Add/remove items, adjust quantities, free shipping calculation (orders ≥ 1000 EGP), and coupon code support (`WELCOME50` for 50 EGP off orders ≥ 500 EGP).
- **Checkout & Payments:** Cash on Delivery (COD) and Card Payment via **Paymob** (`isTestMode` toggle ready for live API keys).
- **Order Tracking:** Real-time order creation and status updates synced via Cloud Firestore.

### Admin Dashboard
- **Admin Login:** Dedicated admin role access (`admin@orvana.com`).
- **Product Management:** Add and delete products with instant real-time updates across all customer devices.
- **Order Management:** View incoming customer orders in real time and update order statuses (`قيد التجهيز`, `تم الشحن`, `تم التوصيل`).

---

## Tech Stack & Packages

- **Framework:** Flutter (Material 3)
- **State Management:** `provider`
- **Backend & Database:**
  - `firebase_core`
  - `firebase_auth`
  - `cloud_firestore`
- **Authentication Providers:**
  - `google_sign_in` (v7.x on Mobile, Firebase `signInWithPopup` on Web)
  - `sign_in_with_apple`
  - `crypto`
- **Networking & Storage:**
  - `http` (Paymob REST API integration)
  - `shared_preferences` (Offline fallback & local session cache)

---

## Project Structure

```text
lib/
├── core/
│   ├── constants/       # App-wide constants (currency, strings)
│   ├── routes/          # Named routes (AppRoutes)
│   ├── theme/           # Colors and theming (AppColors)
│   └── utils/           # Form validators
├── data/                # Initial seed data (MockData)
├── models/              # Data models (User, Product, Category, CartItem, Order)
├── providers/           # State management (Auth, Product, Cart, Order, Theme, etc.)
├── screens/             # UI screens (Login, Home, Checkout, CardPaymentSheet, AdminDashboard, etc.)
├── services/            # External API services (PaymobService)
└── widgets/             # Reusable UI components
