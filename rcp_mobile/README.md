# System Czasu Pracy - Aplikacja Mobilna

Aplikacja mobilna Flutter do zarządzania czasem pracy pracowników.

## Funkcje

- ✅ Logowanie i autoryzacja
- ✅ Check-in / Check-out (wejście/wyjście)
- ✅ Podgląd obecności
- ✅ Statystyki czasu pracy z wykresami
- ✅ Profil użytkownika
- ✅ Wsparcie dla wielu ról (EMPLOYEE, MANAGER, ACCOUNTANT, OWNER, SUPER_ADMIN)
- ✅ Architektura multi-tenant

## Technologie

- Flutter 3.10+
- Provider (zarządzanie stanem)
- HTTP (komunikacja z API)
- FL Chart (wykresy)
- Intl (formatowanie dat)
- Shared Preferences (lokalne przechowywanie danych)

## Instalacja

1. Upewnij się, że masz zainstalowany Flutter:
```bash
flutter --version
```

2. Zainstaluj zależności:
```bash
cd rcp_mobile
flutter pub get
```

3. Uruchom backend (w osobnym terminalu):
```bash
cd ../rcp-backend
npm run dev
```

4. Uruchom aplikację mobilną:
```bash
flutter run
```

## Konfiguracja

Domyślnie aplikacja łączy się z backendem na `http://localhost:3000/api`.

Aby zmienić adres API, edytuj plik `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

## Struktura projektu

```
lib/
├── main.dart                 # Punkt wejścia aplikacji
├── models/                   # Modele danych
│   ├── user.dart
│   ├── attendance.dart
│   ├── leave.dart
│   ├── tenant.dart
│   └── statistics.dart
├── providers/                # Zarządzanie stanem (Provider)
│   ├── auth_provider.dart
│   └── attendance_provider.dart
├── screens/                  # Ekrany aplikacji
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── attendance_screen.dart
│   ├── statistics_screen.dart
│   └── profile_screen.dart
├── services/                 # Serwisy API
│   └── api_service.dart
└── widgets/                  # Komponenty wielokrotnego użytku
```

## Ekrany

### 1. Ekran logowania
- Logowanie przez email i hasło
- Walidacja formularza
- Obsługa błędów

### 2. Ekran główny
- Przycisk check-in/check-out
- Podsumowanie dzisiejszego czasu pracy
- Lista ostatnich obecności
- Menu nawigacyjne

### 3. Ekran obecności
- Lista wszystkich obecności
- Filtrowanie po datach
- Szczegóły każdej obecności (check-in, check-out, czas pracy)

### 4. Ekran statystyk
- Suma godzin pracy
- Liczba dni pracy
- Wykres godzin pracy dziennie
- Wybór zakresu dat

### 5. Ekran profilu
- Informacje o użytkowniku
- Rola w systemie
- Wylogowanie

## Testowanie

Aby przetestować aplikację, możesz użyć danych testowych z seedera backendu:

```
Email: employee@example.com
Hasło: password123
```

## Budowanie na produkcję

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Troubleshooting

### Problem z połączeniem do backendu

Jeśli używasz emulatora Android, użyj adresu `10.0.2.2` zamiast `localhost`:

```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

Dla iOS Simulator użyj `localhost` lub rzeczywistego adresu IP komputera.

### Problemy z datami w języku polskim

Upewnij się, że zainstalowałeś pakiet `intl` i zainicjalizowałeś formatowanie dat:

```dart
await initializeDateFormatting('pl_PL', null);
```

## Licencja

MIT
