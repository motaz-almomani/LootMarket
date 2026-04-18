# 🎮 LootMarket

**LootMarket** is a comprehensive e-commerce mobile application tailored for gamers. It allows users to buy and sell game accounts, gift cards, and various gaming-related digital and physical products in a secure and seamless environment.

---

## ✨ Key Features

*   **🛒 Marketplace Explorer**: Browse thousands of offers across various categories (Accounts, Gift Cards, Services).
*   **🔍 Smart Search & Filtering**: Advanced search functionality with category-based filtering for quick access.
*   **💬 Trade Room (Real-time Chat)**: A dedicated trading room for each order to facilitate direct communication between buyers and sellers.
*   **🔐 Secure Authentication**: Real-world login and registration.
*   **📈 Performance Insights**: Monitor app performance and user behavior.

---

## 🛠 Tech Stack

*   **Frontend**: Flutter (Dart)
*   **State Management**: Bloc / Cubit
*   **Backend Services**: Custom API (Dio & WebSocket)
*   **Dependency Injection**: GetIt
*   **Networking**: Dio & WebSocket
*   **Localization**: Flutter Intl (ARB files)
*   **UI/UX**: Custom Dark Theme (Modern Gaming Aesthetic)

---

## 🚀 Getting Started

1.  **Clone the Repository**:
    ```bash
    git clone https://github.com/yourusername/LootMarket.git
    cd LootMarket
    ```

2.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Generate Localization & Icons**:
    ```bash
    flutter gen-l10n
    flutter pub run flutter_launcher_icons
    ```

4.  **Run the App**:
    ```bash
    flutter run
    ```

---

## 📂 Project Structure

```text
lib/
├── core/           # Core utilities (Colors, Themes, Errors)
├── data/           # Data layer (Repositories, Data Sources)
├── domain/         # Domain layer (Entities, Use Cases)
├── l10n/           # Localization files (Ar, En)
├── presentation/   # UI layer (Blocs, Pages, Widgets)
└── main.dart       # App entry point
```

---

## 📝 Contribution
Contributions are always welcome! If you have any suggestions to improve the app, feel free to open an **Issue** or submit a **Pull Request**.

---

## 📄 License
This project is licensed under the MIT License.
