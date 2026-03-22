# صحتي إليزي | Sihati Illizi

<div dir="rtl">

تطبيق **Flutter** لحجز المواعيد الطبية، موجّه لسكان **ولاية إليزي** وجوارها في **الجزائر**. واجهة عربية (RTL) بتصميم حديث، مع التركيز على سهولة الاستخدام حتى مع اتصال إنترنت ضعيف.

</div>

**English:** A Flutter doctor appointment app tailored for **Illizi, Algeria** — Arabic-first UI, premium design, and flows for booking, reminders (appointments only), prescriptions, and visit history.

---

## المميزات | Features

| الميزة | الوصف |
|--------|--------|
| **لوحة التحكم** | ملخص المواعيد، ملف المريض، أقرب موعد |
| **الأطباء** | بحث، فلترة حسب المنطقة (إليزي، جانت، إن أمناس، دبداب…) |
| **حجز موعد** | اختيار الطبيب، المنطقة، التاريخ، نوع الزيارة، منع التكرار |
| **التذكيرات** | إشعارات ورسائل SMS (إعدادات) — **بدون تذكير بالدواء** |
| **الوصفات** | سجل الوصفات مع عرض التفاصيل |
| **سجل الزيارات** | تشخيص وملاحظات لكل زيارة |
| **الإعدادات** | إشعارات، SMS، تباين عالٍ، لغة التطبيق |

---

## التقنية | Tech Stack

- **Flutter** (Material 3)
- **Dart** SDK `^3.11.1`
- منصات مدعومة: Android، iOS، Web، Windows، Linux، macOS

---

## التشغيل | Getting Started

```bash
cd sihati_illizi
flutter pub get
flutter run
```

للتحقق من الجودة:

```bash
flutter analyze
flutter test
```

---

## البنية | Project Structure

```
lib/
  main.dart    # التطبيق، الشاشات، والثيم
test/
  widget_test.dart
```

---

## الخطوات القادمة | Roadmap

- ربط **Firebase** (Auth، Firestore، إشعارات FCM)
- تخزين محلي للإعدادات (**SharedPreferences**)
- اتصال هاتف حقيقي (`url_launcher`)
- لوحة عيادة (ويب) لإدارة المواعيد

---

## الترخيص | License

مشروع خاص / تعليمي — حدّد الترخيص المناسب عند النشر.

---

## المساهمة | Contributing

Issues و Pull requests مرحب بها بعد توضيح نطاق التغيير.

Made with care for **Illizi** 🇩🇿
