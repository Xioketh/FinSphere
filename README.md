```
# FinSphere Application

Welcome to the FinSphere monorepo. This repository contains both the Python-based backend and the Flutter-based mobile application.

Because this application relies on secure third-party services (Google Cloud and Firebase), **you must configure your own API keys and environment variables** before running the application locally. Please follow this setup guide sequentially.

## 📁 Repository Structure
```text
FINSPHERE/
├── finsphere_backend/    # Python API (Backend)
│   ├── app/              # Core application logic
│   ├── requirements.txt  # Python dependencies
│   └── main.py           # Entry point
└── finsphere_mobile/     # Flutter App (Frontend)
    ├── android/          # Native Android configuration
    ├── lib/              # Core Dart/Flutter code
    └── pubspec.yaml      # Flutter dependencies

```

---

## 🛠️ Prerequisites

Before starting, ensure you have the following installed on your machine:

* **Python 3.10+**
* **Flutter SDK** (Version 3.19+ recommended)
* **Android Studio** (Ensure Android API SDK 36 is installed via the SDK Manager)
* **Node.js & npm** (Required for the Firebase CLI)

---

## Phase 1: Google Cloud Setup (Maps API)

The mobile application uses Google Maps, which requires a restricted API key.

1. Go to the [Google Cloud Console](https://console.cloud.google.com/).
2. Create a new project named **FinSphere**.
3. Navigate to **APIs & Services > Library** and enable the **Maps SDK for Android**.
4. Navigate to **Credentials** and click **Create Credentials > API Key**.
5. **Restrict your key:**
* Under Application restrictions, select **Android apps**.
* Add your package name: `com.example.finsphere_mobile` (verify this in `android/app/build.gradle`).
* Generate your SHA-1 Fingerprint by navigating to `finsphere_mobile/android` in your terminal and running `./gradlew signingReport`. Paste the `SHA1` output into the Google Cloud Console.


6. Copy the generated API Key.
7. Open `finsphere_mobile/android/app/src/main/AndroidManifest.xml` and insert your key:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="PASTE_YOUR_API_KEY_HERE"/>

```



---

## Phase 2: Firebase Setup (Authentication & Database)

The application relies on Firebase for user authentication and Firestore for data storage.

1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add Project** and select the "FinSphere" Google Cloud project you created in Phase 1.
3. On the left menu, navigate to **Build > Authentication**, click **Get Started**, and enable the **Email/Password** provider.
4. Navigate to **Build > Firestore Database**, click **Create Database**, and start it in **Test Mode**.
5. Open your terminal and install the Firebase CLI tools:
```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli

```


6. Navigate to the mobile folder and configure the project:
```bash
cd finsphere_mobile
flutterfire configure

```


*(Select your FinSphere project from the list. This will automatically generate the required `lib/firebase_options.dart` file).*

---

## Phase 3: Running the Backend

1. Open a new terminal and navigate to the backend directory:
```bash
cd finsphere_backend

```


2. Create and activate a virtual environment:
```bash
# Windows
python -m venv venv
.\venv\Scripts\activate

# Mac/Linux
python3 -m venv venv
source venv/bin/activate

```


3. Install dependencies:
```bash
pip install -r requirements.txt

```


4. Start the server:
```bash
python app/main.py
# OR if using uvicorn directly:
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



```

```