# SpendWise – Arhitektura aplikacije

## 1. Arhitekturna zasnova

SpendWise je mobilna aplikacija, razvita z ogrodjem Flutter in programskim jezikom Dart.

Za avtentikacijo, spletne storitve in podatkovno bazo uporablja platformo Supabase.

Aplikacija je razdeljena na tri logične plasti:

- Predstavitvena plast.
- Plast poslovne logike.
- Podatkovna plast.

## 2. Arhitekturni diagram

```mermaid
flowchart TD
    A["Uporabnik"]
    B["Flutter uporabniški vmesnik"]
    C["Poslovna logika in podatkovni modeli"]
    D["AuthService in FinanceService"]
    E["Supabase Flutter SDK"]
    F["Supabase Auth"]
    G["Supabase REST API"]
    H[("PostgreSQL - RLS")]

    A --> B
    B --> C
    B --> D
    C --> D
    D --> E
    E --> F
    E --> G
    G --> H
```

## 3. Predstavitvena plast

Uporabniški vmesnik je izdelan v Flutterju z uporabo Material UI.

Implementirani zasloni:

- LoginScreen – prijava uporabnika.
- RegisterScreen – registracija uporabnika.
- HomeScreen – nadzorna plošča in navigacija.
- TransactionsScreen – upravljanje transakcij.
- BudgetScreen – upravljanje mesečnih proračunov.
- StatisticsScreen – pregled finančne statistike.
- GoalsScreen – upravljanje varčevalnih ciljev.

Za navigacijo med glavnimi funkcionalnostmi se uporablja spodnja navigacijska vrstica.

## 4. Poslovna logika

Poslovna logika vključuje:

- Validacijo uporabniških vnosov.
- Izračun skupnih prihodkov in odhodkov.
- Izračun trenutnega finančnega stanja.
- Filtriranje transakcij po mesecih.
- Združevanje odhodkov po kategorijah.
- Spremljanje mesečnih proračunov.
- Izračun napredka varčevalnih ciljev.
- Ugotavljanje doseženih in preseženih omejitev porabe.

Razred FinanceCalculator vsebuje pomožne funkcije za finančne izračune.

Razred Formatters skrbi za oblikovanje denarnih zneskov in datumov.

## 5. Podatkovna plast

Za komunikacijo s spletno storitvijo se uporablja Supabase Flutter SDK.

Podatki se shranjujejo v relacijski podatkovni bazi PostgreSQL.

### AuthService

Odgovoren je za avtentikacijo uporabnikov in komunikacijo s Supabase Auth.

### FinanceService

Odgovoren je za pridobivanje in spreminjanje finančnih podatkov prek Supabase API.

### SupabaseConfig

Vsebuje konfiguracijo povezave s projektom Supabase.

## 6. Struktura izvorne kode

```text
lib/
├── main.dart
├── models/
│   ├── budget.dart
│   ├── category.dart
│   ├── savings_goal.dart
│   └── transaction.dart
├── screens/
│   ├── budget_screen.dart
│   ├── goals_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── statistics_screen.dart
│   └── transactions_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── finance_service.dart
│   └── supabase_config.dart
└── utils/
    ├── finance_calculator.dart
    └── formatters.dart

test/
├── unit/
└── widget/

.github/
└── workflows/
    └── flutter-ci.yml
```

## 7. Razvojna orodja

- Flutter in Dart.
- Visual Studio Code.
- Android SDK in Gradle.
- Supabase in PostgreSQL.
- Git in GitHub.
- GitHub Actions.
- Flutter Test.

## 8. Varnost

Avtentikacija uporabnikov se izvaja prek Supabase Auth.

Na vseh štirih aplikacijskih tabelah je omogočen Row Level Security (RLS).

Varnostne politike omejujejo dostop na podlagi identifikatorja prijavljenega uporabnika.

Odjemalska aplikacija uporablja javni ključ Supabase. Zasebni servisni ključi niso namenjeni vključevanju v odjemalsko aplikacijo ali javni repozitorij.

## 9. Testiranje in gradnja

Implementiranih je 27 enotskih in 15 Widget testov.

GitHub Actions je konfiguriran za:

- Statično analizo kode.
- Izvajanje avtomatiziranih testov.
- Gradnjo Android APK.
- Shranjevanje APK kot artefakta.

## 10. Trenutno stanje

Arhitektura je implementirana v delujočem prototipu. Aplikacija omogoča avtentikacijo, spletno komunikacijo, shranjevanje finančnih podatkov in izvajanje ključnih poslovnih funkcionalnosti.

V nadaljnjem razvoju je predvidena razširitev testiranja, izboljšanje uporabniškega vmesnika in preverjanje delovanja na fizičnih mobilnih napravah.