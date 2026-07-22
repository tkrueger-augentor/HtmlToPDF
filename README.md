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

## Hinweise

- Das PDF entspricht dem Original-Layout der Seite (inkl. Navigation, Werbung
  etc.), es wird kein "Lesemodus" angewendet.
- Bei doppelten Titeln wird automatisch " (2)", " (3)" usw. angehaengt.
- Ungueltige Dateinamenzeichen im Titel werden durch `_` ersetzt.
