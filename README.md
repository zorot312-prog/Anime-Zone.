# Anime Zone — Flutter starter

نسخة تأسيسية عربية RTL لتطبيق Anime Zone. تحتوي على واجهات أولية للرئيسية، الاستكشاف، البحث، تفاصيل الأنمي، مشغل تمهيدي، المكتبة، الملف الشخصي والإشعارات.

## المتطلبات
- Flutter SDK حديث (Dart 3.3 أو أحدث)
- Android SDK / Android Studio أو Termux مع بيئة Flutter مكتملة

## التشغيل
```bash
flutter create . --platforms=android
flutter pub get
flutter run
```

## بناء APK
```bash
flutter build apk --release
```
الناتج المتوقع بعد نجاح البناء: `build/app/outputs/flutter-apk/app-release.apk`

## مهم قبل النشر
- بيانات الأنمي الحالية تجريبية داخل `lib/main.dart` وليست كتالوجاً حقيقياً.
- لا توجد روابط بث مضمّنة، لذلك مشغل الفيديو واجهة تمهيدية فقط.
- يلزم إعداد Backend ومصادقة المستخدمين وقاعدة البيانات والتخزين السحابي ورفع ملفات الحلقات، وربط مصدر بيانات أنمي ومصادر بث تملك حق استخدامها.
- لا تضع مفاتيح API أو بيانات المشرفين السرية داخل تطبيق العميل.
