# Skin Disease AI Platform

Graduation project, Bachelor of Artificial Intelligence Engineering, Arab International University (AIU), 2026.

A mobile platform that helps users check skin conditions with AI, talk to a medical chatbot, find clinics and book appointments. It is made of a Flutter mobile app, a Node.js backend and a set of Python AI microservices.

## Architecture

```
Flutter app (mobile-app/)
      |
      v
Node.js + Express API (backend/)  ---- MongoDB
      |
      v
Python AI services (ai-services/), one Flask app per model
```

## AI services

| Service | What it does | Model |
|---|---|---|
| `SkinDiseaseApi` | Predicts a skin disease from a photo and from symptoms written in plain text | EfficientNet-B0 (image), fine-tuned BERTweet + Random Forest (text) |
| `BloodApi` | Detects the presence of blood in a medical image | EfficientNet-B0 |
| `ChatbotApi` | Answers questions about skin diseases and treatments | Fine-tuned FLAN-T5 with FAISS retrieval over a Q&A knowledge base (all-MiniLM-L6-v2 embeddings) |
| `ToxicCommentApi` | Blocks toxic comments in the community section | TF-IDF + Logistic Regression |
| `HumanInTheLoopApi` | Re-trains the image model when new labelled images are added (human in the loop) | EfficientNet-B0 fine-tuning |

`ai-services/run_all.py` starts all services together.

## Mobile app features

- Sign up and log in (JWT)
- Skin disease check from a photo or from symptoms
- AI chatbot
- Disease library and medical blog
- Community posts and comments, with toxic-comment filtering
- Clinics and appointment booking, with a clinic page for doctors
- History of past checks

Built with Flutter, BLoC (Cubit) state management, and REST calls to the backend.

## Backend

Node.js, Express, MongoDB (Mongoose), JWT authentication, Multer for image upload. Routes: auth, profile, posts, comments, reports, blogs and diseases, clinics, appointments.

## Research

`research/` holds the notebooks and scripts used to build the models:

- `chatbot/`: NLP chatbot and expert-system experiments
- `symptom-to-disease/`: symptom-to-disease classification with TF-IDF + Random Forest, BERT + decision tree, and a small prediction API

## Not included in this repository

Trained model weights, training datasets and medical images are not in the repository because of their size (several GB) and because they are medical data. To run the AI services you need to train the models again with the notebooks in `research/`, or place your own weights in the paths that each `app.py` expects.

## Running locally

Backend:

```
cd backend
npm install
cp .env.example .env   # then fill in your own values
npm start
```

AI services (Python):

```
cd ai-services/<ServiceName>
pip install -r requirements.txt
python app.py
```

Mobile app:

```
cd mobile-app
flutter pub get
flutter run
```

The app currently calls the backend on a local network address. Change it in `mobile-app/lib/services/` to match your machine.
