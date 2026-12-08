# Hermes Agent na PanelAlpha

Gotowy do wdrożenia Hermes Agent (Nous Research) jako projekt Docker Compose w PanelAlpha Engine.

Bot działa w kontenerze, gada przez Telegram w trybie long-polling (nie wystawia żadnego portu na świat) i trzyma cały swój stan na wolumenie `hermes-data`.

## Co jest w środku

- `docker-compose.yml` — jeden serwis `hermes`, obraz `nousresearch/hermes-agent`, nazwany wolumen na `/opt/data`.
- `seed/config.yaml` — startowa konfiguracja: Telegram dostaje **tylko** narzędzia `web`, `vision`, `skills`, `todo` (bez shella, plików, przeglądarki, crona i wysyłki wiadomości).
- `.env.example` — lista zmiennych, które ustawiasz w panelu.

## Wdrożenie

1. W PanelAlpha: **Add Project → Git** i podaj adres tego repozytorium.
2. Po utworzeniu projektu wejdź w **Environment variables** i ustaw:
   - `TELEGRAM_BOT_TOKEN` — token z [@BotFather](https://t.me/BotFather),
   - `TELEGRAM_ALLOWED_USERS` — Twoje numeryczne ID (odczytasz je np. przez [@userinfobot](https://t.me/userinfobot)); kilka ID oddziel przecinkami,
   - klucz modelu: domyślnie `OPENCODE_GO_API_KEY` (model `deepseek-v4.1-flash`). Innego dostawcę ustawiasz w `config/config.yaml` (`model.provider`, `model.default`).
3. Zrestartuj projekt (zmiana zmiennej środowiskowej restartuje aplikację; jeśli nie — **Rebuild**).
4. Napisz do bota na Telegramie.

Bez `TELEGRAM_ALLOWED_USERS` bot nie powinien odpowiadać nikomu — to allowlista, nie opcja.

## Bezpieczeństwo

- Bot nie publikuje żadnego portu: Telegram łączy się wychodząco. Na świat wystawiona jest tylko statyczna strona-status na porcie 8080 (`web/`), bez dostępu do agenta.
- Brak dostępu do shella, plików i przeglądarki z poziomu czatu (`platform_toolsets.telegram`).
- Brak gniazda Dockera i bind-mountów poza projektem; dane tylko na wolumenie.
- Klucze wyłącznie w zmiennych środowiskowych projektu, nigdy w repozytorium.

Czego to nie chroni: model nadal może zostać zmanipulowany treścią strony (prompt injection), a odpowiedzi mogą być błędne. Nie podawaj mu danych, których nie chcesz wysłać do dostawcy modelu.

## Aktualizacja

Zmień tag obrazu w `docker-compose.yml` (np. `v1.0.0` → nowszy) i zrób **Rebuild**. Wolumen z danymi zostaje.

## Kopia zapasowa

Wolumen `hermes-data` zawiera konfigurację, sesje i pamięć. PanelAlpha kopiuje nazwane wolumeny przy klonowaniu/stagingu; niezależnie rób okresowy backup na serwerze (`docker run --rm -v <projekt>_hermes-data:/data ...`).

## Logi

`docker logs` w projekcie albo pliki w wolumenie: `/opt/data/logs/gateways/default/current`.
