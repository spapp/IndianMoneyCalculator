# Release steps

`verify.command` makes both store builds. These steps need your own accounts and passwords, so do them yourself.

## 1. Android upload key (once)

```sh
keytool -genkey -v -keystore ~/indian-money-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (git ignores it):

```
storeFile=/Users/<you>/indian-money-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Back up the `.jks` file and its passwords somewhere safe. Without this file the build is signed for testing and Play refuses it.

## 2. Ads (optional; the app is complete without them)

1. In AdMob, add the Android app and the iOS app. Create one Banner and one Native unit for each.
2. Put the two **app** ids at the top of `tool/native_setup.py`, then run `python3 tool/native_setup.py`.
3. Create `ads.json` (git ignores it) with the four **unit** ids:

```json
{
  "AD_ANDROID_BANNER": "ca-app-pub-.../...",
  "AD_ANDROID_NATIVE": "ca-app-pub-.../...",
  "AD_IOS_BANNER": "ca-app-pub-.../...",
  "AD_IOS_NATIVE": "ca-app-pub-.../..."
}
```

4. In AdMob, open Privacy & messaging and publish a European consent message.
5. Add `--dart-define-from-file=ads.json` to both build commands below.

Never tap your own live ads.

## 3. Build

```sh
flutter build appbundle --release      # build/app/outputs/bundle/release/app-release.aab
flutter build ipa --release            # needs your Apple signing certificate
```

## 4. Before you upload

- Check the savings rates and tax rules against the official notices (README lists the files).
- Try the app on a real Android phone and a real iPhone, in aeroplane mode too.
- Host `docs/PRIVACY_POLICY.md` as a web page. Both stores ask for its address.
- Raise `version` in `pubspec.yaml` and `AppInfo.version` together for every later release.

## 5. Store forms

| Question | Without ads | With ads |
|---|---|---|
| Play: contains ads | No | Yes |
| Play data safety | No data collected | Device or other IDs, app interactions, approximate location and diagnostics, by Google for advertising. Check Google's current AdMob guidance |
| Apple privacy | Data not collected | The same kinds, for third-party advertising |
| Play: advertising ID | Not used | Used for advertising |
| Financial features (Play) | None of the listed ones: it only calculates | Same |

The AdMob library adds the advertising ID permission even while no ads are shown. If you publish without ads for good, remove `google_mobile_ads` first.
