#!/usr/bin/env python3
"""Everything this app changes in the folders made by `flutter create`:
names, icon, splash, ads and signing. Safe to run again."""
import plistlib
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NATIVE = ROOT / "tool/native"
# Home screens cut names at about 12 letters.
HOME_SCREEN_NAME = "Indian Money"
TEAM = "P8APB44D6G"
SPLASH = "#0B4560"
# Google's public TEST app ids. Ads need an id even when none are shown, or
# the app stops at launch. Put the real ones here before turning ads on.
ADMOB_ANDROID = "ca-app-pub-3940256099942544~3347511713"
ADMOB_IOS = "ca-app-pub-3940256099942544~1458002511"


def copy(source, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, target)


# ---- Android -------------------------------------------------------------
app = ROOT / "android/app"
manifest = app / "src/main/AndroidManifest.xml"
text, found = re.subn(r'android:label="[^"]*"', f'android:label="{HOME_SCREEN_NAME}"', manifest.read_text(), count=1)
if not found:
    raise SystemExit("native_setup: no android:label in the manifest")
if "android.permission.INTERNET" not in text:
    text = text.replace("    <application", '    <!-- Only for ads. Calculators never go online. -->\n    <uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
if "gms.ads.APPLICATION_ID" not in text:
    text = text.replace("    </application>", '        <meta-data\n            android:name="com.google.android.gms.ads.APPLICATION_ID"\n            android:value=""/>\n    </application>', 1)
text = re.sub(r'(gms\.ads\.APPLICATION_ID"\s*android:value=")[^"]*', rf"\g<1>{ADMOB_ANDROID}", text)
manifest.write_text(text)

res = app / "src/main/res"
for source in (NATIVE / "android/res").rglob("*.png"):
    copy(source, res / source.relative_to(NATIVE / "android/res"))
(res / "values/colors.xml").write_text(f'<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="brand">{SPLASH}</color>\n</resources>\n')
adaptive = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/brand"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
'''
(res / "mipmap-anydpi-v26").mkdir(exist_ok=True)
(res / "mipmap-anydpi-v26/ic_launcher.xml").write_text(adaptive)
splash = '''<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/brand"/>
</layer-list>
'''
for folder in ("drawable", "drawable-v21"):
    (res / folder / "launch_background.xml").write_text(splash)
# Android 12 and later draw their own splash from the icon.
for folder, parent in (("values-v31", "Light"), ("values-night-v31", "Black")):
    (res / folder).mkdir(exist_ok=True)
    (res / folder / "styles.xml").write_text(f'''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.{parent}.NoTitleBar">
        <item name="android:windowSplashScreenBackground">@color/brand</item>
    </style>
</resources>
''')

# Flutter adds this file to every release build.
copy(NATIVE / "proguard-rules.pro", app / "proguard-rules.pro")

gradle = app / "build.gradle.kts"
text = gradle.read_text()
if "key.properties" not in text:
    text = "import java.util.Properties\n\n" + text
    text = text.replace("android {\n", '''// The upload key stays out of the project: see docs/RELEASE.md.
val keyFile = rootProject.file("key.properties")
val keys = Properties().apply { if (keyFile.exists()) keyFile.inputStream().use { load(it) } }

android {
''', 1)
    text = text.replace("    buildTypes {\n", '''    signingConfigs {
        if (keyFile.exists()) {
            create("upload") {
                storeFile = file(keys.getProperty("storeFile"))
                storePassword = keys.getProperty("storePassword")
                keyAlias = keys.getProperty("keyAlias")
                keyPassword = keys.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
''', 1)
    text, found = re.subn(r'            // TODO: Add your own signing config.*?signingConfigs\.getByName\("debug"\)',
        '            // Without the upload key it is signed for testing only; Play refuses it.\n'
        '            signingConfig = signingConfigs.getByName(if (keyFile.exists()) "upload" else "debug")', text, flags=re.S)
    if not found:
        raise SystemExit("native_setup: release signing block not found")
    text = re.sub(r"        // TODO: Specify your own unique Application ID.*\n", "", text)
    gradle.write_text(text)

# ---- iPhone and iPad -----------------------------------------------------
runner = ROOT / "ios/Runner"
plist = runner / "Info.plist"
info = plistlib.loads(plist.read_bytes())
info.update(
    CFBundleDisplayName=HOME_SCREEN_NAME,
    ITSAppUsesNonExemptEncryption=False,
    GADApplicationIdentifier=ADMOB_IOS,
    # Lets Google measure ads without tracking people across apps.
    SKAdNetworkItems=[{"SKAdNetworkIdentifier": "cstr6suwn9.skadnetwork"}],
)
plist.write_bytes(plistlib.dumps(info, sort_keys=False))
for name in ("AppIcon.appiconset", "LaunchImage.imageset"):
    for source in (NATIVE / "ios" / name).glob("*.png"):
        copy(source, runner / "Assets.xcassets" / name / source.name)
board = runner / "Base.lproj/LaunchScreen.storyboard"
r, g, b = (int(SPLASH[i:i + 2], 16) / 255 for i in (1, 3, 5))
board.write_text(re.sub(r'<color key="backgroundColor" red="[^"]*" green="[^"]*" blue="[^"]*"',
    f'<color key="backgroundColor" red="{r:.4f}" green="{g:.4f}" blue="{b:.4f}"', board.read_text()))

project = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
text = project.read_text()
if "DEVELOPMENT_TEAM" not in text:
    text, found = re.subn(
        r"(\n\s*)(PRODUCT_BUNDLE_IDENTIFIER = com\.satyajit\.indianMoneyCalculator;)",
        rf"\1DEVELOPMENT_TEAM = {TEAM};\1\2", text)
    if not found:
        raise SystemExit("native_setup: app bundle id not found in the Xcode project")
    project.write_text(text)
print("native_setup: done")
