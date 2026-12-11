# Quellen-Zusammenfassungen – Zwischenpräsentation

**Seminar:** Shortcut Detection with XAI Approaches (HKA, Prof. Waldhorst)
**Stand:** 02.11.2026
**Grundlage:** ausschließlich die PDFs der Zotero-Bibliothek in `.zotero/` (13 Einträge)

Auswahl: Das sind die Quellen, auf denen der Entwurf `forme/zwischenpraesi.forme` aufbaut (Motivation → Grundlagen → CIC-IDS-2017 → Shortcuts → Problemstellung), dazu die zwei Rahmen-Paper des Themas. Die Reihenfolge folgt dem Aufbau der Präsentation.

| # | Quelle | Rolle in der Zwischenpräsi |
|---|--------|----------------------------|
| 1 | Jacobs et al. 2022 | Motivation („Labor top, Realität Flop“), Port-Scan-Shortcut |
| 2 | Sharafaldin et al. 2018 | Datensatz CIC-IDS-2017 |
| 3 | Engelen et al. 2021 | Schwachstellen des Datensatzes, Bot-Shortcut |
| 4 | Geirhos et al. 2020 | Definition Shortcut |
| 5 | Lapuschkin et al. 2019 | Clever Hans, erste XAI-Erkennung |
| 6 | Kauffmann et al. 2025 | Basis-Paper, Röntgen-Beispiel, Ausblick |
| 7 | Arp et al. 2022 | Einordnung: Pitfalls von ML in Security |
| 8 | Maseno et al. 2026 | Framing Netze, Ausblick XAI für IDS |

---

## 1 · Jacobs et al. (2022): AI/ML for Network Security: The Emperor has no Clothes

*Jacobs, Beltiukov, Willinger, Ferreira, Gupta, Granville. ACM CCS ’22, Los Angeles, S. 1537–1551. DOI 10.1145/3548606.3560609*

**Kernaussage:** Viele ML-Modelle für Netzsicherheit sind *unterspezifiziert*: Die hohe Testgenauigkeit kommt nicht daher, dass das Modell das eigentliche Problem gelernt hat. Sie kommt von induktiven Verzerrungen (Shortcuts, Scheinkorrelationen), und die Modelle versagen bei Verteilungsverschiebung (o.o.d.).

**Methode – Trustee:** Ein modellagnostisches Framework. Es extrahiert aus einem Black-Box-Modell und dessen Trainingsdaten einen **Entscheidungsbaum mit hoher Fidelity** (der Baum ahmt das Modell nach, gemessen per F1 zwischen Baum- und Modellvorhersage). Dazu kommt ein *Trust Report*. Die Technik: Teacher-Student-Ansatz aus dem Imitation Learning, Top-k-Pruning (nur die k wichtigsten Äste bleiben übrig) und Stabilitätsauswahl über mehrere Läufe. Trustee ist eine **globale Post-hoc-Erklärung**. Lokale Methoden wie LIME/SHAP halten die Autoren für diese Frage für ungeeignet.

**Fallstudien (Auswahl):**

- **VPN vs. Non-VPN (1D-CNN, ISCX):** Ein Baum mit 3 Knoten reproduziert das Modell perfekt (F1 = 1,0). Das Modell nutzt einzelne Header-Bytes. Weil Non-VPN-Pakete immer einen Ethernet-Header haben und VPN-Pakete meist nicht, verschieben sich die Bytes: Byte 49 ist mal das IP-Protokollfeld, mal ein Byte der MAC-Adresse. Werden die ersten 128 Bytes randomisiert, fällt der F1-Wert auf 0,40.
- **Heartbleed (Random Forest, CIC-IDS-2017):** Das Modell erkennt Heartbleed nur an „Bwd Packet Length Max“ bzw. „Bwd IAT Total“, weil die Verbindungen im Datensatz nie geschlossen wurden. Die Autoren erzeugen 1.000 neue Heartbleed-Angriffe mit geschlossener Verbindung: **F1 = 0, kein einziger Angriff erkannt.** Zusätzlich gibt es einen Port-Shortcut bei SSH/FTP-Patator (Zielport ≤ 21,5 / 22,5).
- **nPrintML-IDS (AutoML, 4.480 Bit-Features, CIC-IDS-2017):** Reproduziert mit F1 = 0,999. Der Baum trennt Benign von den Angriffen über **Bits des IP-TTL-Felds**. Der Grund: Die Angreifer standen außerhalb des Netzes, Kali Linux setzt TTL 64, Windows 8.1 (DDoS) TTL 128. Auch nachdem TTL und andere Features entfernt wurden, findet das Modell neue Shortcuts (nur TCP-Options-Bits: F1 = 0,99), ein Fall von „Curse of Dimensionality“.
- **Port Scan:** Das Modell erkennt Scans am **Fehlen eines zweiten Pakets** (Auffüllwert −1). In der nPrint-Version des Datensatzes bestehen Scans fast nur aus einem einzelnen SYN. Echte Angreifer schicken ein RST hinterher (wegen der SYN-Cookie-Abwehr), dann greift die Regel nicht mehr.
- **Campus-Validierung (UCSB):** 12 h echter Verkehr, gelabelt mit Suricata (1.344 DoS-, 1.366 Port-Scan-, 1.337 Benign-Flows). nPrintML erreicht dort im Mittel **Precision 0,256, Recall 0,315, F1 0,282**. DoS: 0,0, Port Scan: F1 0,13.
- Weitere Fälle (Kitsune, IoT-Fingerprinting, Pensieve) stehen nur im Tech-Report.

**Wichtige Einschränkung (eigenes Argument der Autoren):** Wird ein Shortcut gefunden, ist bewiesen, dass das Modell nicht vertrauenswürdig ist. Findet man keinen, ist das **kein** Beweis für Vertrauenswürdigkeit. Die Auswertung bleibt manuelle Expertenarbeit.

**Für die Präsi:** Folie „Im Labor top, in der Realität ein Flop“ (Campus-Recall 0,32, DoS 0) und Folie „Vom Datenfehler zum Shortcut“ (Port Scan). Hinweis: Die „> 99 %“ auf der linken Seite stammen laut Jacobs aus *anderen* Arbeiten auf CIC-IDS-2017. Das steht so auch schon in den Notizen.

---

## 2 · Sharafaldin, Habibi Lashkari & Ghorbani (2018): Toward Generating a New Intrusion Detection Dataset and Intrusion Traffic Characterization

*ICISSP 2018, S. 108–116. DOI 10.5220/0006639801080116*

**Kernaussage:** Ältere IDS-Datensätze (DARPA98, KDD’99, ISCX2012 …) sind veraltet, anonymisiert oder zu wenig vielfältig. Die Autoren erstellen deshalb **CIC-IDS-2017**, der alle **11 Kriterien** des Bewertungsrahmens von Gharib et al. (2016) erfüllen soll.

**Aufbau des Datensatzes:**

- Testbed mit getrenntem **Victim-Netz** (Windows, Ubuntu, macOS, Webserver) und **Attack-Netz** (überwiegend Kali Linux, für DDoS mehrere Windows-8.1-Rechner), verbunden über das Internet.
- **Normaler Verkehr** kommt von *B-Profile*-Agenten (Java). Sie wurden auf menschlichem Verhalten trainiert und nutzen HTTP(S), FTP, SSH und E-Mail.
- **Aufnahme:** Mo, 3.7.2017, 9:00 bis Fr, 7.7.2017, 17:00. Montag nur Benign, danach Tag für Tag Angriffe: Brute Force FTP/SSH (Patator), DoS (Slowloris, Slowhttptest, Hulk, GoldenEye), Heartbleed (Heartleech), Web-Angriffe auf DVWA (Brute Force, XSS, SQL-Injection), Infiltration (Metasploit), Botnet (Ares), DDoS (LOIC), Port Scan (Nmap mit vielen Flags).
- **Features:** Mit **CICFlowMeter** werden über 80 Flow-Features berechnet (Dauer, Paketzahlen, Längen, Inter-Arrival-Times, Flags …). Ein Flow ist durch das 5-Tupel definiert. **Gelabelt wurde nach Zeitplan** der Angriffe (IP + Zeitfenster).
- **Evaluation:** Feature-Ranking per RandomForestRegressor je Angriffsklasse. 7 Klassifikatoren, gewichtete Mittelwerte: RF Pr 0,98 / Rc 0,97 / F1 0,97, ID3 0,98, KNN 0,96, Naive Bayes F1 0,04.

**Kritische Einordnung (für die Arbeit wichtig):** Die Kennzahlen sind nur **gewichtete Gesamtwerte**. Es gibt keine Werte pro Klasse, obwohl der Datensatz stark unausgeglichen ist. Das kritisieren Engelen et al. ausdrücklich. Die Wahl der Angreifer-Betriebssysteme und das Labeling nach Zeitfenster sind genau die Stellen, aus denen später Shortcuts entstehen (TTL: Jacobs; Attempted-Flows: Engelen).

**Für die Präsi:** Folie „Der Datensatz CIC-IDS-2017“ (Testnetz, simulierte Nutzer, Tools, Flow-Tabelle mit rund 80 Features plus Label).

---

## 3 · Engelen, Rimmer & Joosen (2021): Troubleshooting an Intrusion Detection Dataset: the CICIDS2017 Case Study

*KU Leuven (imec-DistriNet). Erschienen beim WTMC-Workshop 2021 (IEEE Security and Privacy Workshops). Im PDF steht nur der Download-Pfad „WTMC2021“; **im Zotero-Eintrag fehlen Autoren, Jahr und Venue, bitte nachtragen.***

**Kernaussage:** CIC-IDS-2017 wird meist ungeprüft übernommen. Eine manuelle Analyse der Pipeline (Angriffssimulation → Flow-Bildung → Labeling → Feature-Extraktion → Benchmark) deckt Fehler auf, die die Evaluation massiv verzerren. Gesamtkennzahlen verdecken diese Fehler.

**Gefundene Probleme:**

- **TCP-Appendices (Flow-Bildung):** CICFlowMeter beendet einen Flow schon beim *ersten* FIN-Paket. Laut TCP-Spezifikation ist die Verbindung erst nach FIN von beiden Seiten beendet. Die restlichen Pakete (meist ACK + FIN) bilden einen eigenen Flow mit demselben Label: **25,9 % des gesamten Datensatzes**, in manchen Angriffsklassen bis zu 50 %.
- **RST wird ignoriert:** RST beendet in CICFlowMeter keinen Flow. Nach einem Timeout kann außerdem die Richtung des Flows vertauscht sein, und weil das Labeling von der Richtung abhängt, werden Angriffe teils als Benign gelabelt.
- **Labeling nur nach IP + Zeitfenster:** Was im Fenster zwischen Angreifer und Opfer läuft, gilt als Angriff, auch Flows **ohne Nutzdaten**. Web Brute Force und XSS bestehen überwiegend aus solchen leeren Flows. Bei Bot werden 2 von 3 Verbindungen zum C&C-Server abgelehnt. Bei DoS kommen nach dem Absturz des Servers viele fehlgeschlagene Verbindungen hinzu. Vorschlag: eine neue Klasse **„X – Attempted“**.
- **DoS Hulk falsch implementiert:** Das Tool setzt `Connection: Close` statt `Keep-Alive`, der Angriff ist damit wirkungslos.
- **Shortcut-Features in der CSV:** Flow ID, IPs, Ports und Timestamp sind noch enthalten und sollten nicht trainiert werden.
- **Benchmark:** Es fehlen Werte pro Klasse, obwohl die Daten stark unausgeglichen sind (Original: 2.271.326 Benign gegen z. B. 11 Heartbleed und 21 SQL-Injection).

**Experiment (Random Forest, 75/25-Split):** Drei Versionen: Original → Intermediate (Appendices repariert) → Final (Payload-Filter). Über 20 % der Traces werden neu gebaut oder neu gelabelt.

- Accuracy und gewichteter Mittelwert bleiben in allen drei Versionen bei **0,99**. Pro Klasse ändert sich aber viel.
- Original: **Bot F1 0,60**, Web Brute Force F1 0,77, XSS 0,18, Infiltration 0,81.
- **Shortcuts nachgewiesen per Feature Importance:** Das Modell unterscheidet Appendices verschiedener Klassen über 4 eigentlich irrelevante Features (Fwd Header Len, Total Fwd Pkt, Min Seg Size Fwd, Init Win bytes Fwd). **Bot wird an RST-Paketen erkannt**, also an fehlgeschlagenen Verbindungen statt an Botnet-Verkehr. Nach der Korrektur lernt das Modell z. B. bei Slowhttptest die Inter-Arrival-Time, also das Merkmal, auf das auch ein Analyst schauen würde.
- Auch der Nachfolger CSE-CIC-IDS2018 hat Fehler in der Flow-Bildung.

**Empfehlung der Autoren:** Kennzahlen pro Klasse, **Feature-Importance-Analyse als Sanity Check** und manuelle Prüfung von Fehlklassifikationen. Das ist der direkte Übergang zu XAI.

**Für die Präsi:** Folie „Schwachstellen des Datensatzes“ (Ungleichgewicht, 25,9 % Appendices, grobes Labeling) und Folie „Vom Datenfehler zum Shortcut“ (Bot: RST, F1 0,60 bei Gesamtwert 0,99).

---

## 4 · Geirhos et al. (2020): Shortcut Learning in Deep Neural Networks

*Geirhos, Jacobsen, Michaelis, Zemel, Brendel, Bethge, Wichmann. Nature Machine Intelligence 2, 665–673. DOI 10.1038/s42256-020-00257-z (in Zotero liegt die arXiv-Version v5)*

**Kernaussage (Perspective-Artikel):** Viele scheinbar verschiedene Schwächen von Deep Learning sind Symptome *eines* Problems, des **Shortcut Learning**. Die Definition: **„Shortcuts are decision rules that perform well on standard benchmarks but fail to transfer to more challenging testing conditions, such as real-world scenarios.“**

**Inhalt:**

- **Biologische Analogien:** Ratten „unterscheiden Farben“ in Wirklichkeit am Geruch der Farbe (*unintended cue learning*). Die Schülerin Alice lernt verstehend, Bob lernt auswendig (*surface learning*), und im Multiple-Choice-Test schneidet Bob besser ab.
- **Taxonomie der Entscheidungsregeln** (verschachtelte Mengen): alle Regeln ⊃ Regeln, die die Trainingsdaten lösen (inkl. Overfitting) ⊃ Regeln, die den i.i.d.-Test lösen (**inkl. Shortcuts**) ⊃ intendierte Lösung, die auch o.o.d. funktioniert. Spielzeugbeispiel Sterne/Monde: Das Netz klassifiziert nach der *Position* statt nach der Form, und im o.o.d.-Test ist es nur noch auf Zufallsniveau.
- **Woher Shortcuts kommen:** (a) *Shortcut-Gelegenheiten* in den Daten (Kuh auf Gras, Krankenhaus-Token auf dem Röntgenbild), die auch bei „Big Data“ nicht verschwinden. (b) *Diskriminatives Lernen* nimmt irgendein ausreichendes Merkmal (Textur statt Form).
- **Warum sie gelernt werden:** „Principle of Least Effort“. Die induktive Verzerrung ergibt sich aus Architektur, Daten, Verlustfunktion und Optimierung.
- Beispiele: Pneumonie-Erkennung, die in neuen Kliniken versagt (das Modell erkennt das Krankenhaus am Metall-Token), Bildbeschreibung ohne Blick aufs Bild, QA-Modelle, die nur den letzten Satz lesen.

**Vier Empfehlungen:** (1) Shortcuts sind allgegenwärtig, Zusammenhänge erkennen. (2) Ergebnisse vorsichtig interpretieren, nicht vorschnell „Fähigkeiten“ zuschreiben. (3) **o.o.d.-Tests zur Regel machen**, i.i.d.-Tests reichen nicht. (4) Verstehen, was eine Lösung leicht lernbar macht.

**Für die Präsi:** Folie „Was ist ein Shortcut?“ (Definition, i.i.d. vs. o.o.d.). Die Taxonomie-Grafik eignet sich gut als Abbildung (nachzeichnen, mit Quellenangabe). Abgrenzung: Kauffmann et al. definieren „Clever Hans“ eigenständig und grenzen den Begriff in Supplementary Note D von Shortcut Learning ab.

---

## 5 · Lapuschkin et al. (2019): Unmasking Clever Hans predictors and assessing what machines really learn

*Lapuschkin, Wäldchen, Binder, Montavon, Samek, Müller. Nature Communications 10, 1096. DOI 10.1038/s41467-019-08987-4*

**Kernaussage:** Standardkennzahlen (Test-Fehler, Spielpunkte) können nicht unterscheiden, ob ein Modell eine valide Strategie gelernt hat oder eine **Clever-Hans-Strategie**, also eine, die auf Scheinkorrelationen beruht. Erklärungsmethoden können das sichtbar machen.

**Methoden:**

- **LRP (Layer-wise Relevance Propagation):** Die Vorhersage wird schichtweise auf die Eingabe zurückverteilt. Das Ergebnis ist eine Heatmap der Relevanz pro Pixel bzw. Feature.
- **SpRAy (Spectral Relevance Analysis):** Die LRP-Heatmaps vieler Beispiele werden per **Spektralclustering** gruppiert. So findet man *halbautomatisch* typische Entscheidungsstrategien auf großen Datensätzen, ohne jede Heatmap einzeln anzusehen.

**Fallbeispiele:**

- **Pferde-Klassifikator (Fisher Vector, PASCAL VOC 2007):** Die Heatmap zeigt auf ein **Copyright-/Quellen-Tag** unten links, das in etwa einem Fünftel der Pferdebilder vorkommt. Ohne Tag wird das Pferd nicht mehr erkannt. Mit Tag wird aus einem Ferrari ein „Pferd“. Ein DNN mit ähnlicher Genauigkeit schaut dagegen auf Pferd und Reiter.
- **Atari Pinball:** Der Agent „schubst“ den Tisch (Nudging) und ignoriert die Flipper völlig. Er nutzt also eine Lücke im Spiel aus.
- **Atari Breakout (Positivbeispiel):** Die Relevanz wandert im Lauf des Trainings von Ball → Schläger → Ecken. Der Agent lernt, Tunnel zu graben, eine echte Strategie.

**Für die Präsi:** Folie „Was ist ein Shortcut?“ (Pferd mit Quellen-Tag als anschauliches Beispiel) und Ursprung des Begriffs „Clever Hans“ im ML. LRP und SpRAy sind die methodischen Vorläufer von Kauffmann et al. 2025 und gehören eher in die Abschlusspräsi.

---

## 6 · Kauffmann et al. (2025): Explainable AI reveals Clever Hans effects in unsupervised learning models ⭐ Basis-Paper

*Kauffmann, Dippel, Ruff, Samek, Müller, Montavon. Nature Machine Intelligence 7, 412–422. DOI 10.1038/s42256-025-01000-2*

**Kernaussage:** CH-Effekte sind auch im **unüberwachten Lernen** weit verbreitet (Representation Learning/Foundation Models, Anomalieerkennung). Das ist besonders gefährlich, weil sich ein fehlerhaftes unüberwachtes Modell auf **alle Downstream-Modelle vererbt**. XAI kann diese Effekte direkt im unüberwachten Modell finden, ohne Labels und ohne konkrete Downstream-Aufgabe.

**Definition CH-Effekt:** Ein Modell stützt sich auf Merkmale, die in einem bestimmten Setting (wegen einer Scheinkorrelation mit dem echten Signal) vorhersagekräftig sind, auf neuen Daten aber nicht mehr. Die Folge ist ein deutlicher Leistungsabfall.

**XAI-Methoden:**

- **BiLRP:** Erweitert LRP auf **Ähnlichkeiten** im Repräsentationsraum. Die Ähnlichkeit zweier Bilder wird auf *Paare* von Eingabemerkmalen zerlegt und als bipartiter Graph dargestellt.
- **LRP + Virtual Inspection Layer:** Ein in das Modell eingefügtes Schichtpaar DCT → inverse DCT, das die Vorhersage nicht verändert. Damit lassen sich Anomalie-Scores gemeinsam nach **Pixeln und Frequenzen** erklären (Methode aus Vielhaben et al. 2024).

**Ergebnisse:**

- **COVID-19 mit PubMedCLIP:** NIH-Daten (alt, ohne COVID) werden mit GitHub-Daten (COVID, heterogen) gemischt. Downstream-Klassifikator: balancierte Accuracy 87,5 % (FPR 18 %), auf der GitHub-Untergruppe nur 81,7 % mit **FPR 51 %**. BiLRP zeigt: Die Ähnlichkeit entsteht aus **Textannotationen im Röntgenbild**. Dafür brauchte BiLRP keine Herkunfts-Metadaten.
- **ImageNet mit CLIP/SimCLR/Barlow Twins:** CLIP nutzt **Text-Logos** (Truck: 84,7 % → 80,3 %, wenn auf jedes Bild ein Logo gesetzt wird). SimCLR und Barlow Twins verstärken **Menschen im Bild** statt Fischen (81,4 → 74,8 % bzw. 83,2 → 75,8 %).
- **Anomalieerkennung MVTec-AD mit D2Neighbors** (Abstand zu den Nachbarn im Pixelraum): F1 0,91, aber ein Teil des Scores stammt aus **hochfrequentem Rauschen** im Hintergrund. Nach dem Wechsel auf Resizing mit Antialiasing (ein harmloses „Software-Update“) fällt F1 auf 0,82, und die **FNR steigt von 4 auf 23 %**. PatchCore ist ähnlich betroffen (0,92 → 0,86).
- **Ursache:** Weniger die Daten als vielmehr die **Lernmaschine selbst**. Objektive wie Crop-Matching oder Bild-Text-Matching verstärken bestimmte Merkmale, und Distanzfunktionen können keine Invarianz gegen irrelevante Richtungen aufbauen.
- **Mitigation direkt im unüberwachten Modell:** CLIP-Aktivationen entfernen, die auf Logos reagieren (80,3 → 83,6 %). Ein Blur-Layer vor D2Neighbors (0,82 → 0,92). Davon profitieren alle Downstream-Aufgaben.
- Die Übertragung auf andere Modalitäten (z. B. Anomalieerkennung in Zeitreihen) halten die Autoren für „straightforward“. **Genau hier setzt das Framing auf Netzwerk-IDS an** (unüberwachte NIDS wie Kitsune, Mirsky et al. 2018).

**Für die Präsi:** Folie „Was ist ein Shortcut?“ (Röntgen-Beispiel mit Textmarkierungen). Im Ausblick als Brücke: XAI findet CH-Effekte auch ohne Labels, und das ist relevant für anomaliebasierte IDS.

---

## 7 · Arp et al. (2022): Dos and Don’ts of Machine Learning in Computer Security

*Arp, Quiring, Pendlebury, Warnecke, Pierazzi, Wressnegger, Cavallaro, Rieck. USENIX Security ’22, S. 3971–3988*

**Kernaussage:** ML in der IT-Sicherheit leidet an **10 typischen Pitfalls** entlang des ML-Workflows. In einer Analyse von 30 Top-Security-Papern (10 Jahre) hat **jedes Paper mindestens drei** davon, die einzelnen Pitfalls betreffen 17–90 % der Paper. Nur 22 % der Fälle werden im Text überhaupt diskutiert.

**Die 10 Pitfalls:**

- *Daten:* P1 Sampling Bias, P2 Label Inaccuracy
- *System:* P3 Data Snooping, **P4 Spurious Correlations** („Artifacts unrelated to the security problem create shortcut patterns for separating classes“), P5 Biased Parameter Selection
- *Evaluation:* P6 Inappropriate Baseline, P7 Inappropriate Performance Measures, P8 Base Rate Fallacy
- *Einsatz:* **P9 Lab-Only Evaluation**, P10 Inappropriate Threat Model

**NIDS-Fallstudie:** Auf dem Mirai-Datensatz von Mirsky et al. (Kitsune) erreicht eine **einfache Boxplot-Schwelle auf der Paketrate** (10-s-Fenster) AUC 0,998, das Autoencoder-Ensemble Kitsune 0,968. Der Grund: Der Angriff ist im Datensatz „overly conspicuous“, und aller Benign-Verkehr endet bei Angriffsbeginn (Hinweis auf P4). Das zeigt P6 (fehlende einfache Baseline) und P9 (Laborevaluation). Zu P4 empfehlen die Autoren ausdrücklich **Erklärungsmethoden**, um zu prüfen, worauf ein Modell achtet.

**Für die Präsi:** Optional als Einordnung auf der Folie „Problemstellung“: Shortcuts (P4) sind kein Einzelfall, sondern ein anerkanntes Methodenproblem der Security-Community. Passt auch gut in Kapitel 2 der Arbeit.

---

## 8 · Maseno, Sun & Wang (2026): Reliability auditing of explanations for machine-learning-based intrusion detection systems ⭐ Framing Netze

*Journal of Computer Virology and Hacking Techniques 22, Artikel 80. DOI 10.1007/s11416-026-00664-7 (Open Access)*

**Kernaussage:** In IDS-Arbeiten wird XAI (meist SHAP, LIME) fast nur *deskriptiv* eingesetzt, mit Grafiken. Ob die Erklärungen **zuverlässig** sind, wird kaum geprüft. Die Autoren schlagen ein quantitatives Audit-Framework vor, denn **hohe Detektionsleistung heißt nicht, dass die Erklärungen vertrauenswürdig sind.**

**Framework (drei Dimensionen):**

- **Konsistenz:** Rangkorrelation zwischen SHAP-Wichtigkeit und *Permutation Importance* (ΔAUC). Stimmt „wichtig laut Erklärung“ mit „wichtig für die Leistung“ überein? Wenn nicht, liegt ein *Attribution-Impact-Mismatch* vor.
- **Faithfulness:** Sufficiency- und Comprehensiveness-Tests durch Neutraining mit bzw. ohne die Top-k-Features (k = 3, 5, 10), angelehnt an ROAR.
- **Robustheit:** Stabilität der Rankings über mehrere Trainingsläufe und **Spurious-Feature-Injection**, also ein künstlich eingefügter Shortcut. Erkennt die Erklärung ihn, und verzerrt er das Ranking?
- Zusammengefasst wird das in einem **XAI-Reliability-Radarprofil**.

**Evaluation:** UNSW-NB15 und ToN-IoT, je mit XGBoost, Random Forest und Logistic Regression. Die finale Bewertung erfolgt auf einem unberührten Testset. RF/XGBoost erreichen auf UNSW-NB15 ROC-AUC ≈ 0,986 und F1 ≈ 0,92, auf ToN-IoT ≈ 0,999 bzw. 0,99. LR ist schwächer (ToN-IoT F1 0,61), liefert aber die **stabilsten Erklärungen**. Bestes Gesamtpaket: XGBoost auf ToN-IoT, RF auf UNSW-NB15. Eingefügte Shortcut-Signale können verzerren, welche Features wichtig erscheinen.

**Einschränkungen:** Nur tabellarische Flow-Features, klassische Modelle, keine Cross-Dataset-Tests. Als Zukunft nennen die Autoren ausdrücklich Cross-Dataset-Transfer, „where shortcut learning is more likely to emerge“.

**Für die Präsi:** Gehört eher in die Abschlusspräsi. In der Zwischenpräsi als Ausblick auf der Folie „Problemstellung & Ausblick“: Selbst wenn man XAI einsetzt, muss man prüfen, ob die Erklärung stimmt. Wichtiger Gedanke für die Arbeit: Eine Erklärung kann *korrekt* beschreiben, was das Modell tut, und trotzdem irreführen, weil das Modell selbst einen Shortcut nutzt.

---

## Weitere Quellen in Zotero (nicht zusammengefasst, eher für Arbeit und Abschlusspräsi)

- **Ye et al. (2025):** *The Clever Hans Mirage*, Survey zu Spurious Correlations (Preprint v3)
- **Kauffmann, Müller & Montavon (2020):** *Towards explaining anomalies*, Deep Taylor Decomposition für One-Class-Modelle (Pattern Recognition)
- **Vielhaben et al. (2024):** *XAI for time series via Virtual Inspection Layers* (Pattern Recognition), Methode hinter dem Frequenz-LRP in Kauffmann 2025
- **Holland et al. (2021):** *New Directions in Automated Traffic Analysis* (nPrint, CCS ’21), das Modell, das Jacobs et al. untersuchen
- **Mirsky et al. (2018):** *Kitsune*, unüberwachtes NIDS aus Autoencodern (NDSS ’18)

## Hinweise zur Zotero-Bibliothek

- Eintrag **„(PDF) Troubleshooting an Intrusion Detection Dataset …“** hat keine Autoren und kein Datum. Ergänzen: Engelen, G., Rimmer, V., Joosen, W. (2021), IEEE Security and Privacy Workshops (SPW), WTMC.
- **Geirhos et al.**: PDF ist die arXiv-Fassung. Zitiert werden sollte die Nature-MI-Fassung (Nature Machine Intelligence 2, 665–673).
- Der Entwurf zitiert Engelen et al. bereits. Sonst ist jede Quelle des Entwurfs in Zotero vorhanden.
