# Hermes Agent na PanelAlpha

Gotowy do wdrożenia Hermes Agent (Nous Research) jako projekt Docker Compose w PanelAlpha Engine.

Rozmawiasz z nim w panelu WWW (Hermes Webapp) pod `https://hermes.wilusz.tech`, po zalogowaniu. Telegram jest opcjonalny — bez tokena bot go nie uruchamia.

## Co jest w środku

- `docker-compose.yml` — serwis `hermes`, obraz `nousresearch/hermes-agent`, port `9120` (panel WWW), nazwany wolumen na `/opt/data`.
- `scripts/prestart.sh` — przed startem wgrywa `config/config.yaml` do wolumenu i czyści resztki przerwanej publikacji zależności.
- `config/config.yaml` — model, panel WWW i narzędzia: czat dostaje **tylko** `web`, `vision`, `skills`, `todo` (bez shella, plików, przeglądarki, crona i wysyłki wiadomości).
- `.env.example` — lista zmiennych, które ustawiasz w panelu.

## Wdrożenie

1. W PanelAlpha: **Add Project → Git** i podaj adres tego repozytorium.
2. Ustaw **Environment variables**:
   - `HERMES_DASHBOARD_BASIC_AUTH_USERNAME` — np. `admin`,
   - `HERMES_DASHBOARD_BASIC_AUTH_PASSWORD` — długie hasło,
   - `HERMES_DASHBOARD_BASIC_AUTH_SECRET` — losowy sekret (`openssl rand -base64 32`),
   - `OPENCODE_GO_API_KEY` — klucz modelu (domyślnie `opencode-go` / `deepseek-v4.1-flash`).
3. Przypisz domenę `hermes.wilusz.tech` do projektu (port 9120).
4. Otwórz `https://hermes.wilusz.tech`, zaloguj się i w **Settings → Providers & Keys** dodaj klucz OpenCode Go (model `deepseek-v4.1-flash`). Klucz z env bywa niewidoczny dla webappki — dodanie go w panelu jest pewne.

Zmiana zmiennej środowiskowej restartuje aplikację. Zmiana `config/config.yaml` w repozytorium wymaga **Rebuild**.

## Bezpieczeństwo

- Jedyny wystawiony port to panel WWW na 9120, za Cloudflare i basic auth.
- Czat nie ma dostępu do shella, plików ani przeglądarki (`platform_toolsets`).
- Brak gniazda Dockera i bind-mountów poza projektem; dane tylko na wolumenie.
- Klucze wyłącznie w zmiennych środowiskowych projektu, nigdy w repozytorium.

Czego to nie chroni: model nadal może zostać zmanipulowany treścią strony (prompt injection), a odpowiedzi mogą być błędne. Nie podawaj mu danych, których nie chcesz wysłać do dostawcy modelu. Hasło do panelu traktuj jak hasło do konta — wyciek oznacza dostęp do czatu.

## Aktualizacja

Zmień tag obrazu w `docker-compose.yml` (np. `v1.0.0` → nowszy) i zrób **Rebuild**. Wolumen z danymi zostaje.

## Zmiana konfiguracji

Edytuj `config/config.yaml` i zrób **Rebuild**. Skrypt `scripts/prestart.sh` wgrywa konfigurację do wolumenu przy każdym starcie kontenera, więc zmiany z repo zawsze wchodzą. Klucz modelu dodany w panelu (Settings → Providers & Keys) jest zapisywany osobno i przetrwa wdrożenie.

## Kopia zapasowa

Wolumen `hermes-data` zawiera konfigurację, sesje i pamięć. PanelAlpha kopiuje nazwane wolumeny przy klonowaniu/stagingu; niezależnie rób okresowy backup na serwerze.

## Logi

`docker logs` w projekcie albo pliki w wolumenie: `/opt/data/logs/gateways/default/current`.
