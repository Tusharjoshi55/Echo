# 🧠 Echo
### Offline AI Memory Assistant built with Flutter

Echo is an **offline-first AI assistant** that works like a human brain —  
it can **store**, **recall**, and **remind** information intelligently without relying on the internet.

---

## ✨ Key Features

- 🗂️ **Store Memory**  
  Save important information using natural language.

- 🔍 **Recall Memory**  
  Retrieve relevant memories using semantic similarity (MiniLM).

- ⏰ **Reminders**  
  Set reminders for specific times or days using local notifications.

- 🧠 **Intent Detection**  
  Rule-based intent system (store, recall, remember, reminder, others).

- 📡 **Fully Offline**  
  No API calls, no cloud — everything runs on-device.

- ⚡ **Fast & Lightweight**  
  Optimized with quantized TFLite models.

---

## 🛠️ Tech Stack

| Layer | Technology |
|-----|-----------|
| UI | Flutter |
| ML Model | MiniLM (TFLite – Quantized) |
| NLP | Text Embeddings + Cosine Similarity |
| Storage | Local (In-memory / local DB ready) |
| Notifications | Flutter Local Notifications |
| Platform | Android (Web/Desktop ready) |

---

## 🧠 How Echo Thinks (Brain-like Flow)

```text
User Input
   ↓
Intent Detection
   ↓
┌───────────────┐
│ Store Memory  │
│ Recall Memory │
│ Set Reminder  │
└───────────────┘
   ↓
Embedding + Similarity
   ↓
Smart Response
