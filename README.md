# Brick Breaker Game

A modern Brick Breaker game built with Flutter and the Flame game engine, featuring Clean Architecture, Supabase integration for user authentication and game data, and a retro arcade visual style.

## Table of Contents
- [Features](#features)
- [Technologies Used](#technologies-used)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Setup](#setup)
  - [Supabase Configuration](#supabase-configuration)
  - [Running the Application](#running-the-application)
- [How to Play](#how-to-play)
- [Future Enhancements](#future-enhancements)
- [Credits](#credits)

## Features
- **Classic Brick Breaker Mechanics**: Ball, paddle, and bricks implemented using native Flame components.
- **Power-ups**:
  - **Positive**: Ball fast/slow, paddle long/short, fire ball (passes through bricks), extra ball (adds another ball), bottom shield (blocks ball from falling).
  - **Negative (Implemented)**: Inverted controls (paddle movement reversed), heavy ball (slower, passes through bricks).
- **Scoring System**: Basic scoring with points for breaking bricks.
- **Limited Lives**: Players start with 3 lives.
- **Difficulty Levels**: Supports 5 progressive levels with increasing brick density.
- **Game States & Overlays**:
  - `Initial`: Start screen with instructions.
  - `Playing`: Active gameplay.
  - `Paused`: Game paused screen.
  - `Level Won`: Displayed after clearing a level.
  - `Game Over`: Displayed when all lives are lost.
  - `Final Victory`: Displayed after completing all levels.
- **Input Handling**: Paddle movement via drag gestures (touch/mouse) and keyboard arrow keys. Pause/Resume functionality with a dedicated button and 'P' key.
- **Audio Integration**: Background music and sound effects for key game events (brick impact, power-up collection, losing a life).
- **Supabase Integration**:
  - User Authentication: Registration, login, and logout.
  - Game Data Storage: Saves game results (score, level, win/loss status) per user.
  - Future: Leaderboard and individual statistics (setup in service, but UI not yet implemented).
- **Responsive UI**: Designed to adapt to various mobile screen sizes, avoiding overflow.
- **Retro Arcade Visuals**: Coordinated color palette and Google Fonts (`Press Start 2P`) for a modern retro feel.
- **Clean Architecture**: Clear separation of UI, domain, data, and external services layers for maintainability and testability.
- **Modular & Testable Code**: Codebase designed for easy maintenance and extension, with basic unit tests for services.

## Technologies Used
- **Flutter 3.x**: UI toolkit for building natively compiled applications.
- **Flame 1.x**: A minimalist 2D game engine for Flutter.
- **Google Fonts**: For custom retro-style typography (`Press Start 2P`).
- **flutter_animate**: For smooth UI animations in overlays.
- **supabase_flutter**: Official Supabase client for Dart/Flutter for backend services.
- **audioplayers**: For playing audio (background music and sound effects).

## Project Structure
The project follows a Clean Architecture pattern to ensure separation of concerns:

```
lib/
├── core/                  # Core utilities, constants, exceptions, etc.
├── features/
│   └── brick_breaker_game/
│       ├── data/          # Data sources (Supabase), repositories implementations, services (AudioService).
│       │   ├── services/
│       │   │   ├── audio_service.dart
│       │   │   ├── supabase_auth_service.dart
│       │   │   └── supabase_game_service.dart
│       │   └── models/    # Data models (e.g., for Supabase interaction)
│       ├── domain/        # Business logic, entities, use cases, repository interfaces.
│       │   ├── enums/
│       │   │   ├── game_state.dart
│       │   │   └── power_up_type.dart
│       │   └── entities/
│       │   └── repositories/
│       │   └── usecases/
│       └── presentation/  # UI layer (widgets, pages, components, overlays).
│           ├── components/
│           │   ├── ball.dart
│           │   ├── bottom_shield.dart
│           │   ├── brick.dart
│           │   └── paddle.dart
│           ├── pages/
│           │   ├── brick_breaker_game_page.dart
│           │   ├── login_screen.dart
│           │   └── registration_screen.dart
│           └── widgets/
│               └── overlays/
│                   ├── final_victory_overlay.dart
│                   ├── game_over_overlay.dart
│                   ├── initial_overlay.dart
│                   ├── level_won_overlay.dart
│                   └── paused_overlay.dart
├── main.dart              # Application entry point, Supabase initialization, and authentication flow.
└── shared/                # Reusable widgets, services, or models across features.
```

## Getting Started

### Prerequisites
- Flutter SDK installed (version 3.x or higher).
- A Supabase project set up.

### Setup
1.  **Clone the repository (if applicable) or navigate to the project directory**:
    ```bash
    cd C:\Users\acer\NuevaCarpeta\brick_breaker_game
    ```
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

### Supabase Configuration
1.  **Get your Supabase credentials**:
    - Go to your Supabase project dashboard.
    - Navigate to `Project Settings` -> `API`.
    - Copy your `Project URL` and `anon public` key.

2.  **Update `lib/main.dart`**:
    - Open `C:\Users\acer\NuevaCarpeta\brick_breaker_game\lib\main.dart`.
    - Replace `'YOUR_SUPABASE_URL'` with your actual Supabase Project URL.
    - Replace `'YOUR_SUPABASE_ANON_KEY'` with your actual Supabase `anon public` key.

    ```dart
    await Supabase.initialize(
      url: 'YOUR_SUPABASE_URL', // e.g., 'https://abcde12345.supabase.co'
      anonKey: 'YOUR_SUPABASE_ANON_KEY', // e.g., 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
    );
    ```

3.  **Set up Supabase Database Tables**:
    - In your Supabase project dashboard, go to `Table Editor`.
    - **`game_results` table**:
      - Create a new table named `game_results`.
      - Add the following columns:
        - `id`: `uuid` (Primary Key, Default Value: `gen_random_uuid()`)
        - `user_id`: `uuid` (Foreign Key to `auth.users.id`)
        - `score`: `int8`
        - `level`: `int4`
        - `won`: `boolean`
        - `created_at`: `timestamptz` (Default Value: `now()`)
    - **`profiles` table (Optional, for Leaderboard usernames)**:
      - Create a new table named `profiles`.
      - Add the following columns:
        - `id`: `uuid` (Primary Key, Foreign Key to `auth.users.id`)
        - `username`: `text` (Unique)
      - You might want to set up Row Level Security (RLS) policies for these tables to control access.

### Audio Assets
1.  **Prepare your audio files**:
    - Obtain `.mp3` files for background music, brick hit sound, power-up collection sound, and lose life sound.
2.  **Place audio files**:
    - Put your `.mp3` files into the `assets/audio/` directory:
      - `assets/audio/bgm.mp3` (for background music)
      - `assets/audio/brick_hit.mp3` (for brick impact sound)
      - `assets/audio/power_up.mp3` (for power-up collection sound)
      - `assets/audio/lose_life.mp3` (for losing a life sound)

### Running the Application
```bash
flutter run
```

## How to Play
- **Movement**:
  - **Keyboard**: Use the `Left Arrow` and `Right Arrow` keys to move the paddle.
  - **Touch/Mouse**: Drag the paddle horizontally.
- **Pause/Resume**: Press the `P` key or click the "Pause" button in the top-left corner.
- **Objective**: Break all the bricks to clear the level. Don't let the ball fall off the bottom of the screen!
- **Power-ups**: Catch falling power-ups to gain temporary advantages or disadvantages.

## Future Enhancements
- **Implement actual restart logic**: For `GameOverOverlay` and `FinalVictoryOverlay`.
- **Implement remaining power-up effects**: Fully flesh out all power-up behaviors.
- **Implement responsive layout**: Further refine UI scaling and positioning for diverse screen sizes.
- **Add comprehensive tests**: Expand unit and widget tests for all components and services.
- **Leaderboard and User Statistics UI**: Create dedicated screens to display global leaderboards and individual player statistics from Supabase.
- **Level Design**: More complex and varied level layouts.
- **Score Multipliers & Time Bonuses**: Implement detailed scoring logic.
- **Visual Feedback**: Add particle effects, animations for power-ups, etc.
- **User Profiles**: Allow users to manage their profiles (e.g., change username).
- **OAuth Integration**: Implement Google or other OAuth providers for Supabase authentication.

## Credits
- Built with Flutter and Flame.
- Backend powered by Supabase.
- Google Fonts for `Press Start 2P`.
- `flutter_animate` for animations.
- `audioplayers` for audio playback.