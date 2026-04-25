# Focus Checklist — Floating Voice-Controlled Android App

A floating Android overlay app for voice-navigated trading checklists.
Say **"next"** to advance, **"back"** to go back. Works over any other app.

---

## Project Structure

```
focus_checklist/
├── lib/
│   ├── main.dart            ← Launcher screen + permission handling
│   ├── overlay_entry.dart   ← The floating card UI + voice logic
│   └── checklist_data.dart  ← 5 categories, 20 tasks
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/.../MainActivity.kt
├── pubspec.yaml
└── codemagic.yaml
```

---

## How to Deploy (No Android Studio Needed)

### Step 1 — Push to GitHub
1. Create a new GitHub repository (can be private)
2. Upload all these files maintaining the folder structure
3. Commit and push

### Step 2 — Connect to Codemagic
1. Go to https://codemagic.io and sign up (free)
2. Click **"Add application"** → choose **GitHub** → select your repo
3. Codemagic detects the `codemagic.yaml` automatically
4. Open the `codemagic.yaml` in the repo and update your email address
5. Click **"Start new build"**

### Step 3 — Download your APK
1. Build takes ~5–10 minutes
2. When done, Codemagic emails you the APK download link
3. Download `app-arm64-v8a-release.apk` (for modern Android phones)

### Step 4 — Install on your phone
1. On your Android phone: **Settings → Security → Install unknown apps** → allow your browser
2. Open the downloaded APK file and install
3. Launch **Focus Checklist**
4. Grant **Microphone** permission
5. Grant **Display over other apps** permission (takes you to Android settings)
6. Tap **"Launch Floating Checklist"**
7. Say **"next"** or **"back"** to navigate!

---

## Voice Commands

| Say | Action |
|-----|--------|
| "next" | Go to next checklist item |
| "back" | Go to previous item |

The mic dot in the top-left of the overlay shows:
- 🟢 Green = actively listening
- 🔴 Red = mic paused (auto-restarts)

---

## Customising the Checklist

Edit `lib/checklist_data.dart`:

```dart
Category(
  id: 'premarket',
  label: 'Pre-Market',
  color: Color(0xFFFFA032),  // orange
  active: true,              // shown by default
  tasks: [
    'Check overnight news',
    'Review economic calendar',
    // add your own tasks here
  ],
),
```

Change `active: true` to include a category by default.
Add or remove items from the `tasks` list.

After editing, commit to GitHub → Codemagic rebuilds automatically.

---

## Permissions Required

| Permission | Why |
|-----------|-----|
| Microphone | Voice recognition ("next" / "back") |
| Display over other apps | Floating overlay window |
| Internet | Speech-to-text API |

---

## Built With
- Flutter (Dart)
- `flutter_overlay_window` — floating window over other apps
- `speech_to_text` — on-device + cloud voice recognition
- `permission_handler` — runtime permission requests
- Codemagic — cloud build & APK delivery
