# Flutter Full-Stack Task

## Описание

Упрощённая версия приложения учёта рабочего времени.

### Реализованный функционал

- **Авторизация**
- **Управление сменами**
- **История смен**
- **Состояния загрузки**
- **Локальное хранение**

### Структура проекта

```
lib/
├── data/                    # Слой данных
│   ├── models/             # Модели данных (DTO)
│   ├── repositories/       # Реализации репозиториев
│   └── services/           # API сервисы
├── domain/                 # Бизнес-логика
│   ├── entities/           # Сущности домена
│   ├── repositories/       # Интерфейсы репозиториев
│   └── usecases/          # Use cases
└── presentation/           # UI слой
    ├── bloc/              # BLoC для управления состоянием
    ├── screens/           # Экраны приложения
    └── widgets/           # Переиспользуемые виджеты
```



### Эндпоинты

- `POST /api/auth/login` - Авторизация пользователя
- `POST /api/auth/register` - Регистрация нового пользователя
- `POST /api/shifts/start` - Начать смену
- `PATCH /api/shifts/finish` - Завершить смену
- `GET /api/shifts` - Получить все смены пользователя
- `GET /api/shifts/active` - Получить активную смену

### Тестовый аккаунт

- **Email**: test@user.com
- **Пароль**: test1234

## Запуск проекта

### Backend (Mock API Server)

```bash
cd backend
npm install
npm start
```

Сервер запустится на `http://localhost:3000`

### Flutter App

```bash
flutter pub get
flutter run
```



### Используемые технологии

- **Flutter 3.0+** 
- **Flutter Bloc**
- **Dio**
- **SharedPreferences**
- **Express.js**
- **Node.js**
