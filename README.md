# SkillLoop

SkillLoop helps students find a peer who can teach a skill they want to learn. A Flutter student looking for Figma practice can find a designer who wants to build a mobile app, agree on an exchange and coordinate in chat.

**Web demo** · [Expected GitHub Pages address](https://abinayaselvi-k.github.io/SkillLoop/) · Deployment pending

## Why build it?

Requests in class chats quickly disappear. SkillLoop keeps offers and learning goals searchable, explains why two people match and ties feedback to a completed exchange.

## Features

- Register with email and password, reset a password and edit a profile with an optional gallery photo.
- Describe teaching skills, list learning interests and filter peers by name, skill, department or college.
- Compare both directions of a skill exchange. Matching uses normalised text and substring comparisons. Mutual matches receive a score bonus and ratings break ties.
- Send, accept, decline and complete requests. Coordinate through one-to-one conversations and in-app notifications.
- Leave one review per participant per completed exchange. Separate Cloud Functions maintain ratings and exchange totals.

## Screenshots

| Home | Explore | Chat | Profile |
| --- | --- | --- | --- |
| Recommendations pending | Filtered search pending | Sample conversation pending | Teaching skills pending |

Use demonstration accounts and hide personal details before publishing images.

## Architecture

Flutter widgets read Provider state. Authentication changes drive Firestore subscriptions. Services convert snapshots to Dart models and handle writes. Matching runs locally over the directory, so typing a search does not issue a new query for each character.

| Folder | Responsibility |
| --- | --- |
| lib/core and lib/screens | Theme, routes, shared widgets and the four main tabs |
| lib/models and lib/providers | Typed records, filters and live state |
| lib/services | Authentication, Firestore, Storage, matching and demo data |
| packages/skillloop_ui | Reusable section headers and status badges |
| functions | JavaScript triggers for profile totals |
| test | Matching, serialisation and splash widget tests |
| android and web | Platform entry points |
| .github/workflows | GitHub Pages build and deployment |

## Local setup

Use Flutter 3.38.1 with Dart 3.10.0, Chrome for web and an Android SDK for mobile.

```sh
git clone https://github.com/abinayaselvi-k/SkillLoop.git
cd SkillLoop
flutter doctor
flutter pub get
flutter analyze
flutter test
```

### Firebase

Use the same Firebase project for both platforms. Enable Email/Password in Authentication and create the default Firestore database. Review firestore.rules against the active rules before publishing. Profile uploads also need a Storage bucket and storage.rules. Deploying the frontend does not publish rules or functions. Check billing requirements before enabling backend services.

For a public demonstration, use a dedicated project with synthetic profiles. Signed-in users can read entire profile documents including emails, and the demo controls can write shared sample records. Do not use private student records for a public trial.

### Android

Use the Android registration for `com.example.skill_loop`. Put its matching google-services.json in android/app locally. Check that lib/firebase_options.dart refers to the same project. Keep local credentials out of Git.

```sh
flutter devices
flutter run -d <android-device-id>
```

### Web

In Firebase Project settings → General → Your apps, register a Web app or select the existing one. Copy the six values from its SDK configuration into an ignored file named `firebase.web.json` at the project root. Replace each empty string with the corresponding value, keeping the sender ID as text.

```json
{
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_MESSAGING_SENDER_ID": "",
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_AUTH_DOMAIN": "",
  "FIREBASE_STORAGE_BUCKET": ""
}
```

The fields correspond to apiKey, appId, messagingSenderId, projectId, authDomain and storageBucket. Use the Web app ID containing `:web:`. Under Authentication → Settings → Authorized domains, add `abinayaselvi-k.github.io` and `localhost` if absent. Keep the Firebase authDomain from the SDK configuration.

```sh
flutter run -d chrome --dart-define-from-file=firebase.web.json
flutter build web --release --base-href /SkillLoop/ --dart-define-from-file=firebase.web.json
```

Without web settings the app can compile and show Welcome, but Firebase sign-in will be unavailable. Browser bundles expose client configuration. Never include service account keys, private tokens or passwords. Access control depends on backend rules.

## GitHub Pages

1. In repository Settings → Secrets and variables → Actions, create a repository secret named `FIREBASE_WEB_JSON` containing the entire populated JSON object.
2. In Settings → Pages → Build and deployment, select **GitHub Actions** as the source.
3. Push to main or run **Publish SkillLoop** manually on main. The workflow checks dependencies, analysis, tests and the web configuration for `skill-loop-95ba4`. If using a different Firebase project, update the project check in pages.yml.
4. The build job uploads build/web. Only the deploy job receives Pages write and identity token permissions. The repository path is case sensitive. Keep the trailing slash.
5. After deployment, open the environment URL in a private window. Verify sign-in, refresh, search with two accounts, photo upload, chat and sign-out. Check a narrow window and a wide desktop. Verify both participants’ totals after a new exchange if the functions are deployed.

## Future improvements

Separate public profile fields from private account data, restrict demo administration, paginate discovery, and add browser integration tests for two-account exchanges.

## Firebase Functions: profile totals

Profile reputation fields are server-managed, so one student cannot forge another
student's rating or exchange count. From the project root, install and deploy
the included functions:

```powershell
cd functions
npm install
cd ..
firebase deploy --only functions --project skill-loop-95ba4
```

Cloud Functions deployment requires Firebase's Blaze billing plan. Set a budget
alert before deploying; this project does not deploy functions automatically.

`updateProfileRating` runs only when a review document is created. It updates
the reviewee's average rating and review count. `incrementCompletedExchangeCounts`
runs only when an exchange request changes to `completed`, then increments both
participants' completed-exchange totals once.
