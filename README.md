# AI Vehicle Diagnostic System

Flutter mobile application and Django website/API for diagnosing engine sounds and connecting vehicle owners with service workers.

## Structure

```text
app/                      Flutter application
  lib/User/               Vehicle owner screens and audio prediction
  lib/Worker/             Worker profiles, service requests, chat and billing
  lib/main.dart           Backend IP connection screen
  assets/                 Application images
  android/, ios/, ...     Flutter platform projects
site/                     Django website and mobile API
  manage.py               Django management commands
  vehicleds/              Settings, URL routing and server entry points
  myapp/                  Models, views, API routes and prediction code
  myapp/migrations/       Database schema migrations
  myapp/static/           Website CSS, JavaScript, images and vendor assets
  myapp/*.pkl             Trained classifier, scaler and label encoders
  myapp/cnn_model.keras   Additional CNN model
  templates/              Admin website and password recovery pages
```

The active audio endpoint uses `myapp/predict_function_final.py` and its three `.pkl` model artifacts. Other training/prediction scripts are retained for reference; some contain paths from the original Windows machine.

## Run the website/API locally

Use Python 3.12 (the original local environment version).

```sh
cd site
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
cp .env.example .env
python manage.py migrate
python manage.py createsuperuser
python manage.py shell -c "from django.contrib.auth.models import Group; [Group.objects.get_or_create(name=n) for n in ['Admin', 'User', 'Worker']]"
python manage.py runserver 0.0.0.0:8000
```

Set a persistent `DJANGO_SECRET_KEY` in `.env` using the output of `python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"`. A temporary key is generated if omitted, which resets sessions after a server restart. SQLite is the default; to use MySQL, install `mysqlclient` and configure the `DB_*` variables.

Open `http://127.0.0.1:8000/myapp/logins/` for the custom admin website or `/admin/` for Django admin. Add the administrator to the `Admin` group for the custom website. Configure a Google API key for the chatbot. Password recovery emails print to the terminal by default; set `EMAIL_BACKEND=django.core.mail.backends.smtp.EmailBackend` and the email variables to enable Gmail SMTP.

## Run the Flutter app

Install Flutter with Dart compatible with `app/pubspec.yaml`.

```sh
cd app
flutter pub get
flutter run
```

Enter the computer's LAN IP address on the app's connection screen. It connects to `http://<IP>:8000`. Add that IP to `DJANGO_ALLOWED_HOSTS` in `site/.env`, restart Django, and keep the phone and computer on the same network. Android Emulator can use `10.0.2.2` (also allow it in Django). Generated platform files and local SDK paths are recreated by Flutter.

## Data and repository contents

Source code, website assets, Flutter assets and existing trained models are included. Local databases, user photos/proofs/uploads, recordings, virtual environments, build output and large dataset ZIP archives are excluded. Keep datasets separately and restore the paths expected by the training scripts if retraining. Optional training dependencies are in `site/requirements-training.txt`.

Dependencies were recorded from the original environment. Installation and full runtime compatibility need verification on a clean machine; existing model artifacts may require their original training library versions. This repository upload does not deploy the website. The Django application requires a server and cannot run on GitHub Pages.

## Existing limitations

This is a development project. Review authentication, authorization and CSRF handling before production deployment; several inherited views require changes. Some legacy training scripts use absolute Windows paths. The original Flutter template widget test may also need updating to match the app.
