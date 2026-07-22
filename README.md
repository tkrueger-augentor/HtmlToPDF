# HtmlToPDF

Wandelt eine Liste von URLs automatisiert in PDF-Dateien um. Der Dateiname jedes
PDFs entspricht dem `<title>` der jeweiligen Seite.

## Voraussetzungen

- Windows mit PowerShell
- Microsoft Edge oder Google Chrome (beide bereits vorinstalliert bzw. weit
  verbreitet) - keine weitere Installation noetig

## Verwendung

1. `urls.txt` bearbeiten und pro Zeile eine URL eintragen (Zeilen mit `#` werden
   ignoriert).
2. Skript ausfuehren:

   ```powershell
   .\UrlsToPdf.ps1
   ```

3. Die PDFs liegen anschliessend im Ordner `pdf\`.

### Optionale Parameter

```powershell
.\UrlsToPdf.ps1 -UrlListPath "meine-urls.txt" -OutputDir "ausgabe" -BrowserPath "C:\Pfad\zu\chrome.exe" -VirtualTimeBudgetMs 12000
```

- `-UrlListPath`: Pfad zur Textdatei mit den URLs (Standard: `urls.txt`)
- `-OutputDir`: Zielordner fuer die PDFs (Standard: `pdf`)
- `-BrowserPath`: expliziter Pfad zu Edge/Chrome, falls die automatische
  Erkennung fehlschlaegt
- `-VirtualTimeBudgetMs`: Wartezeit in Millisekunden, damit JavaScript-lastige
  Seiten vollstaendig laden koennen (bei langsamen Seiten erhoehen)

## Als EXE nutzen

Falls du das Skript ohne sichtbares PowerShell-Fenster per Doppelklick starten
willst, kannst du es mit dem Modul `ps2exe` in eine `.exe` verpacken:

```powershell
.\Build-Exe.ps1
```

Das erzeugt `UrlsToPdf.exe` im selben Ordner. Die Parameter funktionieren wie
gewohnt, z. B. `.\UrlsToPdf.exe -OutputDir "ausgabe"`. Wichtig: Die EXE ist nur
ein Wrapper - sie benoetigt weiterhin die in Windows enthaltene
PowerShell-Engine sowie Edge/Chrome auf dem Zielrechner; ein komplett
eigenstaendiges Binary ohne diese Abhaengigkeiten ist damit nicht gemeint.

## Hinweise

- Das PDF entspricht dem Original-Layout der Seite (inkl. Navigation, Werbung
  etc.), es wird kein "Lesemodus" angewendet.
- Bei doppelten Titeln wird automatisch " (2)", " (3)" usw. angehaengt.
- Ungueltige Dateinamenzeichen im Titel werden durch `_` ersetzt.
- Fuer jede URL wird ein frisches, temporaeres Browserprofil (Incognito,
  eigener `--user-data-dir` in einem temp-Ordner) verwendet und danach wieder
  geloescht. Es bleiben keine Cookies, kein Verlauf und kein Cache im
  Standard-Browserprofil zurueck.
