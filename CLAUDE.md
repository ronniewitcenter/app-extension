# Claude.md 

- This file contains initial context for Claude



## Project Name
**Movie App**




## Technology Stack
**Flutter**
>**Packages:**
>-`provider`
>-`go_router`
>-`sqlite3`
>-`path`
>-`image_picker`
>-`receive_sharing_intent`

## Rules

- Respect existing coding pattern
- Never use context.watch or consumer
- Only use selector across the entire project
- Use semantics 

## Project Architecture
```bash
lib/
├── main.dart
├── models
│   └── movie
│       └── movie.model.dart
├── repositories
│   └── movie
│       └── movie.repository.dart
├── router.dart
├── screens
│   └── movie
│       ├── movie.list.screen.dart
│       └── movie.view.screen.dart
├── services
│   └── movie
│       └── movie.service.dart
├── states
│   └── movie
│       └── movie.state.dart
├── utils
│   └── db.util.dart
└── widgets
    ├── common
    │   └── page_wrapper.dart
    └── movie
        └── card
            └── movie.card.dart
```