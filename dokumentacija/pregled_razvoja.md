# SpendWise – Delujoči prototip in pregled razvoja

## 1. Osnovni podatki

| Lastnost | Vrednost |
|---|---|
| Projekt | SpendWise |
| Predmet | Razvoj vseprisotnih informacijskih rešitev |
| Študijsko leto | 2026/2027 |
| Izvajalka | Larisa Gragar |
| Način izvedbe | Samostojno |
| Faza | Delujoči prototip |
| Datum pregleda | 17. 12. 2026 |

GitHub: https://github.com/gragarlarisa/SpendWise

## 2. Implementirane funkcionalnosti

| Funkcionalnost | Stanje |
|---|---|
| Osnovna struktura aplikacije | Implementirano |
| Navigacija med zasloni | Implementirano |
| Registracija in prijava | Implementirano |
| Nadzorna plošča | Implementirano |
| Upravljanje transakcij | Implementirano |
| Kategorizacija transakcij | Implementirano |
| Mesečni proračuni | Implementirano |
| Osnovna finančna statistika | Implementirano |
| Naprednejši grafični prikazi | Predvidena nadgradnja |
| Varčevalni cilji | Implementirano |
| Opozorila o porabi | Implementirano |
| Supabase Auth | Implementirano |
| Supabase PostgreSQL | Implementirano |
| Row Level Security | Konfigurirano |

## 3. Podatkovna baza in spletna komunikacija

Aplikacija uporablja Supabase Flutter SDK za komunikacijo z zalednim sistemom.

Implementirane so štiri aplikacijske tabele:

- kategorija
- transakcija
- proracun
- varcevalni_cilj

Avtentikacija uporabnikov je izvedena prek Supabase Auth.

Na vseh štirih tabelah je omogočen Row Level Security z varnostnimi politikami, ki omejujejo dostop na podlagi identifikatorja prijavljenega uporabnika.

## 4. Testiranje in gradnja

| Preverjanje | Rezultat |
|---|---|
| Enotski testi | 27/27 uspešnih |
| Widget testi | 15/15 uspešnih |
| Skupaj avtomatizirani testi | 42/42 uspešnih |
| Statična analiza | Brez zaznanih težav |
| Ročno funkcionalno testiranje | Izvedeno |
| Lokalna gradnja Android APK | Uspešna |
| Avtomatizirano testiranje v GitHub Actions | Uspešno |
| Avtomatizirana gradnja APK | Uspešna |
| Shranjevanje APK artefakta | Uspešno |

Prva uspešna izvedba celotnega CI/CD procesa je trajala 7 minut in 10 sekund. Ustvarjen je bil en artefakt.

Uspešno sta bili izvedeni tudi obe preverjanji Pull Requesta po posodobitvi dokumentacije.

Podrobni rezultati so predstavljeni v dokumentu [Testiranje](testiranje.md).

## 5. Upravljanje razvojnih nalog

| Issue | Razvojna naloga | Stanje implementacije |
|---|---|---|
| #1 | Prijava in registracija | Implementirano |
| #2 | Upravljanje transakcij | Implementirano |
| #3 | Mesečni proračun | Implementirano |
| #4 | Statistika in grafi | Osnovna statistika implementirana |
| #5 | Varčevalni cilji | Implementirano |
| #6 | Opozorila o porabi | Implementirano |
| #7 | Avtomatizirano testiranje in CI/CD | Implementirano |

Razvojne naloge: https://github.com/gragarlarisa/SpendWise/issues

## 6. Sledljivost razvoja

Razvoj poteka z uporabo sistema Git, razvojnih vej, GitHub Issues in Pull Requests.

Glavna veja: `main`

Razvojna veja: `feature/navigation`

### Pomembni commiti

| Commit | Opis |
|---|---|
| 5536364 | Implementacija prototipa in integracija Supabase |
| 2a575e0 | Dodajanje 27 enotskih in 15 Widget testov |
| 6c46bd8 | Popravek združljivosti Android Gradle Plugin |
| 1a8ed05 | Konfiguracija CI/CD in avtomatizirane gradnje |
| d5e4527 | Posodobitev projektne dokumentacije |
| 9f7da47 | Združitev Pull Requesta v glavno vejo |

### Pull Request

Pull Request #8 – Implement functional SpendWise prototype

https://github.com/gragarlarisa/SpendWise/pull/8

Pull Request je bil po uspešnem avtomatiziranem preverjanju združen v glavno vejo main. Pri združevanju ni bilo konfliktov.

## 7. Prispevki izvajalke

Projekt se izvaja samostojno.

Larisa Gragar je odgovorna za načrtovanje, implementacijo aplikacije, integracijo podatkovne baze, konfiguracijo varnostnih politik, testiranje, avtomatizirano gradnjo, upravljanje razvojnih nalog in pripravo dokumentacije.

Prispevki so razvidni iz zgodovine Git commitov in aktivnosti v repozitoriju.

## 8. Izpolnjevanje zahtev razvojne faze

| Zahteva | Stanje |
|---|---|
| Osnovna struktura aplikacije | Izpolnjeno |
| Delujoča navigacija | Izpolnjeno |
| Pomemben del načrtovanih funkcionalnosti | Izpolnjeno |
| Integracija podatkovne baze | Izpolnjeno |
| Spletna komunikacija | Izpolnjeno |
| Začetni avtomatizirani testi | Izpolnjeno |
| Statična analiza in testi v GitHub Actions | Izpolnjeno |
| Avtomatizirana gradnja | Izpolnjeno |
| Razumljiva zgodovina commitov | Izpolnjeno |
| Uporaba GitHub Issues | V uporabi |
| Uporaba Pull Requests | Izpolnjeno |
| Razvidni prispevki izvajalke | Izpolnjeno |
| Posodobljena dokumentacija | Pripravljena |

## 9. Nadaljnji razvoj

- Nadgradnja grafičnega prikaza statistike.
- Izboljšanje uporabniške izkušnje.
- Razširitev avtomatiziranih testov.
- Preverjanje izolacije podatkov med različnimi uporabniki.
- Testiranje na fizičnih mobilnih napravah.
- Optimizacija aplikacije.
- Priprava zaključne predstavitve.

## 10. Zaključek

SpendWise je dosegel fazo delujočega prototipa z implementiranimi ključnimi poslovnimi funkcionalnostmi, podatkovno povezavo in avtomatiziranimi testi.

Uspešno je vzpostavljen proces avtomatiziranega testiranja in gradnje aplikacije. Sledljivost razvoja je zagotovljena prek GitHub Issues, commitov, razvojnih vej in Pull Requesta.