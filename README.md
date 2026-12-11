# Seminar „Shortcut Detection with XAI Approaches“

HKA Master, Prof. Waldhorst. Abgabe der Ausarbeitung: 11.01.2027.

## Ordner

- `thesis/` Ausarbeitung in Typst. `main.typ` ist der Einstieg, `biblio.bib` der Zotero-Export, `template/lncs.typ` das LNCS-Template, `chapters/` Abstract und Glossar.
- `forme/` Foliensätze. Alle Decks liegen neben `theme.forme` und `fonts/`, damit die relativen Pfade stimmen.
  - `termin_2.forme`, `zwischenpraesi.forme`, `termin_3.forme`, `abschlusspraesi.forme`
  - `abgaben/` abgegebene PDFs (FK_…)
  - `export/` sonstige gerenderte PDFs, z. B. mit Notizen
- `notes/` Inhaltssammlungen und Besprechungsnotizen (Zwischenpräsi-Inhalte, Quellen-Zusammenfassung)
- `.zotero/` Zotero-Datenverzeichnis mit den PDFs. Nicht verschieben, Zotero greift darüber auf `storage/` zu.

## Befehle

    forme check forme/abschlusspraesi.forme
    forme compile forme/abschlusspraesi.forme -o forme/export/abschlusspraesi.pdf
    typst compile thesis/main.typ
