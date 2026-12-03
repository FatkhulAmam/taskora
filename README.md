# TASKORA — Task Operation Risk Analytic

> Agile task management app for IT teams, with machine-learning risk prediction that flags tasks likely to slip before they do.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?logo=flask&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-F7931E?logo=scikitlearn&logoColor=white)

<!-- TODO: replace with real screenshots / a short GIF -->
<p align="center">
  <img src="docs/screenshots/dashboard.png" width="220" alt="PM dashboard" />
  <img src="docs/screenshots/task-detail.png" width="220" alt="Task detail" />
  <img src="docs/screenshots/risk-prediction.png" width="220" alt="Risk prediction result" />
</p>

## The problem

In agile IT projects, delays are usually noticed only after a sprint is already behind. Project managers track tasks, but they rarely get an early, data-driven signal of *which* tasks are at risk.

## What TASKORA does

TASKORA combines a task management app with a risk prediction model. For each task, the model estimates a risk level (**Low / Medium / High**) with a confidence score and a recommendation, and notifies the team through push notifications.

### Features

- **Role-based access** for three roles: Project Manager, Developer, and Stakeholder
- **Projects and tasks**: create and edit projects and tasks, filter by status, view task details
- **ML risk prediction** per task, with confidence score and recommendation
- **Push notifications** (FCM) when a task's risk changes
- **Team invitations**: the PM invites members by email with a role assigned up front; the invite link opens the app with the email pre-filled
- **Work hour logs** and member monitoring for the PM

## Architecture

```
┌──────────────────┐      REST (JSON)      ┌───────────────────┐
│  Flutter app     │ ────────────────────▶ │  Flask mini-API   │
│  (Android / iOS) │ ◀──────────────────── │  (PythonAnywhere) │
└────────┬─────────┘   risk + confidence   └─────────┬─────────┘
         │                                           │
         │ Auth / Firestore / FCM                    │ loads trained model
         ▼                                           ▼
┌──────────────────┐                       ┌───────────────────┐
│    Firebase      │                       │  scikit-learn     │
│  Auth, Firestore │                       │  model (.pkl)     │
│  Cloud Messaging │                       │                   │
└──────────────────┘                       └───────────────────┘
```

| Repository | Role |
|---|---|
| **taskora** (this repo) | Flutter mobile app |
| [taskora_flask](https://github.com/FatkhulAmam/taskora_flask) | Flask API that serves predictions |
| [taskora_ml](https://github.com/FatkhulAmam/taskora_ml) | Model training and evaluation |

## Machine learning

- **Dataset:** Agile project task dataset from Kaggle (features such as priority, complexity, estimated vs. actual hours, team size, sprint number, dependencies)
- **Models compared:** Random Forest, Decision Tree, and Logistic Regression
- **Output:** risk class (Low / Medium / High), confidence score, and a recommendation

<!-- TODO: add your real evaluation results, e.g. accuracy / F1 per model -->
| Model | Accuracy | F1-score |
|---|---|---|
| Random Forest | – | – |
| Decision Tree | – | – |
| Logistic Regression | – | – |

## Tech stack

- **Mobile:** Flutter, Dart
- **Backend services:** Firebase Authentication, Cloud Firestore, Firebase Cloud Messaging
- **ML API:** Python, Flask, deployed on PythonAnywhere
- **ML:** scikit-learn, pandas, Google Colab

## Getting started

### Prerequisites

- Flutter SDK (stable channel)
- A Firebase project with Authentication, Firestore, and Cloud Messaging enabled
- The [taskora_flask](https://github.com/FatkhulAmam/taskora_flask) API running locally or deployed

### Run

```bash
git clone https://github.com/FatkhulAmam/taskora.git
cd taskora
flutter pub get

# Connect your own Firebase project
dart pub global activate flutterfire_cli
flutterfire configure

flutter run
```

<!-- TODO: document where the Flask API base URL is configured (e.g. lib/core/config.dart or --dart-define) -->

## Project status

Built as an undergraduate thesis project (2026). Some settings (language, daily email summary) are intentionally marked *Coming soon* and are outside the thesis scope.

## Author

**Fatkhul Amam** — Fullstack & Mobile Developer, Yogyakarta, Indonesia
GitHub: [@FatkhulAmam](https://github.com/FatkhulAmam)
<!-- TODO: add email / LinkedIn -->
