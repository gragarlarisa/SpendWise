# SpendWise 💜

## Aplikacija za upravljanje osebnih financ

SpendWise je mobilna aplikacija, namenjena preprostemu spremljanju osebnih prihodkov, odhodkov, mesečnih proračunov in varčevalnih ciljev.

Projekt nastaja v okviru predmeta **Razvoj vseprisotnih informacijskih rešitev (RVIR)** v študijskem letu 2026/2027.

## Trenutno stanje projekta

Projekt je v fazi delujočega prototipa. Implementirane so ključne poslovne funkcionalnosti, navigacija, povezava s podatkovno bazo, avtentikacija uporabnikov in avtomatizirano testiranje.

## Implementirane funkcionalnosti

- [x] Registracija in prijava uporabnika.
- [x] Odjava uporabnika.
- [x] Navigacija med zasloni.
- [x] Nadzorna plošča s pregledom finančnega stanja.
- [x] Dodajanje, urejanje in brisanje transakcij.
- [x] Razvrščanje transakcij po kategorijah.
- [x] Upravljanje mesečnih proračunov.
- [x] Mesečna statistika prihodkov in odhodkov.
- [x] Upravljanje varčevalnih ciljev.
- [x] Spremljanje napredka varčevanja.
- [x] Opozorila ob doseganju proračunskih omejitev.
- [x] Integracija podatkovne baze Supabase.
- [x] Zaščita uporabniških podatkov z RLS.
- [x] Avtomatizirano testiranje.
- [x] Lokalna gradnja Android APK.
- [x] Konfiguracija CI/CD procesa.

## Uporabljene tehnologije

| Tehnologija | Namen |
|---|---|
| Flutter | Razvoj mobilne aplikacije |
| Dart | Programski jezik |
| Material UI | Uporabniški vmesnik |
| Supabase Auth | Avtentikacija uporabnikov |
| Supabase API | Komunikacija s podatkovno bazo |
| PostgreSQL | Shranjevanje podatkov |
| Row Level Security | Nadzor dostopa do podatkov |
| Flutter Test | Avtomatizirano testiranje |
| Git in GitHub | Upravljanje izvorne kode |
| GitHub Actions | Avtomatizirano testiranje in gradnja |
| Gradle | Gradnja Android aplikacije |

## Arhitektura

Aplikacija uporablja tri logične plasti:

1. Predstavitvena plast – uporabniški vmesnik, zasloni in navigacija.
2. Poslovna logika – finančni izračuni, validacija podatkov in spremljanje proračunov.
3. Podatkovna plast – komunikacija s Supabase in PostgreSQL.

### Struktura izvorne kode

- `lib/models/` – podatkovni modeli.
- `lib/screens/` – uporabniški zasloni.
- `lib/services/` – avtentikacija in komunikacija s Supabase.
- `lib/utils/` – finančni izračuni in oblikovanje podatkov.
- `lib/main.dart` – vstopna točka aplikacije.
- `test/unit/` – enotski testi.
- `test/widget/` – testi uporabniškega vmesnika.
- `.github/workflows/` – konfiguracija CI/CD.
- `dokumentacija/` – projektna dokumentacija.

## Podatkovna baza in spletna komunikacija

Aplikacija uporablja Supabase kot zaledno storitev in PostgreSQL kot podatkovno bazo.

Implementirane podatkovne tabele:

- `kategorija`
- `transakcija`
- `proracun`
- `varcevalni_cilj`

Uporabniški računi se upravljajo prek Supabase Auth.

Na vseh štirih tabelah je omogočen Row Level Security (RLS). Varnostne politike omejujejo dostop do podatkov glede na identifikator prijavljenega uporabnika.

## Opozorila o porabi

Aplikacija spremlja porabo glede na mesečne proračune:

- Pod 80 % – običajno stanje.
- Od 80 % do 100 % – opozorilo o približevanju omejitvi.
- Nad 100 % – opozorilo o prekoračitvi proračuna.

## Zagon projekta

### Predpogoji

- Flutter SDK 3.47.7.
- Git.
- Google Chrome za spletni zagon.
- Android SDK za gradnjo Android aplikacije.
- Dostop do konfiguriranega projekta Supabase.

### Namestitev

```bash
git clone https://github.com/gragarlarisa/SpendWise.git
cd SpendWise
flutter pub get
```

### Zagon v brskalniku

```bash
flutter run -d chrome
```

### Zagon na mobilni napravi

```bash
flutter run
```

## Avtomatizirano testiranje

Projekt vsebuje 42 avtomatiziranih testov.

| Testna datoteka | Vrsta | Število testov |
|---|---|---:|
| finance_calculator_test.dart | Enotski | 12 |
| formatters_test.dart | Enotski | 8 |
| transaction_test.dart | Enotski | 7 |
| login_screen_test.dart | Widget | 5 |
| register_screen_test.dart | Widget | 5 |
| transactions_screen_test.dart | Widget | 5 |
| **Skupaj** | | **42** |

### Izvajanje testov

```bash
flutter test
```

### Statična analiza

```bash
flutter analyze
```

### Rezultati lokalnega preverjanja

| Preverjanje | Rezultat |
|---|---|
| Enotski testi | 27/27 uspešnih |
| Widget testi | 15/15 uspešnih |
| Vsi avtomatizirani testi | 42/42 uspešnih |
| Statična analiza | Brez zaznanih težav |
| Gradnja Android APK | Uspešna |

## Gradnja aplikacije

```bash
flutter build apk --release
```

Lokacija ustvarjene datoteke:

`build/app/outputs/flutter-apk/app-release.apk`

Velikost lokalno ustvarjene APK datoteke: 51,2 MB.

## CI/CD

Projekt uporablja GitHub Actions za avtomatizirano preverjanje kakovosti in gradnjo aplikacije.

Proces se sproži ob spremembah na vejah `main` in `feature/**` ter ob Pull Requestih v vejo `main`.

Konfigurirani koraki:

1. Pridobitev izvorne kode.
2. Priprava Java okolja.
3. Namestitev Flutter SDK.
4. Namestitev odvisnosti.
5. Statična analiza.
6. Izvajanje avtomatiziranih testov.
7. Gradnja Android APK.
8. Shranjevanje APK kot artefakta.

## Upravljanje razvoja

Za sledljivost razvoja se uporabljajo:

- GitHub Issues za evidentiranje razvojnih nalog.
- Prioritete razvojnih nalog.
- Razvojne veje.
- Vsebinsko ločeni Git commiti.
- Pull Requests za združevanje sprememb.
- GitHub Actions za preverjanje kakovosti.

## Projektna dokumentacija

Dokumentacija se nahaja v mapi [dokumentacija](dokumentacija/).

- [Projektna zasnova](dokumentacija/projektna_zasnova.md)
- [Diagram primerov uporabe](dokumentacija/diagram_primerov_uporabe.md)
- [Podatkovni model](dokumentacija/podatkovni_model.md)
- [Arhitektura](dokumentacija/arhitektura.md)
- [Navigacija](dokumentacija/navigacija.md)
- [Mockupi](dokumentacija/mockupi/)

## Nadaljnji razvoj

- Izboljšanje uporabniške izkušnje.
- Nadgradnja grafičnega prikaza statistike.
- Razširitev avtomatiziranih testov.
- Integracijsko testiranje podatkovne baze.
- Preverjanje izolacije podatkov med različnimi uporabniki.
- Testiranje na fizičnih mobilnih napravah.
- Optimizacija in zaključna predstavitev aplikacije.

## Avtorstvo

**Larisa Gragar**

Samostojna izvedba projekta.

Predmet: Razvoj vseprisotnih informacijskih rešitev (RVIR)

Študijsko leto: 2026/2027