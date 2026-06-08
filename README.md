# ShopSphere - Product Catalog Application

## Overview

ShopSphere is a Flutter-based Product Catalog Application developed as part of a Flutter Developer Technical Assignment.

The application fetches product data from a public REST API and provides features such as product browsing, search, favorites management, cart management, local caching, offline support, and background synchronization.

---

## Tech Stack

* Flutter
* GetX
* Hive
* Dio
* GetIt
* MVC Architecture
* Repository Pattern
* Material 3

---

## Features

### Product Management

* Product Listing
* Product Details
* Product Search
* Pagination
* Pull To Refresh

### Favorites

* Add to Favorites
* Remove from Favorites
* Persistent Storage using Hive

### Cart

* Add to Cart
* Remove from Cart
* Quantity Management
* Persistent Storage using Hive

### Offline Support

* Local Product Caching
* Offline Product Viewing
* Automatic Cache Loading

### User Experience

* Splash Screen
* Login Screen
* Responsive UI
* Empty States
* Loading States
* Error Handling

---

# Setup Instructions

## Prerequisites

* Flutter SDK (Latest Stable)
* Android Studio or VS Code
* Git

## Installation

Clone the repository:

```bash
git clone <repository-url>
```

Navigate to project directory:

```bash
cd shopsphere-app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

---

# Architecture Overview

The application follows MVC (Model-View-Controller) architecture combined with Repository Pattern.

## Project Structure

```text
lib/

├── core/
│
├── features/
│   ├── model/
│   ├── repository/
│   ├── controller/
│   ├── views/
│   └── datasource/
│
├── routes/
│
└── main.dart
```

### Layer Responsibilities

#### Model

Represents application data structures.

#### View

Responsible for UI rendering and user interactions.

#### Controller

Handles business logic and state updates using GetX.

#### Repository

Acts as an abstraction layer between data sources and controllers.

#### Data Sources

Remote and local data handling.

---

# State Management Explanation

The application uses GetX for state management.

### Why GetX?

* Lightweight
* Reactive programming support
* Easy dependency injection
* High performance
* Minimal boilerplate code

### Usage

Controllers manage:

* Product State
* Favorites State
* Cart State
* Loading State
* Error State

Reactive variables (Rx) automatically update the UI whenever data changes.

---

# Offline Sync Strategy

The application uses Hive as the local storage solution.

## Cache Strategy

1. Products are fetched from the API.
2. Products are stored locally in Hive.
3. Cached products are loaded immediately when the application starts.
4. If internet is unavailable, cached products are displayed.

## Background Refresh

1. Load cached products first.
2. Fetch latest products from API in the background.
3. Compare cached and fresh data.
4. Update UI only if changes are detected.

## Favorites & Cart Persistence

Favorites and Cart items are stored locally using Hive and remain available after application restart.

---

# API Used

DummyJSON Products API

https://dummyjson.com/products

---


