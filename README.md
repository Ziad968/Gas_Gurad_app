# Gas Guard

An Android app that monitors **carbon monoxide (CO)** and **natural gas (methane)** inside the home. When levels reach a dangerous threshold, it triggers a loud siren, a high-priority notification, and sends a prepared alert to three emergency contacts.

> **Current status:** The app runs in **Simulator mode**. Connection to a real ESP32 device is not yet implemented.

---

## Problem

In Sierra Leone and many other places, people cook with charcoal and firewood. These fuels release carbon monoxide, which is odorless and deadly, and can build up while people sleep. GasGuard watches the air and wakes you up if levels rise.

---

## How It Works

```
[ESP32 sensors] ──► (BLE / Wi-Fi) ──► [GasGuard app] ──► Siren + Notification + SMS
   CO / Gas                             on the phone
```

1. The ESP32 reads its sensors every 10 minutes and sends the reading.
2. The app receives the reading and compares it with the danger thresholds.
3. If a threshold is crossed, the app plays a siren, shows a high-priority notification over the lock screen, and opens a prepared message for the three emergency numbers.

### Default Thresholds

| Measure | Warning | Danger |
|---|---|---|
| Carbon monoxide (CO) | 50 ppm | 100 ppm |
| Natural gas | 10% of LEL | 20% of LEL |

Thresholds can be changed from the Settings page.

---

## Screens

- **Home:** Air status (Safe / Warning / Danger) and a button to enable background protection.
- **Dashboard:** Gas, CO, and air quality readings, with a log of recent readings.
- **Settings:** Language, dark mode, alarm thresholds, connection mode, and simulator tools.
- **User:** Your name and three emergency phone numbers.

## Languages

- Arabic (RTL)
- English
- French
- Krio

Translations live in `lib/main.dart`, in the `ar`, `en`, `fr`, and `kri` maps.

---

## Requirements

**For development:**
- Flutter 3.x (Dart 3.x)
- JDK 17 (not 21 and not 1.8)
- Android SDK
- VS Code or any editor

**For running on a phone:**
- Android 7 (API 24) or newer
- Notifications allowed
- Battery optimization turned off for the app (from phone settings)

---

## Running the Project

```bash
flutter pub get
flutter run -d chrome        # try it in the browser
flutter build apk --release  # build an APK for the phone
```

To install an APK over an older version, increase the build number in `pubspec.yaml`:
```yaml
version: 1.0.1+2
```

---

## Simulator Mode

Since the real device is not available yet, the app includes a simulator:
- **Random readings** every two seconds.
- **Manual values:** move the sliders and watch the alarm trigger.
- **Simulate leak:** raises the values above the threshold suddenly.
- **Test alarm:** plays the siren immediately.

---

## What It Does ✅

- Shows air status and sensor readings (in simulator mode).
- Plays a siren and shows a high-priority notification.
- Lets you change danger thresholds.
- Stores three emergency numbers and opens a prepared SMS.
- Supports Arabic, English, French, and Krio, with light and dark themes.
- Saves settings on the phone.
- Runs a foreground service to keep the app alive in the background.

## What It Does **Not** Do ❌

- **It does not read from a real ESP32 yet.** Bluetooth and Wi-Fi need to be added.
- **It does not send SMS automatically.** It opens the messages app and you press send. Automatic SMS needs a GSM module on the device.
- **It is not a replacement for a certified gas detector.** This is an educational project.
- **It does not store history in a database.** Readings stay in memory and are lost when the app closes.
- **It does not run on iPhone.** The project is Android only.

---

## ESP32 Plan (Future)

| Component | Purpose |
|---|---|
| ESP32 | Main controller and connectivity |
| MQ-7 | Carbon monoxide sensor |
| MQ-4 | Natural gas sensor |
| SIM800L | Sends SMS without internet |
| Li-ion battery + TP4056 | Backup power |
| Buzzer | Local alarm, independent of the phone |

Full details are in `ESP32_PLAN.md`.

---

## Safety Notes

- The app is **not** a replacement for a certified detector or emergency services.
- If you feel symptoms (dizziness, headache, nausea) and suspect a gas leak, **leave the place immediately** and call emergency services.
- Do not use any flame or switch electrical devices when the alarm is on.

---

## Project Structure

```
gas_guard/
├── lib/
│   └── main.dart          # All app logic and screens
├── assets/
│   ├── siren.wav          # Siren sound
│   └── icon.png           # App icon
├── android/               # Android build settings (Gradle)
├── pubspec.yaml           # Packages and app version
├── build_apk.bat          # One-click APK build script
├── ESP32_PLAN.md          # Device plan
└── SETUP.md               # Setup steps
```

---

## Author

Created by Eng.Ziad Mohamed Elgabry as a university project (DTECH102 — Fundamentals of Computer Systems).

## License

MIT License. See `LICENSE`.

---

---

<div dir="rtl">

# حارس الغاز (Gas Guard)

تطبيق أندرويد لمراقبة **غاز أول أكسيد الكربون (CO)** و**الغاز الطبيعي (الميثان)** داخل البيت. لو المستوى وصل لحد الخطر، بيشغّل سرينة عالية، وإشعار بأولوية قصوى، وبيبعت تنبيه جاهز لثلاث أرقام طوارئ.

> **الحالة الحالية:** التطبيق شغّال في **وضع المحاكاة**. الاتصال بجهاز ESP32 الحقيقي لسه متنفذش.

---

## المشكلة

في سيراليون وأماكن كتير، الناس بتطبخ بالفحم والحطب. الوقود ده بيطلع غاز أول أكسيد الكربون، وهو غاز مش بيتشم وقاتل، وممكن يتجمع وانت نايم. التطبيق بيراقب الهوا، ويصحّيك لو المستوى زاد.

---

## إزاي التطبيق بيشتغل

```
[حساسات ESP32] ──► (BLE / واي فاي) ──► [تطبيق GasGuard] ──► سرينة + إشعار + SMS
   CO / غاز                              على الموبايل
```

1. الجهاز (ESP32) بيقرأ الحساسات كل 10 دقايق، ويبعت القراءة.
2. التطبيق بيستقبل القراءة، ويقارنها بحدود الخطر.
3. لو تعدّت حد، التطبيق بيشغّل السرينة، ويظهر إشعار عالي فوق شاشة القفل، ويفتح رسالة جاهزة للأرقام الثلاثة.

### الحدود الافتراضية

| القياس | تحذير | خطر |
|---|---|---|
| أول أكسيد الكربون (CO) | 50 ppm | 100 ppm |
| الغاز الطبيعي | 10% من حد الانفجار | 20% من حد الانفجار |

الحدود تتغير من صفحة الإعدادات.

---

## الصفحات

- **الرئيسية:** حالة الهوا (آمن / تحذير / خطر)، وزرار تفعيل الحماية في الخلفية.
- **لوحة القراءات:** قراءات الغاز والـCO وجودة الهوا، مع سجل آخر القراءات.
- **الإعدادات:** اللغة، الوضع الداكن، حدود الإنذار، طريقة الاتصال، وأدوات المحاكاة.
- **المستخدم:** الاسم، وثلاث أرقام طوارئ.

## اللغات

- العربية (من اليمين لليسار)
- English
- Français
- Krio

الترجمات موجودة في `lib/main.dart`، في الخرائط `ar` و`en` و`fr` و`kri`.

---

## المتطلبات

**للتطوير:**
- Flutter 3.x (وDart 3.x)
- JDK 17 (مش 21 ولا 1.8)
- Android SDK
- VS Code أو أي محرر تاني

**للتشغيل على الموبايل:**
- أندرويد 7 (API 24) أو أحدث
- السماح بالإشعارات
- إيقاف توفير البطارية للتطبيق (من إعدادات الموبايل)

---

## تشغيل المشروع

```bash
flutter pub get
flutter run -d chrome        # للتجربة على المتصفح
flutter build apk --release  # لبناء APK للموبايل
```

لو عايز تثبّت الـAPK فوق نسخة قديمة، لازم تزوّد رقم البناء في `pubspec.yaml`:
```yaml
version: 1.0.1+2
```

---

## وضع المحاكاة

لأن الجهاز الحقيقي لسه مش متوفر، التطبيق فيه محاكي:
- **قراءات عشوائية** كل ثانيتين.
- **قيم يدوية:** تحرّك السلايدرات وتشوف الإنذار يشتغل.
- **محاكاة تسريب:** بترفع القيم فوق الحد فجأة.
- **اختبار الإنذار:** بيشغّل السرينة فوراً.

---

## اللي التطبيق بيعمله ✅

- عرض حالة الهوا وقراءات الحساسات (في وضع المحاكاة).
- سرينة وإشعار بأولوية عالية.
- حدود خطر قابلة للتعديل.
- حفظ ثلاث أرقام طوارئ، وفتح رسالة جاهزة.
- عربي وإنجليزي وفرنساوي وكيريو، مع وضع فاتح وداكن.
- حفظ الإعدادات على الموبايل.
- خدمة في الخلفية عشان التطبيق يفضل شغال.

## اللي التطبيق **مش** بيعمله ❌

- **مش بيقرأ من ESP32 حقيقي لسه.** لازم يتضاف البلوتوث أو الواي فاي.
- **مش بيبعت SMS تلقائياً:** بيفتح تطبيق الرسائل، وإنت بتضغط إرسال. التلقائي محتاج موديول GSM على الجهاز.
- **مش بديل عن كاشف غاز معتمد.** ده مشروع تعليمي.
- **مش بيحفظ السجل في قاعدة بيانات.** القراءات في الذاكرة بس، وبتتمسح لما تقفل التطبيق.
- **مش شغال على الآيفون.** المشروع أندرويد بس.

---

## خطة الجهاز ESP32 (لاحقاً)

| المكوّن | الوظيفة |
|---|---|
| ESP32 | المعالج والاتصال |
| MQ-7 | حساس أول أكسيد الكربون |
| MQ-4 | حساس الغاز الطبيعي |
| SIM800L | إرسال SMS بدون إنترنت |
| بطارية Li-ion + TP4056 | تشغيل احتياطي |
| بازر | إنذار محلي مستقل عن الموبايل |

التفاصيل الكاملة في ملف `ESP32_PLAN.md`.

---

## ملاحظات أمان

- التطبيق **مش** بديل عن كاشف معتمد ولا عن الطوارئ.
- لو حسيت بأعراض (دوخة، صداع، غثيان) وشكيت في تسريب، **اخرج من المكان فوراً** واتصل بالطوارئ.
- ما تستخدمش أي لهب، ولا تشغّل أو تطفي الكهربا لما الإنذار يشتغل.

---

## هيكل المشروع

```
gas_guard/
├── lib/
│   └── main.dart          # كل منطق التطبيق والشاشات
├── assets/
│   ├── siren.wav          # صوت السرينة
│   └── icon.png           # أيقونة التطبيق
├── android/               # إعدادات بناء أندرويد (Gradle)
├── pubspec.yaml           # المكتبات ورقم النسخة
├── build_apk.bat          # سكريبت بناء APK بضغطة
├── ESP32_PLAN.md          # خطة الجهاز
└── SETUP.md               # خطوات الإعداد
```

---

## المؤلف

من عمل م.زياد محمد الجابري كمشروع جامعي (DTECH102 — أساسيات أنظمة الكمبيوتر).

## الترخيص

رخصة MIT. شوف ملف `LICENSE`.

</div>
