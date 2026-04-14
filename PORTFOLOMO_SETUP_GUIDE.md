# نظام المحفظة والأرباح - دليل الإعداد والاختبار

## نظرة عامة
لقد تم بناء نظام متكامل للمحفظة والأرباح يتضمن:
- قاعدة بيانات MySQL مع جداول الاستثمارات والأرباح
- واجهات برمجية PHP للتعامل مع بيانات المحفظة
- واجهة Flutter لعرض البيانات بشكل جذاب

## خطوات الإعداد

### 1. إعداد قاعدة البيانات
1. قم بتشغيل خادم MySQL
2. نفذ ملف إعداد قاعدة البيانات:
   ```bash
   http://localhost/php-backend/setup_portfolio_database.php
   ```
3. تأكد من إنشاء الجداول التالية:
   - `users` - جدول المستخدمين
   - `investments` - جدول الاستثمارات
   - `earnings_log` - سجل الأرباح
   - `portfolio_snapshots` - لقطات المحفظة التاريخية

### 2. إضافة دعم المصادقة
1. نفذ ملف تحديث المصادقة:
   ```bash
   http://localhost/php-backend/setup_auth_database.php
   ```

### 3. اختبار واجهة برمجية
1. اختبر تسجيل الدخول:
   ```bash
   POST http://localhost/php-backend/api/login.php
   {
     "email": "ahmed@example.com",
     "password": "password123"
   }
   ```

2. اختبر جلب بيانات المحفظة:
   ```bash
   GET http://localhost/php-backend/api/get_portfolio.php
   Authorization: Bearer {token_from_login}
   ```

### 4. اختبار تطبيق Flutter
1. تأكد من إضافة `provider` و `http` في `pubspec.yaml`
2. قم بتشغيل التطبيق
3. سجل الدخول باستخدام بيانات الاختبار
4. انتقل إلى شاشة المحفظة

## بيانات الاختبار

### المستخدمون
- أحمد محمد: ahmed@example.com / password123
- فاطمة العلي: fatima@example.com / password123  
- محمد العبدالله: mohammed@example.com / password123

### الاستثمارات النموذجية
- استثمار في أسهم التكنولوجيا: 10,000 دينار
- صندوق استثمار عقاري: 15,000 دينار
- العملات الرقمية: 5,000 دينار
- سندات حكومية: 8,000 دينار
- السلع الأساسية: 7,000 دينار

## الميزات المنفذة

### الواجهة الخلفية (PHP)
- **get_portfolio.php**: جلب بيانات المحفظة الكاملة
- **المصادقة**: JWT token-based authentication
- **قاعدة البيانات**: MySQL مع العلاقات المناسبة

### الواجهة الأمامية (Flutter)
- **PortfolioProvider**: إدارة حالة المحفظة
- **PortfolioService**: التعامل مع API
- **PortfolioScreen**: واجهة مستخدم حديثة بثلاث تبويب:
  - نظرة عامة: توزيع الأصول حسب الفئة
  - الاستثمارات: قائمة الاستثمارات النشطة
  - الأرباح: سجل الأرباح الأخيرة

### نماذج البيانات
- **PortfolioData**: بيانات المحفظة الكاملة
- **Investment**: معلومات الاستثمار الفردي
- **EarningsRecord**: سجل الأرباح
- **CategoryDistribution**: توزيع الاستثمارات حسب الفئة

## اختبار النظام

### اختبار الواجهة الخلفية
```bash
# 1. تسجيل الدخول
curl -X POST http://localhost/php-backend/api/login.php \
  -H "Content-Type: application/json" \
  -d '{"email":"ahmed@example.com","password":"password123"}'

# 2. جلب بيانات المحفظة (استبدل TOKEN بالقيمة من الخطوة 1)
curl -X GET http://localhost/php-backend/api/get_portfolio.php \
  -H "Authorization: Bearer TOKEN"
```

### اختبار الواجهة الأمامية
1. افتح التطبيق
2. سجل الدخول
3. تحقق من عرض بيانات المحفظة بشكل صحيح
4. اختبر التبويب المختلفة
5. اختبر تحديث البيانات (سحب للأسفل للتحديث)

## استكشاف الأخطاء

### مشاكل شائعة
1. **خطأ في الاتصال بقاعدة البيانات**: تحقق من إعدادات MySQL في `config/database.php`
2. **خطأ في المصادقة**: تأكد من تشغيل `setup_auth_database.php`
3. **لا توجد بيانات**: تأكد من تشغيل `setup_portfolio_database.php`
4. **خطأ في Flutter**: تحقق من إضافة الحزم المطلوبة في `pubspec.yaml`

### التحقق من الحزم المطلوبة
تأكد من وجود هذه الحزم في `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.5
  http: ^1.1.0
  shared_preferences: ^2.2.2
```

## الخطوات التالية
1. إضافة المزيد من الرسوم البيانية
2. تطوير صفحة إضافة استثمار جديد
3. إضافة إشعارات للأرباح اليومية
4. تحسين الأداء مع التخزين المؤقت
5. إضافة دعم متعدد اللغات

---

**ملاحظة**: هذا النظام جاهز للاستخدام ويمكن توسيعه بسهولة لإضافة المزيد من الميزات.
