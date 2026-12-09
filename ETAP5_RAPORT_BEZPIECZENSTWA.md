# SecTicket — raport kontroli bezpieczeństwa

## Etap 5 projektu DevSecOps

Data kontroli: 09.12.2026

## 1. Cel i zakres

Analiza statyczna kodu, audyt zależności Python oraz skanowanie obrazu uruchomieniowego Docker.

| Narzędzie | Wersja | Zakres |
| --- | --- | --- |
| Bandit | 1.9.4 | Kod Python w app/ |
| pip-audit | 2.10.1 | Zależności requirements.txt |
| Trivy | 0.74.0 | Obraz Docker, HIGH i CRITICAL |

## 2. Wyniki przed i po poprawkach

| Kontrola | Przed | Po |
| --- | ---: | ---: |
| Bandit | 1 | 0 |
| pip-audit | 0 | 0 |
| Trivy HIGH | 56 | 47 |
| Unikalne CVE | 15 | 11 |
| Trivy CRITICAL | 0 | 0 |

Testy regresyjne: **49 passed in 2.67s**.

## 3. Indywidualna analiza wykryć

Wykrycia tego samego CVE pogrupowano, zachowując wszystkie nazwy i wersje pakietów. Akceptacja nie oznacza naprawienia podatności ani uznania jej za fałszywy alarm.

| Narzędzie | Identyfikator | Miejsce i wersja | Opis ryzyka | Decyzja i uzasadnienie | Weryfikacja |
| --- | --- | --- | --- | --- | --- |
| Bandit | B311 | app/rate_limit.py:65 | Generator random nie jest odpowiedni do kryptografii. W aplikacji służył do okresowego czyszczenia liczników. | Zastąpiono random.randrange przez secrets.randbelow. | Ponowny Bandit: 0 wykryć; pytest: 49 PASS. |
| Trivy | [CVE-2025-69720](https://security-tracker.debian.org/tracker/CVE-2025-69720) | libncursesw6 (6.5+20250216-2); libtinfo6 (6.5+20250216-2); ncurses-base (6.5+20250216-2); ncurses-bin (6.5+20250216-2) | Przepełnienie bufora narzędzia infocmp. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. infocmp jest obecny, ale nie jest wywoływany przez sprawdzony kod aplikacji. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-107494](https://security-tracker.debian.org/tracker/CVE-2026-107494) | libssl3t64 (3.5.9-1~deb13u1); openssl (3.5.9-1~deb13u1); openssl-provider-legacy (3.5.9-1~deb13u1) | Odmowa usługi przez wyczerpanie zasobów QUIC. | Naprawa: aktualizacja pakietów w Dockerfile. Wersja poprawki wg skanera: 3.5.10-1~deb13u1 | CVE nie występuje w ponownym skanie Trivy. |
| Trivy | [CVE-2026-119373](https://security-tracker.debian.org/tracker/CVE-2026-119373) | libsqlite3-0 (3.46.1-7+deb13u2) | Uszkodzenie pamięci podczas operacji FTS5. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Brak tabel wirtualnych po migracjach. Wyszukiwanie wykorzystuje SQLAlchemy icontains, nie FTS5. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-119374](https://security-tracker.debian.org/tracker/CVE-2026-119374) | libsqlite3-0 (3.46.1-7+deb13u2) | Uszkodzenie pamięci przez nieprawidłowy indeks FTS5. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Brak indeksów FTS5 i funkcjonalności importowania niezaufanych baz w sprawdzonym zakresie. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-119379](https://security-tracker.debian.org/tracker/CVE-2026-119379) | libsqlite3-0 (3.46.1-7+deb13u2) | Uszkodzenie pamięci podczas stosowania SQLite changesets. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Nie znaleziono użycia SQLite Session changesets w sprawdzonym kodzie. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-124709](https://security-tracker.debian.org/tracker/CVE-2026-124709) | libssl3t64 (3.5.9-1~deb13u1); openssl (3.5.9-1~deb13u1); openssl-provider-legacy (3.5.9-1~deb13u1) | Wyciek pamięci podczas obsługi strumieni QUIC. | Naprawa: aktualizacja pakietów w Dockerfile. Wersja poprawki wg skanera: 3.5.10-1~deb13u1 | CVE nie występuje w ponownym skanie Trivy. |
| Trivy | [CVE-2026-124851](https://security-tracker.debian.org/tracker/CVE-2026-124851) | libzstd1 (1.5.7+dfsg-1) | Ujawnienie danych z niezainicjalizowanego bufora. | Naprawa: aktualizacja pakietów w Dockerfile. Wersja poprawki wg skanera: 1.5.7+dfsg-1+deb13u1 | CVE nie występuje w ponownym skanie Trivy. |
| Trivy | [CVE-2026-136270](https://security-tracker.debian.org/tracker/CVE-2026-136270) | libc-bin (2.41-12+deb13u5); libc6 (2.41-12+deb13u5) | Nieprawidłowa obsługa OUTPUT_CHARSET w glibc. | Naprawa: aktualizacja pakietów w Dockerfile. Wersja poprawki wg skanera: 2.41-12+deb13u6 | CVE nie występuje w ponownym skanie Trivy. |
| Trivy | [CVE-2026-16742](https://security-tracker.debian.org/tracker/CVE-2026-16742) | libsystemd0 (257.13-1~deb13u1); libudev1 (257.13-1~deb13u1) | Lokalna eskalacja uprawnień w systemd-homed. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. systemd-homed i homectl nie występują w PATH. Aplikacja nie zarządza kontami systemowymi homed. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-54369](https://security-tracker.debian.org/tracker/CVE-2026-54369) | libacl1 (2.3.2-2+b1) | Eskalacja uprawnień przez obsługę ścieżek ACL. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Brak operacji ACL w sprawdzonym kodzie, brak setfacl i getfacl w PATH oraz dodatkowych uprawnień. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-76642](https://security-tracker.debian.org/tracker/CVE-2026-76642) | bsdutils (1:2.41.5-0+deb13u1); libblkid1 (2.41.5-0+deb13u1); liblastlog2-2 (2.41.5-0+deb13u1); libmount1 (2.41.5-0+deb13u1); libsmartcols1 (2.41.5-0+deb13u1); libuuid1 (2.41.5-0+deb13u1); login (1:4.16.0-2+really2.41.5-0+deb13u1); mount (2.41.5-0+deb13u1); util-linux (2.41.5-0+deb13u1) | Eskalacja uprawnień przez operacje montowania. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. UID 10001, brak capabilities i no-new-privileges. Aplikacja nie potrzebuje operacji mount. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-78408](https://security-tracker.debian.org/tracker/CVE-2026-78408) | bsdutils (1:2.41.5-0+deb13u1); libblkid1 (2.41.5-0+deb13u1); liblastlog2-2 (2.41.5-0+deb13u1); libmount1 (2.41.5-0+deb13u1); libsmartcols1 (2.41.5-0+deb13u1); libuuid1 (2.41.5-0+deb13u1); login (1:4.16.0-2+really2.41.5-0+deb13u1); mount (2.41.5-0+deb13u1); util-linux (2.41.5-0+deb13u1) | Nieuprawnione zarządzanie procesami w cgroups. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Brak zarządzania cgroups przez aplikację i uprzywilejowanego nsenter. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-78409](https://security-tracker.debian.org/tracker/CVE-2026-78409) | bsdutils (1:2.41.5-0+deb13u1); libblkid1 (2.41.5-0+deb13u1); liblastlog2-2 (2.41.5-0+deb13u1); libmount1 (2.41.5-0+deb13u1); libsmartcols1 (2.41.5-0+deb13u1); libuuid1 (2.41.5-0+deb13u1); login (1:4.16.0-2+really2.41.5-0+deb13u1); mount (2.41.5-0+deb13u1); util-linux (2.41.5-0+deb13u1) | Obejście ograniczeń ścieżek podczas montowania. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Brak aktywnych wpisów fstab oraz operacji montowania w kodzie. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-78410](https://security-tracker.debian.org/tracker/CVE-2026-78410) | bsdutils (1:2.41.5-0+deb13u1); libblkid1 (2.41.5-0+deb13u1); liblastlog2-2 (2.41.5-0+deb13u1); libmount1 (2.41.5-0+deb13u1); libsmartcols1 (2.41.5-0+deb13u1); libuuid1 (2.41.5-0+deb13u1); login (1:4.16.0-2+really2.41.5-0+deb13u1); mount (2.41.5-0+deb13u1); util-linux (2.41.5-0+deb13u1) | Przekierowanie uprzywilejowanych operacji bind mount. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Brak uprawnień do uprzywilejowanych bind mount i aktywnych wpisów fstab. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |
| Trivy | [CVE-2026-9538](https://security-tracker.debian.org/tracker/CVE-2026-9538) | perl-base (5.40.1-6+deb13u1) | Wyczerpanie pamięci podczas przetwarzania archiwów TAR. | Czasowa akceptacja ryzyka wyłącznie dla lokalnej demonstracji. Brak poprawki wskazanej dla analizowanego pakietu. Perl jest obecny, ale w sprawdzonym kodzie nie znaleziono przetwarzania niezaufanych archiwów. | Kontrola założeń PASS. Ponowny Trivy nadal wykrywa CVE. Security Gate dopuszcza wyłącznie ocenione wersje pakietów do 09.01.2027, z wyłączeniem tego dnia. |

## 4. Audyt zależności Python

pip-audit zakończył analizę kodem 0 i nie wykrył znanych podatności.

## 5. Dowody techniczne

| Kontrola | Wynik |
| --- | --- |
| UID | 10001 |
| CapEff, CapPrm, CapBnd | 0 |
| NoNewPrivs | 1 |
| Seccomp | 2 |
| Privileged | Nie |
| Port aplikacji | 127.0.0.1:5000 |
| Wolumen | secticket_data:/app/data |
| Aktywne wpisy fstab | Brak |
| Migracje SQLite | 4 wykonane poprawnie |
| SQLite | 3.46.1 |
| Tabele wirtualne | Brak |
| ENABLE_FTS5 i ENABLE_SESSION | Włączone w bibliotece |
| systemd-homed, homectl | Brak w PATH |
| setfacl, getfacl | Brak w PATH |
| mount, nsenter, infocmp, perl | Obecne |
| sqlite3 CLI | Brak w PATH |

Kontrole nie stanowią formalnego dowodu nieosiągalności podatnych funkcji. Akceptacja zakłada zaufanego operatora, lokalne środowisko demonstracyjne i brak niezaufanych baz SQLite.

## 6. Polityka akceptacji ryzyka

- Właściciel polityki: zespół SecTicket.
- Data oceny: 09.12.2026.
- Termin ponownego przeglądu: 16.12.2026.
- Wygaśnięcie akceptacji: 09.01.2027.
- Zakres: wyłącznie lokalna demonstracja.
- Klasyfikacja pozostałych wykryć Trivy: HIGH.
- Ekspozycję oceniono jako ograniczoną przy zachowaniu udokumentowanych warunków.
- Nowe CVE, inne pakiety, inne wersje, dostępne poprawki i CRITICAL blokują CI.
- Po wygaśnięciu polityki pozostałe wykrycia blokują CI.
- Plik .trivyignore.yaml nie zawiera aktywnych wyciszeń.
- Pełny raport HIGH/CRITICAL jest zachowywany jako artefakt CI.

Polityka nie dopuszcza publicznego wdrożenia produkcyjnego. Decyzje wymagają zatwierdzenia przez zespół przed przyjęciem zmian.

## 7. Weryfikacja Security Gate

Lokalny wynik na rzeczywistym raporcie Trivy:

| Parametr | Wynik |
| --- | ---: |
| Wszystkie wykrycia HIGH/CRITICAL | 47 |
| Czasowo zaakceptowane | 47 |
| Blokujące | 0 |

Pięć pierwotnych testów syntetycznych zaliczono: znana podatność, nowe CVE, nowa wersja, CRITICAL i dostępna poprawka.

Rozszerzone testy polityki: 9/9 PASS. Sprawdzono dodatkowo inny pakiet, wygasniecie akceptacji, brak wyniku Debiana i raport bez podatnosci. Skrypt: scripts/test-cve-policy.py.

## 8. Uruchamianie kontroli

- ./security.sh — Bandit i pip-audit.
- ./test.sh — testy regresyjne.
- python3 scripts/test-cve-policy.py — testy polityki CVE.
- ./scripts/check-cve-assumptions.sh secticket:scan — kontrola założeń.
- GitHub Actions — kontrole podczas push, pull request i workflow_dispatch.

## 9. Ograniczenia i wnioski

Nie wykonywano pełnego audytu penetracyjnego ani osobnego audytu zależności npm i zgodności licencyjnej.

Trivy zgłosił ostrzeżenie dotyczące zewnętrznego SBOM. Wyniki należy interpretować w kontekście konkretnego obrazu i aktualności bazy podatności.

Usunięto przyczynę B311 i zaktualizowano pakiety związane z czterema CVE. Pozostałe 11 CVE oceniono indywidualnie i objęto ograniczoną czasowo polityką akceptacji ryzyka.

Wyniki lokalne potwierdzają działanie kontroli. Zdalny przebieg GitHub Actions #16, commit bbf071d: SUCCESS. Wszystkie trzy zadania zaliczone. Czas wykonania: 48 sekund. Security Gate: 47 czasowo zaakceptowanych wykryć, 0 blokujących. Raport Trivy zapisano jako artefakt trivy-security-report (53 KB).

Źródła: raporty Bandit, pip-audit i Trivy z 09.12.2026 oraz Debian Security Tracker (odnośniki w tabeli CVE).
