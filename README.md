# منارة الحج والعمرة

نظام إلكتروني متكامل لإدارة رحلات الحج والعمرة: تطبيق للحاج/المعتمر، تطبيق للمكاتب المعتمدة، ولوحة تحكم للإدارة، مع مساعد ذكي يعتمد على RAG.

## البنية

| المجلد | التقنية | الدور |
|---|---|---|
| `backend` | NestJS + TypeScript + PostgreSQL | واجهة البرمجة والمصادقة والحجوزات |
| `ai-service` | Python + LangChain + ChromaDB | المساعد الذكي (RAG من دليل المنصة) |
| `admin-dashboard` | React + TypeScript + Tailwind | لوحة المدير |
| `user_app` | Flutter | تطبيق المستخدم |
| `office_app` | Flutter | تطبيق المكتب |

## التشغيل السريع (Docker)

```bash
docker compose up --build
```

- API: http://localhost:3000  
- توثيق Swagger: http://localhost:3000/docs  
- المساعد الذكي: http://localhost:8000  
- لوحة الإدارة: http://localhost:5173  

قاعدة البيانات تُملأ تلقائياً ببيانات تجريبية عند أول تشغيل.

## حسابات التجربة

| الدور | البريد | كلمة المرور |
|---|---|---|
| مدير | admin@manarat.com | Admin@123 |
| حاج/معتمر | user@manarat.com | Admin@123 |
| مكتب معتمد | office@manarat.com | Admin@123 |
| مكتب بانتظار الاعتماد | pending@manarat.com | Admin@123 |

## التشغيل بدون Docker

1. شغّل PostgreSQL (أو: `docker compose up postgres -d`).
2. الخادم:

```bash
cd backend
npm install
npm run start:dev
```

3. المساعد الذكي:

```bash
cd ai-service
python -m venv .venv
.venv\Scripts\activate
python -m pip install -r requirements.txt
python -m uvicorn main:app --reload --port 8000
```

4. لوحة الإدارة:

```bash
cd admin-dashboard
npm install
npm run dev
```

النموذج التوليدي المحلي اختياري عبر [Ollama](https://ollama.com) (مثلاً `qwen2.5:7b` لدعم العربية). إن لم يكن Ollama يعمل، يجيب المساعد من المقاطع المسترجعة من الدليل دون اختلاق.

## تطبيقات Flutter

بعد تثبيت Flutter:

```bash
cd user_app
flutter create . --project-name manarat_user
flutter pub get
flutter run -d windows --dart-define=API_URL=http://localhost:3000/api
```

```bash
cd office_app
flutter create . --project-name manarat_office
flutter pub get
flutter run -d windows --dart-define=API_URL=http://localhost:3000/api
```

على محاكي أندرويد استخدم `http://10.0.2.2:3000/api`.

### خرائط Google

ضع مفتاح Maps في `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_KEY"/>
```

### الإشعارات (FCM)

الخادم يخزّن `fcmToken` عند تسجيل الدخول. اربط Firebase Cloud Messaging في مشروعي Flutter ثم أرسل الرمز مع `login` / `register`. الإشعارات داخل التطبيق تعمل عبر واجهة `/notifications` فوراً.

## سير العمل

1. يسجّل المكتب طلب انضمام من تطبيق المكتب.
2. يعتمد المدير الطلب من لوحة الإدارة (أو يرفضه/يوقفه).
3. ينشئ المكتب الباقات والفنادق والرحلات ويدير الحجوزات والفواتير.
4. يتصفح المستخدم الباقات، يقارن الأسعار، يرسل طلب حجز، ويتابع الحالة والوثائق ومواعيد السفر.
5. المساعد الذكي يجيب من ملفات `ai-service/knowledge` عبر RAG.

## واجهات API الرئيسية

- `POST /api/auth/register` — تسجيل حاج
- `POST /api/auth/register-office` — طلب مكتب
- `POST /api/auth/login`
- `GET /api/packages` و `GET /api/packages/compare?ids=`
- `POST /api/bookings` و `PATCH /api/bookings/:id/status` و `POST /api/bookings/:id/invoice`
- `POST /api/chat/ask`
- `GET /api/stats` — للمدير
- `PATCH /api/offices/:id/review` — قبول/رفض/إيقاف مكتب
- `GET /api/reviews/office/:officeId` — تقييمات مكتب (المتوسط والتوزيع والتعليقات)
- `PUT /api/reviews/office/:officeId` — إضافة/تعديل تقييم الحاج (نجوم 1–5 وتعليق) بعد قبول حجزه لدى المكتب
- `PATCH /api/reviews/:id/reply` — ردّ المكتب على تقييم
- `DELETE /api/reviews/:id` — حذف التقييم (صاحبه أو المدير)
