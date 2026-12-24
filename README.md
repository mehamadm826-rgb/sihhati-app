# صحتي (Sihhati) — المساعد الصحي اليومي

تطبيق **Flutter** متكامل باللغة العربية (واجهة RTL عصرية) لمتابعة الصحة اليومية على **Android و iOS** (مع دعم Web للتجربة السريعة).

## المميزات الرئيسية

1. **لوحة التحكم اليومية (`HomeScreen`)**
   - مؤشر صحة يومي (0–100%) يدمج نسبة شرب الماء، الالتزام بالأدوية، وساعات النوم.
   - إضافة سريعة لكوب ماء مباشرة من الشاشة الرئيسية.
   - بطاقة الجرعة القادمة مع زر تأكيد فوري.
   - نصيحة صحية يومية قابلة للتبديل.

2. **تتبع شرب الماء (`WaterScreen`)**
   - حلقة تقدم متحركة توضح الكمية المستهلكة والمتبقية.
   - أزرار إضافة سريعة (+150، +250، +330، +500 مل) + كمية مخصصة.
   - تراجع عن آخر إدخال وسجل كامل لليوم.
   - رسم بياني لآخر 7 أيام ومؤشر سلسلة الالتزام (Streak).

3. **إدارة الأدوية (`MedicationsScreen`)**
   - جدول يومي مرتب حسب التوقيت مع تأكيد تناول كل جرعة.
   - إضافة وتعديل وحذف الأدوية (النوع، الجرعة، علاقة الدواء بالأكل، مواعيد متعددة يومياً، ملاحظات).
   - إمكانية تفعيل/تعطيل الدواء مؤقتاً.

4. **تتبع النوم والراحة (`SleepScreen`)**
   - تسجيل وقت النوم والاستيقاظ مع حساب المدة تلقائياً (حتى بعد منتصف الليل).
   - تقييم جودة النوم (1 إلى 5) مع ملاحظات.
   - **حاسبة دورات النوم (90 دقيقة)**: اختر وقت الاستيقاظ المطلوب لتحصل على أفضل أوقات النوم.
   - رسم بياني أسبوعي ومتوسط ساعات النوم.

5. **الإعدادات والتقارير (`SettingsScreen`)**
   - تقرير الالتزام بالأدوية لآخر 7 أيام.
   - تخصيص الاسم، هدف الماء، حجم الكوب الافتراضي، هدف ساعات النوم، وتوقيت التذكيرات.
   - الوضع النهاري والوضع الليلي.
   - حفظ تلقائي محلياً عبر `SharedPreferences`.

## بنية المشروع

```text
lib/
├── main.dart
├── app.dart
├── theme/app_theme.dart
├── utils/arabic_date_utils.dart
├── models/
│   ├── water_entry.dart
│   ├── medication.dart
│   ├── sleep_entry.dart
│   └── user_settings.dart
├── services/
│   ├── storage_service.dart
│   ├── notification_service.dart
│   └── health_tips.dart
├── providers/health_controller.dart
├── widgets/
│   ├── wellness_ring.dart
│   ├── weekly_bar_chart.dart
│   ├── section_card.dart
│   └── empty_state.dart
└── screens/
    ├── main_shell.dart
    ├── home_screen.dart
    ├── water_screen.dart
    ├── medications_screen.dart
    ├── sleep_screen.dart
    └── settings_screen.dart
```

## طريقة التشغيل

```bash
cd sihhati_app
flutter pub get
flutter run
```

### تشغيل الاختبارات والتحليل

```bash
flutter analyze
flutter test
```

## ملاحظة حول إشعارات النظام (Push / Local Notifications)

يدير ملف `lib/services/notification_service.dart` جدولة التذكيرات بشكل موحد على جميع المنصات. لتفعيل إشعارات النظام في الخلفية على Android و iOS لاحقاً، يمكنك إضافة الحزمتين:
- `flutter_local_notifications`
- `timezone`

ثم ربطهما داخل الدالة `syncReminders()` في `NotificationService`.
