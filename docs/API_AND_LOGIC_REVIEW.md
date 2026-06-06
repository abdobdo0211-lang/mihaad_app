# مراجعة API واللوجك بين Flutter والباك إند

## الخلاصة

التطبيق يستخدم `ApiClient` مباشرة في الشاشات الحالية، بينما الباك إند يوفر REST API تحت `/api` مع تحقق Zod لكل payload. تم ضبط Payloads الإضافة/التعديل الأساسية في Flutter لتطابق العقود الحالية في الباك قدر الإمكان من النموذج المختصر الموجود في الواجهة.

## الأزرار الأساسية في Flutter

| الشاشة | الزر | ما يفعله في Flutter | Endpoint |
|---|---|---|---|
| Splash | تلقائي | يسترجع الجلسة من secure storage ثم يفتح اللوحة أو صفحة الهبوط | local session |
| Landing | دخول لوحة الإدارة | يفتح شاشة تسجيل الدخول | local navigation |
| Login | دخول لوحة الإدارة | يرسل البريد وكلمة المرور ويحفظ access token | `POST /auth/login` |
| Dashboard | تحديث | يعيد تحميل مؤشرات اللوحة | `GET /dashboard/stats` |
| أي قائمة Directory | تحديث | يعيد تحميل بيانات القائمة | `GET /children`, `/sections`, `/employees`, `/transactions`, `/subscriptions` |
| الأطفال | إضافة طفل / حفظ | ينشئ طفلًا مختصرًا بالاسم والهاتف مع `fatherName` افتراضي | `POST /children` |
| الأطفال | تعديل بيانات الطفل | يحدّث الاسم والهاتف للطفل المختار | `PUT /children/{id}` |
| الفصول | إضافة فصل / حفظ | ينشئ فصلًا باسم وملاحظات اختيارية | `POST /sections` |
| الموظفون | إضافة موظف / حفظ | ينشئ موظفًا باسم ومسمى وظيفي مع راتب 0 وتاريخ تعيين اليوم | `POST /employees` |
| المالية | إضافة حركة / حفظ | ينشئ حركة دخل نقدية بتصنيف عام | `POST /transactions` |
| الاشتراكات | إضافة اشتراك / حفظ | ينشئ اشتراكًا شهريًا نقديًا لمدة 30 يوم | `POST /subscriptions` |
| الحضور | تحديث سجلات الحضور | يعيد تحميل حضور الأطفال أو الموظفين | `GET /attendance/children`, `GET /attendance/employees` |
| القائمة الجانبية/المزيد | تسجيل خروج | يستدعي logout ثم يمسح الجلسة محليًا | `POST /auth/logout` |

## أهم اختلافات كانت موجودة

- الطفل: Flutter كان يرسل `guardianPhone`، والباك يحتاج `fatherName` و`phone`.
- الفصل: Flutter كان يرسل `capacity`، والباك لا يملك هذا الحقل في `Section`.
- الموظف: Flutter كان يرسل الاسم والمسمى فقط، والباك يحتاج `baseSalary` و`hireDate`.
- الحركة المالية: Flutter كان يرسل `title`، والباك يحتاج `description`, `category`, `paymentMethod`.
- الاشتراك: Flutter كان يرسل `totalAmount`، والباك يحتاج `price`, `startDate`, `endDate`, `paymentMethod`.
- نسبة الحضور: الباك يعيدها أحيانًا كنص مثل `92.0%`، وتم ضبط القراءة في Flutter.

## تجهيز Google Play

- تم تغيير `applicationId` و`namespace` من `com.example.mihaad_app` إلى `com.madaarik.mihaad`.
- تم نقل اسم التطبيق إلى `@string/app_name`.
- تم تجهيز release signing ليستخدم `android/key.properties` عند وجوده.
- تم تحديث سكربت release لبناء `AAB` بجانب `APK`.

## المتبقي قبل النشر

- إنشاء keystore حقيقي ووضع `android/key.properties` محليًا وعدم رفعه إلى Git.
- مراجعة النصوص العربية المشوهة في ملفات Dart/JS لأنها تؤثر على تجربة المستخدم.
- إضافة نماذج تفصيلية بدل نموذج الحقلين المختصر للفصول والموظفين والاشتراكات.
- ربط check-in/check-out الحقيقي بدل عرض قوائم الحضور فقط.
- اختبار تكامل فعلي ضد قاعدة بيانات MySQL وباك شغال.
