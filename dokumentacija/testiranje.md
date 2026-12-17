# SpendWise – Testiranje aplikacije

## 1. Namen testiranja

Namen testiranja je preverjanje pravilnosti poslovne logike, uporabniškega vmesnika, finančnih izračunov in ključnih funkcionalnosti aplikacije SpendWise.

Projekt vključuje avtomatizirane enotske teste, Widget teste, ročno funkcionalno testiranje, statično analizo in gradnjo aplikacije.

## 2. Testno okolje

| Lastnost | Vrednost |
|---|---|
| Operacijski sistem | Windows |
| Razvojno okolje | Visual Studio Code |
| Ogrodje | Flutter 3.47.7 |
| Programski jezik | Dart |
| Testno ogrodje | Flutter Test |
| Podatkovna baza | Supabase PostgreSQL |
| Brskalnik | Google Chrome |
| Avtomatizacija | GitHub Actions |

## 3. Enotsko testiranje

Enotski testi preverjajo posamezne funkcije in podatkovne modele neodvisno od uporabniškega vmesnika in spletne komunikacije.

### FinanceCalculator

Datoteka: `test/unit/finance_calculator_test.dart`

| ID | Testni primer | Rezultat |
|---|---|---|
| UT01 | Izračun skupnih prihodkov | PASS |
| UT02 | Izračun skupnih odhodkov | PASS |
| UT03 | Izračun finančnega stanja | PASS |
| UT04 | Filtriranje transakcij po mesecu | PASS |
| UT05 | Izračun odhodkov po kategorijah | PASS |
| UT06 | Prazen seznam transakcij | PASS |
| UT07 | Mesec brez transakcij | PASS |
| UT08 | Kategorija brez odhodkov | PASS |
| UT09 | Negativno finančno stanje | PASS |
| UT10 | Filtriranje glede na leto | PASS |
| UT11 | Izključitev prihodkov iz odhodkov kategorije | PASS |
| UT12 | Izračun mesečnega finančnega stanja | PASS |

### Formatters

Datoteka: `test/unit/formatters_test.dart`

| ID | Testni primer | Rezultat |
|---|---|---|
| UT13 | Oblikovanje pozitivnega zneska | PASS |
| UT14 | Oblikovanje decimalnega zneska | PASS |
| UT15 | Oblikovanje ničelnega zneska | PASS |
| UT16 | Oblikovanje negativnega zneska | PASS |
| UT17 | Zaokroževanje denarnega zneska | PASS |
| UT18 | Oblikovanje datuma | PASS |
| UT19 | Vodilne ničle pri datumu | PASS |
| UT20 | Datum v prestopnem letu | PASS |

### FinanceTransaction

Datoteka: `test/unit/transaction_test.dart`

| ID | Testni primer | Rezultat |
|---|---|---|
| UT21 | Pretvorba JSON v objekt | PASS |
| UT22 | Pretvorba objekta v JSON | PASS |
| UT23 | Prepoznavanje prihodka | PASS |
| UT24 | Prepoznavanje odhodka | PASS |
| UT25 | Obravnava manjkajočega opisa | PASS |
| UT26 | Obravnava decimalnega zneska | PASS |
| UT27 | Obravnava celoštevilskega zneska | PASS |

## 4. Widget testiranje

Widget testi preverjajo prikaz uporabniških elementov, validacijo obrazcev in odzivanje na uporabniške interakcije.

Za izvajanje testov se uporabljajo nadomestne funkcije, zato testi niso odvisni od aktivne povezave s Supabase.

### LoginScreen

Datoteka: `test/widget/login_screen_test.dart`

| ID | Testni primer | Rezultat |
|---|---|---|
| WT01 | Prikaz prijavnega zaslona | PASS |
| WT02 | Validacija praznih polj | PASS |
| WT03 | Validacija neveljavnega e-poštnega naslova | PASS |
| WT04 | Izvedba prijavne funkcije ob pravilnem vnosu | PASS |
| WT05 | Prehod na registracijo | PASS |

### RegisterScreen

Datoteka: `test/widget/register_screen_test.dart`

| ID | Testni primer | Rezultat |
|---|---|---|
| WT06 | Prikaz registracijskega zaslona | PASS |
| WT07 | Validacija prekratkega gesla | PASS |
| WT08 | Validacija neujemajočih se gesel | PASS |
| WT09 | Izvedba registracijske funkcije ob pravilnem vnosu | PASS |
| WT10 | Vrnitev na prijavni zaslon | PASS |

### TransactionsScreen

Datoteka: `test/widget/transactions_screen_test.dart`

| ID | Testni primer | Rezultat |
|---|---|---|
| WT11 | Prikaz seznama transakcij | PASS |
| WT12 | Prikaz praznega seznama | PASS |
| WT13 | Odpiranje obrazca za novo transakcijo | PASS |
| WT14 | Zavrnitev negativnega zneska | PASS |
| WT15 | Shranjevanje veljavnega vnosa in zapiranje obrazca | PASS |

## 5. Ročno funkcionalno testiranje

Ročno testiranje je bilo izvedeno v delujočem prototipu, povezanem s Supabase.

| ID | Funkcionalnost | Rezultat |
|---|---|---|
| FT01 | Prijava uporabnika | PASS |
| FT02 | Navigacija med zasloni | PASS |
| FT03 | Dodajanje transakcije | PASS |
| FT04 | Urejanje transakcije | PASS |
| FT05 | Brisanje transakcije | PASS |
| FT06 | Posodabljanje finančnega stanja | PASS |
| FT07 | Dodajanje mesečnega proračuna | PASS |
| FT08 | Spreminjanje proračunske omejitve | PASS |
| FT09 | Opozorilo ob doseženih 80 % proračuna | PASS |
| FT10 | Opozorilo ob prekoračitvi proračuna | PASS |
| FT11 | Prikaz mesečne statistike | PASS |
| FT12 | Ustvarjanje varčevalnega cilja | PASS |
| FT13 | Posodabljanje privarčevanega zneska | PASS |
| FT14 | Izračun napredka varčevanja | PASS |

### Primer preverjanja proračuna

Pri evidentiranem odhodku 50 EUR so bile preverjene različne proračunske omejitve.

| Omejitev | Poraba | Delež | Pričakovano stanje | Rezultat |
|---:|---:|---:|---|---|
| 300 EUR | 50 EUR | 17 % | Običajno stanje | PASS |
| 60 EUR | 50 EUR | 83 % | Opozorilo | PASS |
| 40 EUR | 50 EUR | 125 % | Prekoračitev | PASS |

### Primer preverjanja varčevalnega cilja

| Ciljni znesek | Privarčevano | Napredek | Preostanek |
|---:|---:|---:|---:|
| 4.000 EUR | 200 EUR | 5 % | 3.800 EUR |
| 4.000 EUR | 400 EUR | 10 % | 3.600 EUR |

Prikazani rezultati so ustrezali pričakovanim izračunom.

## 6. Statična analiza

Ukaz za izvajanje:

```bash
flutter analyze
```

Rezultat lokalnega izvajanja:

```text
No issues found!
```

## 7. Rezultati avtomatiziranega testiranja

Ukaz za izvajanje:

```bash
flutter test
```

| Vrsta testiranja | Število | Uspešni | Neuspešni |
|---|---:|---:|---:|
| Enotski testi | 27 | 27 | 0 |
| Widget testi | 15 | 15 | 0 |
| Skupaj | 42 | 42 | 0 |

Uspešnost izvedenih avtomatiziranih testov: 100 %.

Uspešnost testov ne predstavlja odstotka pokritosti izvorne kode.

## 8. Gradnja aplikacije

Ukaz za gradnjo:

```bash
flutter build apk --release
```

Rezultat:

```text
Built build/app/outputs/flutter-apk/app-release.apk (51.2MB)
```

Lokalna gradnja Android aplikacije je bila uspešna.

Med pripravo gradnje sta bili odpravljeni težava z združljivostjo Android Gradle Plugin in težava z namestitvijo Android NDK.

## 9. Avtomatizacija testiranja in gradnje

GitHub Actions je konfiguriran za samodejno izvajanje naslednjih korakov:

1. Namestitev razvojnega okolja.
2. Namestitev odvisnosti.
3. Statična analiza.
4. Izvajanje avtomatiziranih testov.
5. Gradnja Android APK.
6. Shranjevanje APK kot artefakta.

Konfiguracija se nahaja v `.github/workflows/flutter-ci.yml`.

Rezultati izvajanja so dostopni v zavihku GitHub Actions.

## 10. Nadaljnje testiranje

V naslednjih fazah je predvideno:

- Integracijsko testiranje Supabase.
- Preverjanje izolacije podatkov med različnimi uporabniki.
- Testiranje na fizičnih Android napravah.
- Testiranje ob izgubi spletne povezave.
- Merjenje pokritosti izvorne kode.
- Razširitev Widget testov na preostale zaslone.

## 11. Zaključek

Vseh 42 implementiranih avtomatiziranih testov je bilo lokalno uspešno izvedenih. Statična analiza ni zaznala težav, lokalna gradnja Android aplikacije pa je bila uspešna.

Ročno funkcionalno testiranje je potrdilo delovanje ključnih funkcionalnosti prototipa.