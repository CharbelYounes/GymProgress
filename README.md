# GymProgress

GymProgress is a comprehensive, cross-platform fitness application designed to help users track their health metrics and receive AI-driven nutritional guidance.

## Software Stack

This project utilizes a modern, robust software stack centered around the **Flutter** framework and **Dart** language, enabling a high-performance, cross-platform experience with a rich Material 3 UI. The backend is powered by **Firebase**, specifically leveraging **Firebase Authentication** for secure user session management and **Cloud Firestore** for scalable NoSQL data storage. A standout feature is the integration of cutting-edge Artificial Intelligence; the application communicates with the **Google Gemini API** (utilizing the `gemini-3-flash-preview` model) via the `http` package to provide personalized, AI-driven diet plans. To ensure a seamless user experience, `shared_preferences` is used for local data caching, while `flutter_dotenv` manages sensitive API keys. The presentation layer is further enhanced by specialized libraries like `fl_chart` for fitness data visualization and `flutter_markdown`, which transforms raw AI responses into beautifully structured, readable meal plans.

## Project Structure

The project’s architecture follows a clean, modular structure designed for maintainability and scalability. The entry point in `lib/main.dart` implements an **AuthWrapper** that manages top-level navigation, directing users to either the signup flow or the `MainDashboardPage` based on their real-time authentication state. The codebase is logically divided into functional directories: `lib/pages/` contains the primary screens, including a dedicated `dashboard/` folder for core features like the `DietPlanner` and `WorkOut` modules. Reusable UI components are centralized in `lib/widgets/` to maintain design consistency, while `lib/firebase_services/` abstracts all backend logic. Data integrity is managed in `lib/model/`, which houses data structures and services like `PrefsService`. This separation of concerns—UI in pages, logic in services, and data in models—along with a structured `assets/` folder for custom "Poppins" typography, reflects professional Flutter development standards.

## Demo Video

[![GymProgress Demo Video](https://img.youtube.com/vi/JFNjfAKdY8E/0.jpg)](https://www.youtube.com/watch?v=JFNjfAKdY8E)

## Getting Started

1. **Clone the repository.**
2. **Setup Firebase**: Add your `google-services.json` to `android/app/`.
3. **Environment Variables**: Create a `.env` file in the root directory and add your Gemini API Key:
   ```env
   API_KEY=your_gemini_api_key_here
   ```
4. **Install Dependencies**:
   ```sh
   flutter pub get
   ```
5. **Run the App**:
   ```sh
   flutter run
   ```
