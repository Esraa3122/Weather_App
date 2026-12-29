<p align="center"><img src="assets/sky/logo.png" width="108" alt="Breeze sun and cloud"></p>

<h1 align="center">Breeze</h1>
<p align="center">Your local forecast, from the next hour to the week ahead.</p>
<p align="center" dir="rtl">طقس مدينتك بالساعة، ونشرة مختصرة تساعدك تخطط لأسبوعك.</p>

<p align="center">
  <a href="https://github.com/Esraa3122/Weather_App/actions/workflows/breeze.yml"><img alt="Flutter checks and releases" src="https://github.com/Esraa3122/Weather_App/actions/workflows/breeze.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/Esraa3122/Weather_App/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Esraa3122/Weather_App?color=2060ee"></a>
  <img alt="Flutter 3.41.9" src="https://img.shields.io/badge/Flutter-3.41.9-02569B?logo=flutter">
  <img alt="Arabic and English" src="https://img.shields.io/badge/Languages-AR%20%7C%20EN-6756c7">
</p>

<p align="center">
  <a href="https://github.com/Esraa3122/Weather_App/releases/latest/download/Breeze-Android.apk"><strong>Download Android demo</strong></a> ·
  <a href="https://github.com/Esraa3122/Weather_App/releases/latest/download/Breeze-Web.zip"><strong>Download web preview</strong></a> ·
  <a href="#run">Run from source</a>
</p>

Breeze is a bilingual Flutter weather app. Choose a city, tap an hour for wind and precipitation, or open **Briefing** to see when the wind picks up and which day will be warmest. Forecast times follow the selected city, even when you are in another time zone.

## Inside Breeze

**Day and night**

<p align="center">
  <a href="screenshots/tokyo.png"><img src="screenshots/tokyo.png" width="23%" alt="Tokyo in Arabic"></a>
  <a href="screenshots/today.png"><img src="screenshots/today.png" width="23%" alt="Mansoura in English"></a>
  <a href="screenshots/arabic.png"><img src="screenshots/arabic.png" width="23%" alt="Mansoura in Arabic"></a>
  <a href="screenshots/fahrenheit.png"><img src="screenshots/fahrenheit.png" width="23%" alt="Fahrenheit"></a>
</p>

**Planning the week**

<p align="center">
  <a href="screenshots/week.png"><img src="screenshots/week.png" width="23%" alt="Seven-day outlook"></a>
  <a href="screenshots/day.png"><img src="screenshots/day.png" width="23%" alt="Hourly details"></a>
  <a href="screenshots/briefing.png"><img src="screenshots/briefing.png" width="23%" alt="Weather briefing"></a>
  <a href="screenshots/metrics.png"><img src="screenshots/metrics.png" width="23%" alt="Air quality and conditions"></a>
</p>

**Your cities and preferences**

<p align="center">
  <a href="screenshots/search.png"><img src="screenshots/search.png" width="23%" alt="City search"></a>
  <a href="screenshots/saved.png"><img src="screenshots/saved.png" width="23%" alt="Saved cities"></a>
  <a href="screenshots/settings.png"><img src="screenshots/settings.png" width="23%" alt="Language and units"></a>
  <a href="screenshots/offline.png"><img src="screenshots/offline.png" width="23%" alt="Network fallback"></a>
</p>

The screenshots show real forecasts captured during testing. Tap any image to view it at full size.

## Try a release

| Package | How to run |
| --- | --- |
| [Breeze-Android.apk](https://github.com/Esraa3122/Weather_App/releases/latest/download/Breeze-Android.apk) | Install on Android for testing. The demo signing key can change between builds. If Android reports a signature conflict, uninstalling the older demo clears its saved cities. |
| [Breeze-Web.zip](https://github.com/Esraa3122/Weather_App/releases/latest/download/Breeze-Web.zip) | Extract the ZIP. Run `Start-Web.bat` on Windows or `python3 start.py` on macOS or Linux with Python 3.9+. The preview opens at [localhost](http://127.0.0.1:8784/). |
| [SHA256SUMS.txt](https://github.com/Esraa3122/Weather_App/releases/latest/download/SHA256SUMS.txt) | Check the downloads using `sha256sum -c SHA256SUMS.txt` in the same folder. |

## Features

- Current temperature, feels-like temperature, daily range and day or night artwork.
- Hourly conditions, precipitation probability, wind and a seven-day outlook. Tap an hour for its details.
- Humidity, visibility, pressure, UV index, cloud cover, precipitation, gusts and local sunrise and sunset.
- US AQI, PM2.5 and PM10 when available. The forecast can load independently of air quality.
- A short, locally computed forecast briefing. Consult your national weather service for official warnings.
- World city search, local suggestions in Arabic and English, saved cities and optional approximate device location.
- English and Arabic with right-to-left layout. Temperature in °C or °F. Wind speed in km/h.
- A refresh button, pull to refresh and automatic updates after about 15 minutes while foregrounded. Network errors preserve the last available forecast with its date.

## Run

Tested with Flutter 3.41.9 and Dart 3.11.5. Use the project root containing `pubspec.yaml`. The public demo endpoints do not need an API key.

```sh
flutter pub get
flutter run -d chrome --web-port=8784
```

For Android, install the Android SDK, use JDK 17 and start an emulator or connect a device. Run `flutter doctor -v`, then `flutter run`. The Gradle wrapper uses 8.13 with Android Gradle Plugin 8.11.1 and Kotlin 2.2.20. Configure your own application ID and release signing before distributing a store build.

## First launch

The initial city is Mansoura, Egypt. Tap the city name above the temperature to search or choose **Use my location**. Tap the star to save a named city. Use the controls icon to switch languages and temperature units.

**بالعربي** التطبيق بيفتح على المنصورة أول مرة. اضغط على اسم المدينة للبحث أو لاستخدام موقعك التقريبي. النجمة بتحفظ المدينة، ومن الإعدادات تقدر تغيّر اللغة ووحدة الحرارة. افتح تبويب الأسبوع واضغط على أي يوم عشان تشوف تفاصيله بالساعة.

## Data and privacy

Times are local to the selected city. The first forecast for a city needs internet access. The six most recent named-city forecasts are cached in Shared Preferences. Saved cities, language, temperature unit and the last named city are stored locally. In a browser, reopen the same origin and port to reuse local preferences.

Location access only runs on request. Approximate coordinates rounded to two decimal places are sent to the weather and air quality endpoints. Device locations are excluded from saved cities and the application cache. Browser location requires HTTPS or localhost. Search text is sent to the geocoding service.

## Code structure

| Folder | Responsibility |
| --- | --- |
| `lib/models` | City, current weather, hourly, daily and air-quality models |
| `lib/services` | Dio requests, optional location and device storage |
| `lib/cubits` | Weather loading, search and preferences |
| `lib/views` | Screens and navigation |
| `lib/widgets` | Reusable weather cards, layout, status views and localized formatting |

## Checks

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
```

The tests use a saved Open-Meteo response in `test/fixtures`. They check current readings, time boundaries, missing data, local storage, stale responses, independent air quality loading, temperature conversion and narrow layouts in both languages. The fixture is excluded from the running app.

## Continuous integration and releases

[GitHub Actions](https://github.com/Esraa3122/Weather_App/actions/workflows/breeze.yml) checks pull requests and pushes to `main`. It validates screenshot links, checks Dart formatting, analyzes the code and runs the test suite. Successful builds produce an Android demo, a local web preview and checksums. The workflow retains these artifacts for 14 days.

To publish the next version, update the version in `pubspec.yaml` (for example, `1.1.1+3`) and merge to `main`. Once checks and builds pass, the workflow creates a [GitHub Release](https://github.com/Esraa3122/Weather_App/releases) for the new version. Only the publishing job receives write access. Pull requests cannot publish, and the workflow skips existing releases.

## Credits

[Open-Meteo](https://open-meteo.com/) supplies [forecasts](https://open-meteo.com/en/docs) and [geocoding](https://open-meteo.com/en/docs/geocoding-api) based on [GeoNames](https://www.geonames.org/). Air quality data comes from CAMS via [Open-Meteo](https://open-meteo.com/en/docs/air-quality-api). Forecast data, including the test sample, is used under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Breeze formats the readings, converts temperatures and derives summaries. Review [usage terms](https://open-meteo.com/en/terms) before commercial use.

The original project supplied the weather icons and Lottie files. Font licenses for Tajawal and Roboto are bundled under `assets/fonts`.

