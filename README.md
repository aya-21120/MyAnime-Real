#آية محمد عوض عبدالقادر
# Anime App 

A Flutter application that allows users to explore upcoming anime, search for anime, create accounts, and manage personal favorite lists.

The application uses the **Kitsu API** to retrieve anime data and **SharedPreferences** to manage local user accounts, login sessions, and favorites.

---

##  Project Features

- Browse upcoming anime.
- Search for anime by title.
- Paginated API requests.
- Pull to refresh.
- Loading indicators and error handling.
- Fallback values for missing or invalid API data.
- User registration and login.
- Remember logged-in users.
- Multiple accounts with separate favorite lists.
- Add and remove favorite anime.
- Favorites page with an empty state.
- Navigation using GoRouter.

---

##  Technologies Used

- Flutter
- Dart
- Dio
- Kitsu API
- SharedPreferences
- GoRouter
- REST API
- JSON

---

# Part A: API Integration

## A1. Anime Model

Created a null-safe `Anime` model to represent anime information retrieved from the API.

The model includes:

- `id`
- `name`
- `desc`
- `image`
- `rating`
- `episodeCount`

Fallback values are used when API data is missing or invalid:

- Missing title → `Unknown`
- Missing description → `No description`
- Missing rating → `N/A`
- Missing image → Image placeholder
- Missing episode count → `null`

The `episodeCount` field uses the `num` type to support numeric values.

## A2. API Error Handling

Created a separate `ApiException` class to handle API errors.

The application handles:

- No internet connection.
- Request timeout.
- Server errors.
- Not found errors.
- Unexpected API responses.

The application also extracts error details from the API response using:

`errors[0].detail`

Friendly error messages are displayed instead of allowing the application to crash.

## A3. Shared API Client

Created a shared `ApiClient` using Dio.

The client contains:

- Base URL: `https://kitsu.app/api/edge`
- Connection timeout.
- Receive timeout.
- Send timeout.
- JSON:API request headers.

This avoids repeating Dio configuration in different services.

## A4. Kitsu API Integration

Used the Kitsu API to retrieve anime information.

The request uses the required anime fields to reduce unnecessary data transfer.

The application retrieves:

- Canonical title.
- Description.
- Average rating.
- Poster image.
- Episode count.

Upcoming anime are retrieved using the API status filter.

## A5. Pagination, Search, and Refresh

Implemented pagination with **20 anime per page**.

Features include:

- Loading the next page when scrolling.
- Preventing duplicate requests.
- Checking `links.next` to determine whether more pages exist.
- Displaying a loading indicator at the bottom of the list.
- Showing a Retry option when loading another page fails.
- Pull-to-refresh to reload the first page.
- Searching using the API `filter[text]` parameter.
- Displaying a no-results message when `meta.count == 0`.
- Clearing the search to restore the upcoming anime list.

## A6. Release APK

Built the Android release APK using:

```bash
flutter build apk --release
```

**Generated APK location:**

```text
build/app/outputs/flutter-apk/app-release.apk
```

The generated APK size was approximately **48.4 MB**.

### Debug vs Release

| Debug Mode | Release Mode |
|---|---|
| Used during development | Used for final distribution |
| Includes debugging support | Optimized for performance |
| Larger development overhead | Reduced debugging overhead |
| Supports hot reload | Does not support hot reload |

### Build Issues and Solutions

During the release build process, some environment configuration issues were encountered.

The following steps were used to resolve them:

1. Corrected the `JAVA_HOME` environment variable to point to the Android Studio JBR directory:

   ```text
   C:\Program Files\Android\Android Studio\jbr
   ```

2. Stopped the Gradle daemon to resolve build-process issues.

3. Installed the required CMake version (3.22.1).

4. Resolved the Flutter engine version/build access issue and ran the release build again.

The release APK was generated successfully.

---
### Internet Permission

The INTERNET permission was missing from the main AndroidManifest.xml file.

The Debug build worked because the Flutter debug manifest
(android/app/src/debug/AndroidManifest.xml) already included
the INTERNET permission.

However, the main AndroidManifest.xml is used when building
the Release version, so the permission must also be declared
there to allow the release application to access the internet.

The issue was fixed by adding:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

# Part B: Authentication and Favorites

## B1. User Authentication

Implemented local user registration and login using SharedPreferences.

Users can:

- Create an account.
- Log in using their email and password.
- Receive validation messages.
- Stay logged in after restarting the application.
- Log out.

The application supports multiple accounts.

## B2. Session Management

Used SharedPreferences to store the current login session.

GoRouter checks the authentication status and redirects users accordingly:

- Unauthenticated users are redirected to `/login`.
- Authenticated users cannot access the login or signup pages again.
- Successful login or registration navigates to `/home`.

## B3. Search

Implemented anime search using the Kitsu API.

The search feature:

- Sends the search text using `filter[text]`.
- Displays matching anime.
- Shows a no-results message when no anime matches.
- Restores the upcoming anime list when the search field is cleared.

## B4. Favorites

Implemented a separate favorites list for each account.

Users can:

- Add anime to favorites.
- Remove anime from favorites.
- View their favorite anime on a separate page.
- See an empty-state message when they have no favorites.

Favorite anime IDs are stored locally using SharedPreferences.

Favorites are retrieved using one API request:

```text
GET /anime?filter[id]=1,5,11
```

This avoids sending a separate API request for every favorite anime.

Each account has its own favorites, so different users can maintain different lists.

## B5. Navigation

Used GoRouter with separate routes:

| Route | Page |
|---|---|
| `/login` | LoginPage |
| `/signup` | SignupPage |
| `/home` | HomePage |
| `/fav` | FavPage |

A Drawer provides navigation between Home and Favorites, as well as the logout action.

---

# Part C: Navigation and State Management

## C1. Why was `HomePage` initialized again when using `context.go('/home')`?

Using:

```dart
context.go('/home');
```

navigates to the Home route and can create a new HomePage instance.

As a result, `initState()` is called again, and the console displays:

```text
Home: initState
```

## C2. What happens when using `context.push('/fav')` and then returning?

Using:

```dart
context.push('/fav');
```

pushes the Favorites page onto the navigation stack while keeping the previous Home page.

When returning using `pop`, the previous Home page remains in the navigation stack.

Therefore, its `initState()` is not called again.

## C3. Why might the HomePage favorite icon not update after removing a favorite?

The HomePage remains alive when navigating to Favorites using `push`.

The favorite icon inside an existing `AnimeCard` may still display its previous local state because the card does not automatically know that the favorite was removed on another page.

## C4. How was this problem fixed?

A refresh key was used to recreate the AnimeCard widgets after returning from the Favorites page.

After returning from Favorites, the HomePage updates the key using `setState()`.

This causes the cards to be recreated and their favorite status to be checked again.

## C5. Is this approach suitable for an application with many screens?

This approach works for a small application.

However, using local state and manually refreshing widgets becomes harder to maintain as the application grows.

For larger applications, state management solutions such as Provider, Riverpod, or BLoC can help share and manage application state more efficiently.

---

#  Clean Code and Code Quality

The project follows separation of concerns by dividing responsibilities into different files.

| File | Responsibility |
|---|---|
| `anime.dart` | Anime data model |
| `api_client.dart` | Shared Dio configuration |
| `api_exception.dart` | API error handling |
| `anime_service.dart` | API requests and anime data |
| `auth_service.dart` | Authentication and favorites |
| `router.dart` | Application navigation |
| `home_page.dart` | Upcoming anime and search |
| `fav_page.dart` | Favorites screen |
| `login_page.dart` | Login screen |
| `signup_page.dart` | Registration screen |
| `anime_card.dart` | Reusable anime card widget |

### Additional Code Quality Practices

- Each file has a clear responsibility.
- Controllers are disposed of in `dispose()`.
- `mounted` is checked after asynchronous operations before using `setState()` or navigation.
- Reusable widgets are used to avoid code duplication.
- API errors are handled safely.
- Missing images and API values have fallback behavior.
- Loading and error states are handled.
- The application was checked using Flutter's static analyzer.

### Static Analysis

Command:

```bash
flutter analyze
```

Result:

```text
No issues found!
```

---

#  Screenshots

Add screenshots of the application screens inside a folder named `screenshots`.

Suggested structure:

```text
screenshots/
├── login.png
├── signup.png
├── home.png
├── drawer.png
├── favorites.png
├── empty_favorites.png
├── no_results.png
└── error_retry.png
```

### Application Screens

#### Login
![Login](screenshots/login.png)

#### Sign Up
![Sign Up](screenshots/signup.png)

#### Home
![Home](screenshots/home.png)

#### Drawer
![Drawer](screenshots/drawer.png)

#### Favorites
![Favorites](screenshots/favorites.png)

#### Empty Favorites
![Empty Favorites](screenshots/empty_favorites.png)

#### Search With No Results
![No Results](screenshots/no_results.png)

#### Error and Retry
![Error Retry](screenshots/error_retry.png)

---

#  Screen Recording

A 1–2 minute screen recording demonstrates the following scenarios:

1. Turning off the internet and showing a clear error message with a Retry button.
2. Loading upcoming anime and showing fallback behavior without crashing.
3. Performing a search that returns no results.
4. Logging in with two different accounts and demonstrating that each account has its own favorites.

---

# How to Run the Project

### 1. Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_LINK
```

### 2. Open the project folder

```bash
cd YOUR_PROJECT_FOLDER
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the application

```bash
flutter run
```

### 5. Build the release APK

```bash
flutter build apk --release
```

---

#  Submission

- GitHub Repository: **[Add your GitHub repository link here]**
- Release APK: `build/app/outputs/flutter-apk/app-release.apk`
- Screenshots: `screenshots/`
- Screen Recording: **[Add your recording link here]**

---

**Developed as part of the Flutter Course – Section 7.**
