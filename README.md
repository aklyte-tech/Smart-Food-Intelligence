# AKFOOD – Smart Food Intelligence

An AI-powered food intelligence application built with **Flutter, Django REST Framework, SQLite, and Groq AI**. AKFOOD helps users analyse fruit quality, maintain food records, explore nutrition information, manage stored food items, and generate PDF reports.

---

## Overview

AKFOOD is a cross-platform food intelligence application with a Flutter frontend and Django backend. It combines AI-powered visual food analysis with practical food management features.

## Features

### 1. Home Dashboard
- Overview of food analysis activity.
- Quick access to application modules.
- Navigation to frequently used features.

### 2. AI Food Scanner
- Capture images using a camera or select from the gallery.
- Supports JPEG, JPG, PNG, and WEBP formats.
- Image preview before uploading.
- Multipart image upload.
- AI-powered image analysis using Groq.
- Maximum image size: 10 MB.

### 3. Analysis History
- View previously uploaded food images.
- Access saved analysis results.
- Review previous food analysis reports.

### 4. Nutrition Estimator
- Basic nutrition estimates for apple, banana, and orange.
- Displays reference nutritional information.
- Designed for general food information, not medical advice.

### 5. Smart Fridge
- Add and manage stored food items.
- Maintain item quantities.
- Enter best-before dates manually.
- Local storage on the device or browser.

### 6. Recipe Suggestions
- Enter available ingredients.
- Get simple rule-based recipe suggestions.

### 7. Analytics
- View scan statistics.
- Track analysis history.
- Review analysis statuses.

### 8. PDF Reports
- Generate PDF reports from saved scan history.
- View, print, or share reports using the platform's print/share dialog.

### 9. Profile and Account Settings
- User account management.
- Profile information.
- Authentication and account settings.

---

## Technology Stack

| Component | Technology |
|---|---|
| Mobile / Web Frontend | Flutter |
| Programming Language | Dart |
| Backend | Python, Django |
| API | Django REST Framework |
| Database | SQLite |
| AI Image Analysis | Groq API |
| Authentication | JWT |
| Image Upload | Multipart HTTP |
| PDF Generation | Dart PDF packages |

---

## Project Structure

```text
Smart-Food-Intelligence/
│
├── backend/
│   ├── config/
│   ├── core/
│   │   └── migrations/
│   ├── media/
│   ├── .env.example
│   ├── manage.py
│   └── requirements.txt
│
├── mobile_app/
│   ├── lib/
│   ├── test/
│   ├── web/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
├── .gitignore
└── README.md
```

---

## Installation and Setup

### Prerequisites

Install the following:

- Python 3.10+
- Flutter SDK
- Dart SDK (included with Flutter)
- Git
- Visual Studio Code (recommended)

### 1. Clone the Repository

```bash
git clone https://github.com/ansarkp10/Smart-Food-Intelligence.git
cd Smart-Food-Intelligence
```

### 2. Backend Setup

Open a terminal and execute:

```cmd
cd backend
python -m venv .venv
.venv\Scripts\activate
python -m pip install -r requirements.txt
```

Create your environment file:

```cmd
copy .env.example .env
notepad .env
```

Add your actual Groq API key and the required Django environment settings to `backend/.env`.

Apply database migrations:

```cmd
python manage.py migrate
```

Check the backend:

```cmd
python manage.py check
```

Start the Django development server:

```cmd
python manage.py runserver
```

Backend URL:

`http://127.0.0.1:8000/`

### 3. Flutter Setup

Open a second terminal:

```cmd
cd mobile_app
flutter pub get
```

If the Web platform folder is missing, generate it:

```cmd
flutter create --platforms=web .
```

Run Flutter analysis:

```cmd
flutter analyze
```

### 4. Run the Flutter Web Application

```cmd
flutter run -d web-server --web-port 5000 --dart-define=FREZO_API_BASE_URL=http://127.0.0.1:8000/api
```

Open the application:

`http://localhost:5000`

**Android Emulator API URL**

For an Android emulator, use:

```cmd
flutter run --dart-define=FREZO_API_BASE_URL=http://10.0.2.2:8000/api
```

---

## Image Upload Support

The scanner supports:

| Format | Supported |
|---|---|
| JPG | Yes |
| JPEG | Yes |
| PNG | Yes |
| WEBP | Yes |

The Flutter application reads selected image bytes using `XFile.readAsBytes()` and displays previews using `Image.memory`.

Image uploads use multipart bytes, supporting Flutter Web as well as native platforms without relying on `File.fromPath`.

Maximum upload size: **10 MB**.

---

## Database

AKFOOD uses **SQLite** as its database.

- No PostgreSQL configuration is required.
- Django migrations manage the database schema.
- The database file is generated locally as `backend/db.sqlite3`.

Smart Fridge data is currently stored locally on the device/browser and is not synchronized with Django.

---

## AI Food Analysis – Important Limitation

AI analysis evaluates the visible appearance of uploaded food images.

It cannot reliably detect:

- Bacteria or microorganisms.
- Harmful toxins.
- Internal spoilage that is not visible.
- Whether food is completely safe to consume.

AI-generated results should not be treated as a guarantee of food safety.

---

## Current Project Limitations

- Nutrition information is currently limited to reference estimates for apple, banana, and orange.
- Smart Fridge data is stored locally and is not synchronized with the backend.
- Recipe suggestions use simple rule-based logic.
- Nutrition estimates and recipe suggestions are not personalized medical or dietary recommendations.
- AI analysis is based on visible image characteristics only.

---

## Security

- Keep API keys and credentials inside `backend/.env`.
- Never upload `.env` files or real API keys to GitHub.
- Use `.env.example` with placeholder values.
- Do not commit local virtual environments or SQLite databases.

---

## Future Enhancements

- Expand nutrition information using a verified nutrition database.
- Cloud synchronization for Smart Fridge items.
- Improved recipe recommendations.
- Enhanced analytics and reporting.
- Additional food categories and image analysis capabilities.

---

## Developer

**K ANSAR**

GitHub: https://github.com/ansarkp100

Project Repository: https://github.com/ansarkp10/Smart-Food-Intelligence

---

*AKFOOD – Smart Food Intelligence. Making food insights smarter with AI.*
