# Memento

A notes app built with Flutter. Notes sit on coloured cards and are kept on the
device, or in Cloud Firestore if you connect a Firebase project.

| Home | Write | Read |
| --- | --- | --- |
| ![Coloured note cards under a search box](docs/home.png) | ![Writing a note, with a row of colours to pick from](docs/edit.png) | ![Reading a note](docs/read.png) |

- Write, edit and delete notes, and undo a delete
- Search titles and text
- Give each note a colour
- Get a warning before unsaved changes are lost

## Run it

You need Flutter 3.47 or later.

```sh
cd notes_app
flutter pub get
flutter run
```

Notes are kept on the device, or in the browser on the web. To start with
sample notes, add `--dart-define=DEMO=true`.

## Keep notes in Firestore

1. Create a Firebase project. Turn on Cloud Firestore, and turn on Anonymous
   under Authentication > Sign-in method.
2. Publish the rules in `notes_app/firestore.rules`. They let people reach only
   their own notes.
3. Copy `firebase.example.json` to `firebase.json` and fill in the values from
   your Firebase app's settings. Each platform has its own app ID, so keep one
   file per platform, such as `firebase.android.json`.
4. Run the app with those settings:

   ```sh
   flutter run --dart-define-from-file=firebase.json
   ```

Each installation signs in anonymously, so its notes do not follow someone to
another device, and uninstalling the app loses access to them. Add another
sign-in method if you need that.

Notes saved by the first version of the app have no `owner_id`, so they do not
appear until you add one to each document.

## Test it

```sh
cd notes_app
flutter analyze
flutter test
```

## Where things are

| Path in `notes_app/` | What it holds |
| --- | --- |
| `lib/models/` | The note itself |
| `lib/data/` | Storage: on the device, or in Firestore |
| `lib/screens/` | Home, reading and writing |
| `lib/widgets/` | Cards, colour picker and messages |

The Poppins and Nunito fonts are used under the SIL Open Font License, which is
in `notes_app/assets/fonts/`.
