# Plantora Q&A Chatbot — OpenAI Edition

A Flutter chatbot powered by the OpenAI API (GPT-4o-mini by default).

---

## Quick Setup

### 1. Add your OpenAI API key

Open `lib/services/openai_service.dart` and replace the placeholder:

```dart
static const String _apiKey = 'YOUR_OPENAI_API_KEY';
```

Get your key at: https://platform.openai.com/api-keys

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run the app

```bash
flutter run
```

---

## Project Structure

```
lib/
├── main.dart                     # App entry point & theme
├── models/
│   └── chat_message.dart         # ChatMessage model
├── screens/
│   └── chat_screen.dart          # Main chat UI
├── services/
│   └── openai_service.dart       # OpenAI API integration
└── widgets/
    ├── message_bubble.dart       # Individual message bubble
    └── typing_indicator.dart     # Animated "..." indicator
```

---

## Changing the AI Model

In `openai_service.dart`, change `_model`:

| Model         | Speed   | Quality  | Cost    |
|---------------|---------|----------|---------|
| `gpt-4o-mini` | Fast    | Good     | Cheap   |
| `gpt-4o`      | Medium  | Excellent| Higher  |
| `gpt-3.5-turbo` | Fast  | OK       | Cheapest|

---

## Customising the System Prompt

Edit `_systemPrompt` in `openai_service.dart` to change the assistant's personality, expertise, or language.

---

## Features

- ✅ Full conversation history (multi-turn Q&A)
- ✅ Suggested quick questions on start screen
- ✅ Animated typing indicator while waiting
- ✅ Timestamps on every message
- ✅ Long-press any message to copy it
- ✅ Clear chat with confirmation dialog
- ✅ Friendly error messages (401, 429, network)
- ✅ Send via Enter key or send button
- ✅ Keyboard-aware layout (no overlap)
