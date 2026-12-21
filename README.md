# AKFOOD – Smart Food Intelligence

Updated Phase 9 project, delivered in the `fruit quality` folder. The product name shown inside the project is **AKFOOD**.

## Included modules
- Home dashboard
- AI Scanner (camera/gallery, JPEG/JPG/PNG/WEBP, preview, upload and Groq analysis)
- Analysis History and saved reports
- Nutrition estimator (reference estimates for apple, banana and orange; not medical advice)
- Smart Fridge (local item list with quantity and manually entered best-before date)
- Recipe ideas from entered ingredients (simple rule-based suggestions)
- Analytics (history-based scan counts and status)
- PDF Reports (generate a PDF from saved scan history)
- Profile and account settings

No admin panel is included. Database: SQLite.

## Important scanner fixes
The Flutter scanner now reads selected image bytes using `XFile.readAsBytes()` and previews with `Image.memory`, so it works on Flutter Web as well as native platforms. Upload uses multipart bytes rather than `File.fromPath`, which is not supported on web. JPEG/JPG, PNG and WEBP extensions are accepted client-side; Django accepts JPEG MIME types, PNG and WEBP. Maximum image size is 10 MB.

## Backend setup (Windows CMD)
```cmd
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
notepad .env
python manage.py migrate
python manage.py check
python manage.py runserver
```
Add your Groq API key to `backend/.env`. Never commit `.env`. SQLite database is created automatically at `backend/db.sqlite3`.

## Flutter web setup (second CMD terminal)
```cmd
cd mobile_app
flutter create --platforms=web .
flutter pub get
flutter run -d web-server --web-port 5000 --dart-define=FREZO_API_BASE_URL=http://127.0.0.1:8000/api
```
Open http://localhost:5000. For Android emulator, use `--dart-define=FREZO_API_BASE_URL=http://10.0.2.2:8000/api`.

## Flutter notes
- Run `flutter analyze`. This source package does not include generated Android/Web platform folders; generate them with Flutter CLI.
- PDF printing uses the platform print/share dialog.
- Smart Fridge items are currently stored locally on the device/browser, not synced to Django.
- Nutrition values are simple reference estimates for a few common fruits. Expand only with a verified nutrition database before presenting broader nutrition coverage.
- Recipe suggestions are starter suggestions, not personalized medical/dietary recommendations.

## Food-safety limitation
Image analysis describes visible appearance only. It cannot reliably detect bacteria, toxins, internal spoilage, or prove food is safe to eat.

flutter run:
flutter run -d web-server --web-port 5000
=======
# Smart-Food-Intelligence
