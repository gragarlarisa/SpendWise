# SpendWise – Podatkovni model

Podatkovni model aplikacije SpendWise temelji na relacijski podatkovni bazi PostgreSQL, ki jo zagotavlja Supabase.

## 1. Logični ER diagram

```mermaid
erDiagram
    UPORABNIK ||--o{ KATEGORIJA : ustvari
    UPORABNIK ||--o{ TRANSAKCIJA : belezi
    UPORABNIK ||--o{ PRORACUN : doloci
    UPORABNIK ||--o{ VARCEVALNI_CILJ : ustvari
    KATEGORIJA ||--o{ TRANSAKCIJA : vsebuje
    KATEGORIJA ||--o{ PRORACUN : omejuje

    UPORABNIK {
        uuid id PK
        string email
    }
    KATEGORIJA {
        uuid id PK
        uuid uporabnik_id FK
        string naziv
        string vrsta
    }
    TRANSAKCIJA {
        uuid id PK
        uuid uporabnik_id FK
        uuid kategorija_id FK
        decimal znesek
        date datum
        string vrsta
        string opis
    }
    PRORACUN {
        uuid id PK
        uuid uporabnik_id FK
        uuid kategorija_id FK
        int mesec
        int leto
        decimal omejitev
    }
    VARCEVALNI_CILJ {
        uuid id PK
        uuid uporabnik_id FK
        string naziv
        decimal ciljni_znesek
        decimal privarcevani_znesek
    }
```

Diagram predstavlja logično zasnovo podatkovnega modela.

## 2. Implementirane tabele

| Tabela | Namen |
|---|---|
| auth.users | Upravljanje uporabniških računov prek Supabase Auth |
| public.kategorija | Kategorije prihodkov in odhodkov |
| public.transakcija | Evidentiranje prihodkov in odhodkov |
| public.proracun | Mesečne proračunske omejitve |
| public.varcevalni_cilj | Spremljanje varčevalnih ciljev |

### Uporabnik

Uporabniški računi se upravljajo prek Supabase Auth. Vsak uporabnik ima enolični identifikator UUID.

Entiteta UPORABNIK v ER diagramu predstavlja uporabnika iz sistemske tabele auth.users.

### Kategorija

Kategorije omogočajo razvrščanje prihodkov in odhodkov, na primer Hrana, Prevoz, Bivanje in Plača.

### Transakcija

Posamezen prihodek ali odhodek vsebuje znesek, datum, kategorijo, vrsto in opis.

### Proračun

Predstavlja mesečno omejitev porabe za izbrano kategorijo. Dejanska poraba se izračuna iz evidentiranih transakcij.

### Varčevalni cilj

Vsebuje naziv cilja, ciljni znesek in trenutno privarčevani znesek. Napredek se izračuna kot delež privarčevanega zneska glede na ciljni znesek.

## 3. Povezave in poslovna pravila

- En uporabnik ima lahko več transakcij.
- En uporabnik ima lahko več kategorij.
- Ena kategorija lahko vsebuje več transakcij.
- Ena kategorija ima lahko več mesečnih proračunov.
- En uporabnik ima lahko več varčevalnih ciljev.
- Zneski transakcij in proračunov morajo biti pozitivni.
- Vrsta transakcije mora ustrezati vrsti kategorije.
- Za posamezno kategorijo je predviden največ en proračun za določen mesec in leto.
- Uporabnik sme dostopati samo do lastnih podatkov.

Navedena pravila predstavljajo logične in poslovne zahteve. Vse fizične omejitve podatkovne baze še niso bile ločeno preverjene.

## 4. Implementacija in spletna komunikacija

Podatkovna baza je implementirana v PostgreSQL z uporabo platforme Supabase.

Aplikacija komunicira s podatkovno bazo prek Supabase Flutter SDK.

Za komunikacijo sta implementirana:

- AuthService – avtentikacija uporabnikov.
- FinanceService – pridobivanje in spreminjanje finančnih podatkov.

## 5. Varnost podatkov – Row Level Security

Na vseh štirih aplikacijskih tabelah je omogočen RLS.

| Tabela | RLS | Vloga | Operacije |
|---|---|---|---|
| kategorija | Omogočen | authenticated | ALL |
| transakcija | Omogočen | authenticated | ALL |
| proracun | Omogočen | authenticated | ALL |
| varcevalni_cilj | Omogočen | authenticated | ALL |

Varnostne politike uporabljajo naslednji pogoj:

```sql
(SELECT auth.uid()) = uporabnik_id
```

Pogoj je nastavljen za USING in WITH CHECK.

Namen politik je omejiti dostop na podatke prijavljenega uporabnika ter preprečiti ustvarjanje in spreminjanje zapisov v imenu drugih uporabnikov.

## 6. Preverjanje delovanja

V delujočem prototipu je bilo ročno preverjeno:

- Prijavljanje uporabnika.
- Shranjevanje transakcij.
- Urejanje in brisanje transakcij.
- Shranjevanje in spreminjanje proračunov.
- Shranjevanje varčevalnih ciljev.
- Posodabljanje privarčevanih zneskov.
- Pridobivanje podatkov za finančno statistiko.

Konfiguracija RLS je bila preverjena v Supabase.

Praktično preverjanje izolacije podatkov med več uporabniškimi računi je predvideno v nadaljnjem testiranju.

## 7. Nadaljnji razvoj

Predvideno je dodatno preverjanje integritete podatkov, fizičnih podatkovnih omejitev in razširitev integracijskih testov.