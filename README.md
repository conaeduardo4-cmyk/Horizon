# Horizon

App desktop per **swap e spawn locali** degli oggetti di Rocket League: tu vedi l'oggetto che vuoi, gli altri vedono quello che hai equipaggiato davvero. Tutto resta sul tuo PC.

Stack: Electron + React + Vite + Tailwind + Motion + Zustand + Supabase (login Discord).

## Avvio
- **Avvia-Horizon.bat**: installa le dipendenze la prima volta e apre l'app in modalità sviluppo.
- **Build-Horizon.bat**: crea l'installer in `release\` e lo avvia.

Serve Node.js 22.12 o più recente.

## Login con Discord: cosa fare su Supabase (una volta sola)

1. **Crea il progetto** su supabase.com → New project. Puoi chiamarlo "Horizon"; tienilo separato da Nexus.
2. **Crea l'app su Discord**: discord.com/developers/applications → New Application → "Horizon".
   - Vai in **OAuth2** e copia **Client ID** e **Client Secret** (Reset Secret se non lo vedi).
   - In **Redirects** aggiungi: `https://<ID-PROGETTO>.supabase.co/auth/v1/callback`
     (l'URL esatto lo trovi nel passo 3, nel riquadro "Callback URL").
3. **Attiva Discord su Supabase**: Authentication → Sign In / Providers → **Discord** → Enable.
   Incolla Client ID e Client Secret → Save.
4. **Autorizza il ritorno all'app**: Authentication → URL Configuration → **Redirect URLs** → Add URL:
   `http://127.0.0.1:47821/callback`
5. **Crea la tabella dei profili**: SQL Editor → New query → incolla tutto il file `supabase/setup.sql` → Run.
6. **Collega l'app**: Project Settings → API (o "API Keys"). Copia **Project URL** e la chiave **anon / public**.
   Copia il file `.env.example` come `.env` e incolla i due valori:
   ```
   VITE_SUPABASE_URL=https://xxxx.supabase.co
   VITE_SUPABASE_ANON_KEY=eyJ...
   ```
7. Riavvia l'app → **Account → Accedi con Discord**.

Come funziona: l'app apre il browser sul login Discord. Dopo l'accesso, Discord torna su `127.0.0.1:47821`, dove l'app è in ascolto, e l'app completa l'accesso. Foto e banner vengono letti da Discord (`/users/@me`) e salvati nella tabella `profiles`.
Il **Client Secret** va solo su Supabase, mai nell'app. Nel file `.env` c'è solo la chiave pubblica, protetta dalle regole RLS.

Il campo `role` della tabella profiles lo cambi tu dal Table Editor (es. `vip`, `admin`); l'app non può modificarlo.

## Lingue
Italiano, English, Español, Français, Deutsch e Português. La lingua si sceglie in Impostazioni; di default è quella del sistema.
Per aggiungerne una: copia il blocco `en` in `src/lib/i18n.js`, traducilo e aggiungilo a `LANGS`.

## Cosa manca
- **Patch dei redirect dentro TAGame.upk** (`electron/engine/engine.cjs` → `patchRedirects`). Per ora "Applica" fa solo il backup.
- Inserimento delle texture nei pacchetti delle auto.

## Dati
Le impostazioni, gli swap, i preset e i backup stanno in `%APPDATA%\DarkkTools`.
