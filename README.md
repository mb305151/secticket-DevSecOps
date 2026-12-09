# SecTicket Pipeline

## Krótki opis

**SecTicket** to aplikacja webowa do obsługi zgłoszeń usterek, przygotowana w ramach zajęć „Projektowanie, Bezpieczeństwo i Operacje (DevSecOps)”. Użytkownicy mogą zgłaszać problemy i śledzić ich realizację, a technicy obsługują zgłoszenia. Aplikacja ma również panel administracyjny do zarządzania profilami użytkowników.

Projekt koncentruje się na uruchamianiu w kontenerze Docker, walidacji i kontroli dostępu, testach oraz automatycznym sprawdzaniu bezpieczeństwa w GitHub Actions.

## Zespół

| Osoba | Obszar odpowiedzialności |
| --- | --- |
| Mateusz Bennek | DevOps: Docker, uruchamianie, GitHub Actions |
| Oskar Sobolewski | Aplikacja Flask, baza danych i testy |
| Michał Dyrka | Bezpieczeństwo i dokumentacja |

Podział obszarów odpowiada założeniom projektu. Faktyczne autorstwo zmian można sprawdzić w historii commitów repozytorium.

## Technologie

- **Backend:** Python 3.13, Flask, Gunicorn, SQLAlchemy i Alembic.
- **Baza danych:** SQLite w trwałym wolumenie Dockera.
- **Frontend:** Jinja2, Tailwind CSS v4 i JavaScript.
- **Konteneryzacja:** Docker oraz Docker Compose.
- **Testy:** pytest.
- **CI / bezpieczeństwo:** GitHub Actions, Bandit, pip-audit i Trivy.

## Gałęzie

| Gałąź | Przeznaczenie | Status |
| --- | --- | --- |
| `main` | Główna gałąź projektu | Docelowe miejsce scalania ukończonych zmian |
| `feat/etap2-bootstrap` | Rozwój aplikacji i realizacja etapu 2 | Aktualna gałąź robocza |
| `vulnerable` | Celowo podatna wersja do demonstracji wykrywania błędów bezpieczeństwa | Planowana na późniejszy etap |

Gałąź `vulnerable` będzie wykorzystywana wyłącznie w
kontrolowanym środowisku testowym. Nie będzie scalana
do `main` ani udostępniana jako aplikacja produkcyjna.

## Wymagania środowiskowe

- Linux (testowano na Ubuntu); na innych systemach wymagane jest działające środowisko Docker.
- Zainstalowane i uruchomione **Docker Engine** oraz **Docker Compose v2** (polecenie `docker compose`).
- **Git** do pobrania repozytorium.
- Połączenie z internetem przy pierwszym uruchomieniu (pobranie obrazów i zależności).
- Wolny port **5000** na komputerze, na którym działa aplikacja.

Nie trzeba lokalnie instalować Pythona, Flaska, SQLite ani Node.js — zależności aplikacji i budowanie stylów realizowane są w Dockerze.

### Docker na swiezym Ubuntu

Docker jest **wymaganiem srodowiskowym**, a nie biblioteka instalowana przez aplikacje.
Na Ubuntu, ktore nie ma jeszcze Dockera (przykladowa instalacja z repozytorium Ubuntu):

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
```

Po dodaniu do grupy `docker` **wyloguj sie i zaloguj ponownie** (w VMware
moze byc potrzebny restart VM). Sprawdz `docker info` oraz `docker compose version`.
Czlonkostwo w grupie `docker` daje praktycznie uprawnienia administratora systemu,
dlatego nalezy nadawac je tylko zaufanym uzytkownikom.
Nie mieszaj pakietow Ubuntu z pakietami `docker-ce` z oficjalnego repozytorium Docker;
jesli Docker jest juz zainstalowany, nie wykonuj ponownej instalacji.

`./start.sh` i `./test.sh` na poczatku sprawdzaja obecność Dockera,
dostep do uslugi oraz (dla startu) Docker Compose.
Szczegoly instalacji: https://docs.docker.com/engine/install/ubuntu/.

## Instalacja i uruchomienie — jedna komenda

Pobierz aktualną gałąź projektu:

```bash
git clone --branch feat/etap2-bootstrap https://github.com/mb305151/secticket-DevSecOps.git
cd secticket-DevSecOps
```

Uruchom aplikację:

```bash
./start.sh
```

Skrypt przygotowuje lokalny plik konfiguracyjny `.env` (jeżeli go nie ma), buduje obraz, uruchamia kontener i wykonuje migracje bazy danych. Tabele są tworzone **automatycznie**; nie trzeba ręcznie zakładać bazy ani uruchamiać SQL.

Przy kolejnych uruchomieniach użyj ponownie `./start.sh`. Dane zgłoszeń i kont pozostają w wolumenie Dockera.

**Uwaga:** jeśli użytkownik systemu nie ma uprawnień do Dockera, należy skonfigurować dostęp zgodnie z instrukcją instalacji Dockera. Nie zapisuj hasła ani sekretów w repozytorium.

## Adresy aplikacji i najważniejsze widoki

| Adres | Opis | Dostęp |
| --- | --- | --- |
| `http://localhost:5000/` | Strona powitalna | Publiczny |
| `http://localhost:5000/dashboard` | Pulpit i statystyki zgłoszeń | Po zalogowaniu |
| `http://localhost:5000/tickets` | Lista i wyszukiwanie zgłoszeń | Po zalogowaniu |
| `http://localhost:5000/profile` | Edycja własnego profilu i danych kontaktowych | Po zalogowaniu |
| `http://localhost:5000/profile/password` | Zmiana własnego hasła | Po zalogowaniu |
| `http://localhost:5000/users` | Administracja użytkownikami | Tylko administrator |
| `http://localhost:5000/health` | Kontrola stanu aplikacji | Publiczny |

Po pierwszym uruchomieniu wejdź na stronę główną i utwórz konto przez formularz rejestracji.

## Funkcjonalności i role

- **Użytkownik:** rejestracja, logowanie, zarządzanie własnymi zgłoszeniami (tworzenie, przeglądanie, edycja, usuwanie), komentarze, edycja profilu i zmiana hasła.
- **Technik:** przeglądanie zgłoszeń wszystkich użytkowników, dodawanie komentarzy i aktualizowanie statusów, bez prawa do edycji lub usuwania cudzych zgłoszeń.
- **Administrator:** zarządzanie profilami innych użytkowników i reset ich haseł na tymczasowe; uprawnienie nadawane wyłącznie w zaufanym terminalu.

Przykładowe operacje administracyjne wykonywane na już działającym kontenerze:

```bash
# Nadanie roli technika istniejącemu użytkownikowi:
docker compose exec app flask --app 'app:create_app()' grant-technician NAZWA_UZYTKOWNIKA

# Nadanie uprawnień administratora istniejącemu użytkownikowi:
docker compose exec app flask --app 'app:create_app()' grant-admin NAZWA_UZYTKOWNIKA
```

Po zmianie uprawnień użytkownik powinien zalogować się ponownie. **Nie udostępniaj komend administracyjnych niezaufanym osobom.**

## Endpoint `/health` i przykładowe żądania HTTP

Aplikacja udostępnia publiczny endpoint `GET /health`, niewymagający logowania.

**Żądanie:**

```bash
curl -i http://localhost:5000/health
```

**Oczekiwany kod odpowiedzi:** `HTTP 200 OK`.

**Oczekiwany JSON:**

```json
{"status":"ok"}
```

Inne przykłady żądań:

```bash
# Pobranie publicznej strony głównej:
curl -i http://localhost:5000/

# Pobranie samego JSON ze stanem aplikacji:
curl -s http://localhost:5000/health

# Przykład żądania do strony wymagającej logowania:
curl -i http://localhost:5000/dashboard
```

Dla niezalogowanego klienta dostęp do chronionych widoków jest ograniczony; aplikacja korzysta z logowania sesyjnego i ochrony CSRF dla formularzy.

## Baza danych

Baza SQLite powstaje automatycznie przy uruchamianiu aplikacji. Schemat aktualizują migracje **Alembic**. Dane kont, profili, zgłoszeń, komentarzy i zdarzeń bezpieczeństwa są przechowywane w trwałym wolumenie Dockera.

Nie wykonuj `docker compose down -v`, jeśli chcesz zachować istniejące dane — opcja `-v` usuwa wolumeny.

## Testy i kontrola uruchomienia

Uruchom wszystkie testy w odizolowanym kontenerze:

```bash
./test.sh
```

Sprawdź działanie aplikacji:

```bash
docker compose ps
curl -i http://localhost:5000/health
```

Zatrzymanie aplikacji bez usuwania bazy:

```bash
docker compose stop
```

Ponowne uruchomienie: `./start.sh`.

### Etap 3 — testy automatyczne

Testy wykonujemy w **pytest** przez `./test.sh` w obrazie
`secticket:test`. Obejmują one:

- **13 jednostkowych**: długość i złożoność haseł, Unicode, Argon2id.
- **5 opisanych integracyjnych**: logowanie, zgłoszenia, technik, profil i admin.
- **3 scenariusze bezpieczeństwa**: IDOR, CSRF i escapowanie HTML.
- **1 test /health**: kod HTTP 200 i poprawna odpowiedź JSON.

Lokalnie 14.11.2026 zaliczono **49/49 testów** w 2,68 s.
Szczegółowe przypadki, oczekiwane rezultaty, wyniki i ograniczenia:
[raport testów etapu 3](ETAP3_RAPORT_TESTOW.md).

## Bezpieczeństwo i GitHub Actions

Zastosowane mechanizmy obejmują m.in. hashowanie haseł **Argon2id**, kontrolę uprawnień po stronie serwera, CSRF, walidację danych, escapowanie treści HTML, limity prób logowania, zdarzenia audytowe i uruchamianie aplikacji w kontenerze jako użytkownik bez uprawnień roota.

### CI — GitHub Actions

Konfiguracja pipeline'u znajduje się w `.github/workflows/ci.yml`. GitHub Actions uruchamia workflow automatycznie po każdym **pushu** i **pull requeście**; można go również uruchomić ręcznie z zakładki **Actions**.

Pipeline składa się z trzech niezależnych zadań:

1. **Testy i migracje SQLite** — `./test.sh` buduje testowy etap obrazu Docker, instaluje zależności z `requirements.txt` i `requirements-dev.txt`, a następnie uruchamia wszystkie testy pytest z katalogu `tests/`. Zadanie buduje też obraz produkcyjny i sprawdza migracje na pustej bazie SQLite.
2. **SAST i audyt zależności** — Bandit analizuje kod aplikacji, a `pip-audit` sprawdza zależności Pythona.
3. **Skan obrazu kontenera** — Trivy sprawdza podatności obrazu Docker; niezaakceptowane podatności HIGH/CRITICAL powodują niepowodzenie zadania.

Zadanie testów można powtórzyć lokalnie, jeśli Docker Engine jest uruchomiony:

```bash
./test.sh
```

Wyniki zadań i logi dostępne są w repozytorium GitHub w zakładce **Actions**. Zielony status oznacza powodzenie danego zadania; czerwony status zawiera log wskazujący krok, który zakończył się błędem.

**Polityka CVE:** Trivy skanuje obraz bez aktywnych wyciszeń. Bramka bezpieczeństwa ocenia wykrycia na podstawie `.github/trivy/risk-acceptance.json`. Akceptacja dotyczy konkretnych CVE, pakietów i wersji, wyłącznie w lokalnym środowisku demonstracyjnym. Przegląd: 16.12.2026; wygaśnięcie: 09.01.2027. Nowe wykrycia HIGH/CRITICAL spoza zakresu, dostępne poprawki i naruszenie założeń blokują CI. Akceptacja nie oznacza usunięcia podatności.

**Ograniczenia wersji demonstracyjnej:** aplikacja działa lokalnie przez HTTP; zarządzanie adresami e-mail nie obejmuje potwierdzania ich własności ani wysyłania poczty. Przed publikacją internetową konieczne byłyby dodatkowa konfiguracja HTTPS, przegląd bezpieczeństwa i polityka wdrożenia.

## Dokumenty etapu 1

- `REQUIREMENTS.md` — wymagania funkcjonalne, bezpieczeństwa
  i model zagrożeń aplikacji.
- `BACKLOG.md` — plan zadań i podział odpowiedzialności
  w zespole.

- `diagram-schemat-aplikacji.mmd` — diagram działania aplikacji.

## Dokumenty etapu 2

- `README.md` — aktualny opis projektu, wymagania środowiskowe,
  instalacja, uruchamianie i przykładowe żądania HTTP.
- `requirements.txt` — zależności aplikacji.
- `requirements-dev.txt` — zależności testowe.
- `package.json` — zależności frontendu Tailwind CSS.
- `migrations/` — migracje schematu bazy danych.
- `tests/` — testy aplikacji i zabezpieczeń.
- `start.sh` i `test.sh` — skrypty uruchamiania i testowania.
- `.github/workflows/ci.yml` — pipeline testów i skanów
  bezpieczeństwa.
- `.trivyignore.yaml` — brak aktywnych wyciszeń Trivy.

## Dokumenty etapu 3

- `ETAP3_RAPORT_TESTOW.md` — scenariusze i wyniki testów.
- `tests/test_security_unit.py` — 13 testów jednostkowych.
- `tests/` — pozostałe testy integracyjne i bezpieczeństwa.

## Dokumenty etapu 4

- `README.md` — opis narzędzia CI, wyzwalaczy workflow i przebiegu pipeline'u.
- `.github/workflows/ci.yml` — konfiguracja GitHub Actions.


## Dokumenty etapu 5

### Kontrola bezpieczeństwa

| Narzędzie | Wersja | Zakres |
| --- | --- | --- |
| Bandit | 1.9.4 | Statyczna analiza kodu Python (SAST) |
| pip-audit | 2.10.1 | Audyt zależności Python (SCA) |
| Trivy | 0.74.0 | Skan obrazu Docker |

Analizę kodu i zależności uruchamia polecenie:

    ./security.sh

Wymagany jest działający Docker i dostęp do internetu.
Wersje skanerów Python znajdują się w requirements-security.txt.
Raporty lokalne zapisywane są poza repozytorium.

Budowanie obrazu do skanowania:

    docker build --pull --target runtime -t secticket:scan .

Testy polityki bezpieczeństwa:

    python3 scripts/test-cve-policy.py

Kontrola założeń akceptacji ryzyka:

    ./scripts/check-cve-assumptions.sh secticket:scan

GitHub Actions wykonuje kontrole przy push, pull request
oraz ręcznym uruchomieniu workflow. Pełny raport Trivy
HIGH/CRITICAL jest dostępny jako artefakt przebiegu CI.

Wyniki lokalnej kontroli z 09.12.2026:

- Bandit: 0 wykryć po poprawce B311.
- pip-audit: 0 znanych podatności.
- Trivy: redukcja z 56 do 47 wykryć HIGH.
- Usunięto cztery CVE przez aktualizację pakietów.
- Pozostałe 11 CVE podlega indywidualnej, czasowej akceptacji.
- Security Gate: 47 zaakceptowanych, 0 blokujących.
- Testy regresyjne: 49/49 zaliczonych.

### Pliki etapu 5

- `requirements-security.txt` — wersje narzędzi.
- `security.sh` — lokalna analiza bezpieczeństwa.
- `.github/workflows/ci.yml` — integracja kontroli z CI.
- `.github/trivy/risk-acceptance.json` — polityka akceptacji CVE.
- `scripts/check-cve-policy.py` — bramka bezpieczeństwa.
- `scripts/test-cve-policy.py` — testy bramki.
- `scripts/check-cve-assumptions.sh` — weryfikacja założeń.
- [Raport bezpieczeństwa](ETAP5_RAPORT_BEZPIECZENSTWA.md).

## Struktura repozytorium

```text
app/                  kod Flask, szablony Jinja i zasoby frontendu
migrations/           migracje Alembic
tests/                testy aplikacji i bezpieczeństwa
.github/workflows/    GitHub Actions CI
Dockerfile            obraz aplikacji i etap testowy
compose.yaml          uruchamianie usługi i wolumen bazy
requirements.txt      zależności uruchomieniowe Pythona
requirements-dev.txt  zależności testowe
package.json          zależności frontendu Tailwind CSS
start.sh              uruchomienie aplikacji
test.sh               uruchomienie testów
.trivyignore.yaml     brak aktywnych wyciszeń
```
