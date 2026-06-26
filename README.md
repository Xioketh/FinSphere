# FinSphere Application

Welcome to the FinSphere monorepo. This repository contains both the Python-based backend and the Flutter-based mobile application.

Because this application relies on secure third-party services such as Google Cloud and Firebase, **you must configure your own API keys and environment variables** before running the application locally. Please follow this setup guide sequentially.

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
````

---

## 🛠️ Prerequisites

Before starting, ensure you have the following installed on your machine:

* **Python 3.10+**
* **Flutter SDK** version 3.19+ recommended
* **Android Studio** with Android API SDK 36 installed via SDK Manager
* **Node.js & npm** required for the Firebase CLI

---

## Phase 1: Google Cloud Setup

The mobile application uses Google Maps, which requires a restricted API key.

1. Go to the [Google Cloud Console](https://console.cloud.google.com/).

2. Create a new project named **FinSphere**.

3. Navigate to **APIs & Services > Library** and enable the following APIs:
   * **Maps SDK for Android**
   * **Places API (New)**

4. Navigate to **Credentials** and click **Create Credentials > API Key**. Name the key **Maps platform API Key**.

5. Restrict your key:

   * Under **Application restrictions**, select **Android apps**. (Note: if the app map screen is not loading, you can try setting this to **None**).

   * Add the package name:

     ```text
     com.example.finsphere_mobile
     ```

   * Verify the package name in:

     ```text
     finsphere_mobile/android/app/build.gradle.kts
     ```

   * Under **API restrictions**, choose **Restrict key** and select **Identity Toolkit API**, **Maps SDK for Android**, **Places API**, and **Places API (New)** from the dropdown. Save your changes.

6. Generate your SHA fingerprints:

   Open your terminal and navigate to the Android folder:

   ```bash
   cd finsphere_mobile/android
   ./gradlew signingReport
   ```

   Copy the `SHA1` and `SHA-256` values from the output. Paste the `SHA1` into the Google Cloud Console.

7. Copy your generated API key from the Google Cloud Console.

8. Inject your key locally:

   Because API keys are secure, they are not tracked in Git. Create a local properties file to hold your key.

   Navigate to:

   ```text
   finsphere_mobile/android/
   ```

   Create a file named:

   ```text
   local.properties
   ```

   Update your `local.properties` file to include your API key at the bottom. The file should look something like this:

   ```properties
   sdk.dir=E:\\ASDK
   flutter.sdk=D:\\src\\flutter\\flutter
   flutter.buildMode=debug
   flutter.versionName=1.0.0
   flutter.versionCode=1
   MAPS_API_KEY=PASTE_YOUR_API_KEY_HERE
   ```

   **Note:** Paths like `sdk.dir` and `flutter.sdk` will vary based on your system setup. Never commit this file to version control.

---

## Phase 2: Firebase Setup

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

9. In the Firebase Console, go to **Project Settings** (gear icon) > **General**.

10. Scroll down to **Your apps**, select your Android app, and under **SHA certificate fingerprints**, click **Add fingerprint**. Paste both the `SHA1` and `SHA-256` values you generated in Phase 1.

11. Verify that the `google-services.json` file was correctly added to the relevant path:

    ```text
    finsphere_mobile/android/app/google-services.json
    ```
    *(If it's missing, you can manually download it from your Android app settings in the Firebase Console and place it there).*

---

## Phase 3: Running the Backend

1. Open a new terminal and navigate to the backend directory:

   ```bash
   cd finsphere_backend
   ```

2. Create and activate a virtual environment.

   Windows:

   ```bash
   python -m venv venv
   .\venv\Scripts\activate
   ```

   Mac/Linux:

   ```bash
   python3 -m venv venv
   source venv/bin/activate
   ```

3. Install dependencies.

   ```bash
   pip install -r requirements.txt
   ```

4. Start the server:

   ```bash
   uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
   ```

### Database Seeding

To populate the Firestore database with initial data (like comparisons and articles):

1. In your Firebase Console, navigate to **Project Settings** (gear icon) > **Service accounts**.
2. Click **Generate new private key**, then download the `.json` file.
3. Save it in the root of the backend folder (`finsphere_backend/`) and rename it to `serviceAccountKey.json`.
4. With your virtual environment active, run the seed scripts:

   ```bash
   python seeds/seed_comparisons.py
   python seeds/seed_articles.py
   ```

---

## Phase 3.5: Linking the Frontend & Backend (USB Physical Devices Only)
If you are testing the application on a physical Android device plugged in via USB, the phone cannot natively see the `localhost` server running on your computer. You must create a bridge.

1. Ensure your Android device is plugged in and **USB Debugging** is enabled and authorized.
2. Open a terminal and run the following command to tunnel the ports:
   ```bash
   adb reverse tcp:8000 tcp:8000
   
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
