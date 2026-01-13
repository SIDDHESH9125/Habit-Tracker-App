# 🔥 Habit Tracker App

A minimal, beautiful, and functional Habit Tracker built with **Flutter** and **Firebase**. Track your daily habits, maintain streaks, and sync your data across devices in real-time.

## 📲 Download the App (APK)

You don't need to build the code to try it! You can download the latest Android version directly from the **Releases** section of this repository.

**[👉 Click here to Download the Latest APK](https://github.com/SIDDHESH9125/Habit-Tracker-App)**

*(Or look for the `app-release.apk` file in the root folder if you uploaded it directly)*

### ⚙️ How to Install on Android
1. Download the `app-release.apk` file to your phone.
2. Tap the file to open it.
3. If prompted, allow **"Install from Unknown Sources"** (since this is a custom developer app).
4. Log in and start tracking!

---

## 🚀 Features

* **Authentication:** Secure Email/Password login & **Google Sign-In** integration.
* **Cloud Sync:** Real-time data storage using **Cloud Firestore**. Your habits are saved safe and sound.
* **Streak Counter:** Gamified experience! Tracks how many consecutive days you've completed a habit.
* **Progress Tracking:** Daily progress bar to show your completion percentage at a glance.
* **Gestures:** Swipe-to-delete functionality for easy management.
* **Smart Logic:** Automatically resets streaks if you miss a day.
* **Clean UI:** Modern interface with a deep purple theme, custom cards, and smooth animations.

## 📸 Screenshots

| Login Screen | Home Page | Streak Fire |
|:---:|:---:|:---:|
| <img src="assets/screenshots/login.png" width="200"> | <img src="assets/screenshots/home.png" width="200"> | <img src="assets/screenshots/streak.png" width="200"> |

## 🛠️ Tech Stack

* **Frontend:** Flutter (Dart)
* **Backend:** Firebase (Authentication, Firestore Database)
* **State Management:** `setState` & `StreamBuilder` for real-time updates.

## 💻 Setup for Developers

If you want to run the code yourself:

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/your-username/habit-tracker.git](https://github.com/your-username/habit-tracker.git)
    cd habit-tracker
    ```

2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Firebase Setup (Crucial):**
    * Create a project on [Firebase Console](https://console.firebase.google.com/).
    * Add an Android App and download `google-services.json`.
    * Place `google-services.json` in `android/app/`.
    * Enable **Authentication** (Email/Password & Google) and **Firestore Database**.

4.  **Run the App:**
    ```bash
    flutter run
    ```

## 🤝 Contributing

Contributions are welcome! If you have suggestions for new features (like Dark Mode or Charts), feel free to fork the repo and submit a pull request.

