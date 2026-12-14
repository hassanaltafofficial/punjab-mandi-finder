# Punjab Mandi Finder

A Flutter app for browsing Punjab mandi locations, crop types, sample rates, phone numbers, and open/closed status.

## Run

From this folder, run:

```shell
flutter pub get
flutter run
```

The app supports live GET, POST, PUT and DELETE operations, marker details, map view and Google Maps directions.

## Connect MockAPI

1. Create a MockAPI project and a resource named `mandis`.
2. Add the supplied records to that resource.
3. In the app, tap the settings icon and enter the full endpoint URL, including `/mandis` (for example, `https://your-project.mockapi.io/mandis`).
4. Tap **Connect**. Refresh the list with the app bar refresh icon.
5. Use **Add mandi** for POST, a card for details/edit/delete, and the Map tab for markers.

The grey bar shows the latest operation and status code, such as `GET 200`.

## Google Maps

For web, replace `YOUR_GOOGLE_MAPS_API_KEY` in `web/index.html` with a Google Maps JavaScript API key.
For Android, add the Maps SDK API key to `android/app/src/main/AndroidManifest.xml`.
