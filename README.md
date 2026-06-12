# FinSphere Application

Welcome to the FinSphere monorepo. This repository contains both the Python-based backend and the Flutter-based mobile application.

Because this application relies on secure third-party services such as Google Cloud and Firebase, **you must configure your own API keys and environment variables** before running the application locally.

Please follow this setup guide sequentially.

## 📁 Repository Structure

```text
FINSPHERE/
├── finsphere_backend/    # Python API Backend
│   ├── app/              # Core application logic
│   ├── pyproject.toml    # Python dependencies
│   └── main.py           # Entry point
└── finsphere_mobile/     # Flutter App Frontend
    ├── android/          # Native Android configuration
    ├── lib/              # Core Dart/Flutter code
    └── pubspec.yaml      # Flutter dependencies
```

---

## 🛠️ Prerequisites

Before starting, ensure you have the following installed on your machine:

* **Python 3.10+**
* **Flutter SDK** version 3.19+ recommended
* **Android Studio** with Android API SDK 36 installed via SDK Manager
* **Node.js & npm** required for the Firebase CLI

---

## Phase 1: Google Cloud Setup: Maps API

The mobile application uses Google Maps, which requires a restricted API key.

1. Go to the [Google Cloud Console](https://console.cloud.google.com/).

2. Create a new project named **FinSphere**.

3. Navigate to **APIs & Services > Library** and enable **Maps SDK for Android**.

4. Navigate to **Credentials** and click **Create Credentials > API Key**.

5. Restrict your key:

   * Under **Application restrictions**, select **Android apps**.

   * Add your package name:

     ```text
     com.example.finsphere_mobile
     ```

     Verify this in:

     ```text
     finsphere_mobile/android/app/build.gradle
     ```

   * Generate your SHA-1 fingerprint by navigating to the Android folder:

     ```bash
     cd finsphere_mobile/android
     ./gradlew signingReport
     ```

   * Copy the `SHA1` value and paste it into the Google Cloud Console.

6. Copy the generated API key.

7. Open:

   ```text
   finsphere_mobile/android/app/src/main/AndroidManifest.xml
   ```

   Then insert your key:

   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="PASTE_YOUR_API_KEY_HERE" />
   ```

---

## Phase 2: Firebase Setup: Authentication & Database

The application relies on Firebase for user authentication and Firestore for data storage.

1. Go to the [Firebase Console](https://console.firebase.google.com/).

2. Click **Add Project** and select the **FinSphere** Google Cloud project you created in Phase 1.

3. On the left menu, navigate to **Build > Authentication**.

4. Click **Get Started** and enable the **Email/Password** provider.

5. Navigate to **Build > Firestore Database**.

6. Click **Create Database** and start it in **Test Mode**.

7. Open your terminal and install the Firebase CLI tools:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```

8. Navigate to the mobile folder and configure Firebase:

   ```bash
   cd finsphere_mobile
   flutterfire configure
   ```

   Select your **FinSphere** project from the list.

   This will automatically generate the required file:

   ```text
   lib/firebase_options.dart
   ```

---

## Phase 3: Running the Backend

1. Open a new terminal and navigate to the backend directory:

   ```bash
   cd finsphere_backend
   ```

2. Create and activate a virtual environment:

   **Windows**

   ```bash
   python -m venv venv
   .\venv\Scripts\activate
   ```

   **Mac/Linux**

   ```bash
   python3 -m venv venv
   source venv/bin/activate
   ```

3. Install dependencies:

   If your backend uses `pyproject.toml`:

   ```bash
   pip install -e .
   ```

   If your backend has `requirements.txt` instead:

   ```bash
   pip install -r requirements.txt
   ```

4. Start the server:

   ```bash
   python app/main.py
   ```

   Or, if using Uvicorn directly:

   ```bash
   uvicorn app.main:app --reload
   ```

---

## Phase 4: Running the Mobile App

1. Open a new terminal and navigate to the mobile directory:

   ```bash
   cd finsphere_mobile
   ```

2. Fetch the latest dependencies and clean the build cache:

   ```bash
   flutter clean
   flutter pub get
   ```

3. Ensure an Android device is connected or an emulator is running.

4. Launch the app:

   ```bash
   flutter run
   ```
