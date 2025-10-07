# Инструкции по запуску

## Предварительные требования

- Flutter SDK 3.0+ (см. инструкцию по установке ниже)
- Node.js 16+
- npm или yarn

## Установка Flutter (если не установлен)

### macOS
```bash
# Установка через Homebrew
brew install flutter

# Или скачать с официального сайта
# https://flutter.dev/docs/get-started/install/macos
```

### Проверка установки
```bash
flutter doctor
```

### Настройка PATH (если нужно)
```bash
export PATH="$PATH:/path/to/flutter/bin"
```

## Запуск проекта

### 1. Запуск Backend сервера

```bash
# Перейти в папку backend
cd backend

# Установить зависимости
npm install

# Запустить сервер
npm start
```

Сервер запустится на `http://localhost:3000`

### 2. Запуск Flutter приложения

```bash
# Вернуться в корневую папку проекта
cd ..

# Установить зависимости Flutter
flutter pub get

# Запустить приложение на macOS
flutter run -d macos

# Или запустить на веб-платформе
flutter run -d chrome

# Или запустить на подключенном устройстве
flutter run
```

## Тестирование

### Тестовый аккаунт
- **Email**: test@user.com
- **Пароль**: test1234

### Функционал для тестирования

1. **Авторизация**
   - Вход с тестовым аккаунтом
   - Регистрация нового пользователя

2. **Управление сменами**
   - Начало новой смены
   - Завершение смены с отчётом
   - Просмотр активной смены

3. **История**
   - Просмотр всех смен
   - Обновление списка (pull-to-refresh)

## API Endpoints

- `POST /api/auth/login` - Авторизация
- `POST /api/auth/register` - Регистрация
- `POST /api/shifts/start` - Начать смену
- `PATCH /api/shifts/finish` - Завершить смену
- `GET /api/shifts` - Получить смены
- `GET /api/shifts/active` - Получить активную смену
- `GET /api/health` - Проверка здоровья сервера

## Структура данных

### User
```json
{
  "id": "string",
  "email": "string",
  "name": "string"
}
```

### Shift
```json
{
  "id": "string",
  "userId": "string",
  "startTime": "ISO 8601 string",
  "endTime": "ISO 8601 string | null",
  "status": "active | finished",
  "report": "string | null"
}
```

### Auth Result
```json
{
  "user": "User object",
  "token": "string"
}
```
