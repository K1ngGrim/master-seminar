# Zwischenpräsentation – Inhalte mit Quellverweisen

**Seminar:** Shortcut Detection with XAI Approaches, HKA Master, Prof. Waldhorst
**Autor:** Florian Kaiser
**Stand:** 05.11.2026 (abgeglichen mit `forme/zwischenpraesi.forme`)
**Rahmen:** 10 min, max. 8–10 Folien, Publikum auf Informatik-Bachelor-Niveau (jeder Fachbegriff wird beim ersten Auftreten erklärt)

---

## Grundsätze aus Termin 2 und der Besprechung

- **Die Zwischenpräsi setzt die Motivation.** Sie erklärt, *warum* Shortcuts in ML-basierten IDS ein Problem sind und *woher* sie kommen.
- **Keine XAI-Methoden** (Trustee, LRP, SHAP …). Sie kommen erst in die Abschlusspräsi. Die Zwischenpräsi nennt nur die Frage, die diese Methoden beantworten sollen.
- Die Abschlusspräsi ist eigenständig und setzt nichts aus der Zwischenpräsi voraus.
- **Auf den Folien Alltagssprache.** Kennzahlen wie F1 oder Recall und Detailzahlen stehen in den Sprechernotizen, auf den Folien bleiben nur wenige Blickfang-Zahlen.
- Kein Mittelpunkt als Trennzeichen in Texten und Folien.
- **Leitfrage der Zwischenpräsi** (aus Termin 2): *Welche Shortcuts wurden in ML-basierten IDS nachgewiesen, und worauf gehen sie zurück?*
- **Gliederung laut Besprechung:**
  1. **Motivation:** Warum Shortcuts schlecht sind
  2. **Grundlagen:** Shortcuts / Clever Hans, dazu Netzwerkverkehr für Nicht-Netzwerker
  3. **Kern:** Wie ist der Datensatz aufgebaut?
     - Was begünstigt Shortcuts?
     - Sind die Metriken noch aussagekräftig?
  4. **Problemstellung & Ausblick** (Übergang zur Abschlusspräsi)

## Kurzbelege (Zotero-Bibliothek)

| Kürzel | Quelle |
|---|---|
| **[Arp22]** | Arp et al. (2022): *Dos and Don’ts of Machine Learning in Computer Security*. USENIX Security ’22 |
| **[Eng21]** | Engelen, Rimmer & Joosen (2021): *Troubleshooting an Intrusion Detection Dataset: the CICIDS2017 Case Study*. IEEE SPW (WTMC) |
| **[Gei20]** | Geirhos et al. (2020): *Shortcut learning in deep neural networks*. Nature Machine Intelligence 2 |
| **[Jac22]** | Jacobs et al. (2022): *AI/ML for Network Security: The Emperor has no Clothes*. ACM CCS ’22 |
| **[Kau25]** | Kauffmann et al. (2025): *Explainable AI reveals Clever Hans effects in unsupervised learning models*. Nature Machine Intelligence 7 |
| **[Lap19]** | Lapuschkin et al. (2019): *Unmasking Clever Hans predictors and assessing what machines really learn*. Nature Communications 10 |
| **[Mas26]** | Maseno, Sun & Wang (2026): *Reliability auditing of explanations for ML-based IDS*. J. Computer Virology and Hacking Techniques 22 |
| **[Sha18]** | Sharafaldin, Habibi Lashkari & Ghorbani (2018): *Toward Generating a New Intrusion Detection Dataset …*. ICISSP 2018 |
| **[Ye25]** | Ye et al. (2025): *The Clever Hans Mirage: A Comprehensive Survey on Spurious Correlations in ML*. Preprint |

Die Verweise geben, wo möglich, Abschnitt, Tabelle oder Abbildung an. So lässt sich jede Zahl in der PDF nachschlagen.

---

## Folienplan im Überblick (≈ 10 min)

| # | Folie | Teil | Zeit |
|---|---|---|---|
| 1 | Titel | – | 0:15 |
| 2 | Motivation | Motivation | 1:30 |
| 3 | Was ist ein Shortcut? | Grundlagen | 1:30 |
| 4 | Warum sind Shortcuts ein Problem? (mit Leitfrage) | Grundlagen | 1:15 |
| 5 | Der Datensatz CIC-IDS-2017 (mit Begriffen Port, TTL, FIN, RST) | Datensatz | 1:30 |
| 6 | Was begünstigt Shortcuts? (Ursache und daraus gelernter Shortcut) | Datensatz | 1:45 |
| 7 | Sind Metriken noch aussagekräftig? | Datensatz | 1:00 |
| 8 | Fazit & Ausblick | Fazit | 1:00 |
| – | Quellen (Backup) | – | – |

---

> **Umbau 10.11.2026:** Das Deck wurde auf 7 Inhaltsfolien gekürzt (vorher ca. 14 min). Roter Faden: Labor gut, Realität schlecht → Shortcut als Erklärung → **warum das ein Problem ist** + Leitfrage → Datensatz → Ursachen mit Beispielen → Metriken → Fazit. Zusammengelegt: Generalisierung in Folie 3/4 (Taxonomie-Grafik entfällt), Netzwerkgrundlagen als Begriffskasten in Folie 5, Ursachen und Beispiele in Folie 6. Die Abschnitte unten nach altem Folienplan bleiben als Inhalts- und Belegsammlung erhalten. Vorversion: `forme/zwischenpraesi_10folien.forme`.

## Folie 1 – Titel

- **Titel:** Shortcuts in ML-basierten Intrusion-Detection-Systemen
- **Untertitel:** Zwischenpräsentation im Seminar von Prof. Waldhorst
- **Sprechernotiz:** Heute geht es um das Problem: Warum lernen KI-Modelle zur Angriffserkennung manchmal das Falsche, und woran liegt das? Wie man das aufdeckt, zeige ich in der Abschlusspräsentation.

---

# Teil 1 – Motivation: Warum Shortcuts schlecht sind

## Folie 2 – Motivation

**Kernaussage:** Benchmark-Werte sagen wenig darüber, wie ein Modell im echten Netz abschneidet.

**Einordnung IDS** (auf der Folie nur eine Zeile oben: „Ein IDS ist eine Alarmanlage fürs Netzwerk. ML-basierte IDS lernen aus Beispielen.“, der Rest in den Notizen):

- Ein (Netzwerk-)IDS überwacht den internen und externen Datenverkehr und sucht nach bösartigen Aktivitäten. **[Eng21, Abschn. I]**
- **Klassisch:** feste, von Hand geschriebene Regeln. Damit werden nur bekannte Angriffe erkannt.
- **ML-basiert:** Das Modell lernt Muster aus gelabelten Beispielen. ML hat IDS von „simple rule-based systems“ zu „intelligent automated decision-making engines“ weiterentwickelt. **[Eng21, Abschn. I]**
- **Aber:** Betreiber setzen solche Modelle in der Praxis nur zögerlich ein, weil sie Black Boxes sind und niemand sieht, *wie* sie entscheiden. **[Jac22, Abschn. 1]**

**Auf der Folie:** „> 99 %“ gegen „1 von 3“, darunter die Frage „Was hat das Modell im Labor eigentlich gelernt?“. Heartbleed und alle Detailwerte nur in den Notizen.

**Inhalte:**

- **Labor:** Mehrere Arbeiten berichten auf dem Benchmark CIC-IDS-2017 durchschnittliche Precision und Recall **über 99 % für alle Klassen**. Jacobs et al. konnten das reproduzieren. **[Jac22, Abschn. 7.3]**
- **Realität:** Ein auf CIC-IDS-2017 trainiertes Modell (nPrintML) wurde mit 12 h echtem Verkehr aus dem Campus-Netz der UCSB getestet, gelabelt mit dem regelbasierten IDS Suricata. **[Jac22, Abschn. 7.4]**
  - Mittlerer **Recall 0,315** (≈ jeder dritte Angriff erkannt), Precision 0,256, F1 0,282
  - **DoS: kein einziger Angriff erkannt** (F1 0,0), Port Scan F1 0,13
  - **[Jac22, Tab. 5]**
- Weiteres Beispiel: Heartbleed wird im Benchmark perfekt erkannt (F1 1,0). Bei 1.000 neu erzeugten Heartbleed-Angriffen, bei denen nur die Verbindung danach ordnungsgemäß geschlossen wird, liegt **F1 bei 0**. **[Jac22, Abschn. 7.3, Tab. 4]**
- **Warum das schlimm ist:**
  - Benchmarks sollen zwei Dinge leisten: die Leistung in der Praxis abschätzen und Verfahren vergleichbar machen. Beides hängt an der Datenqualität. **[Eng21, Abschn. I]**
  - Gute i.i.d.-Ergebnisse geben ein **„false sense of security“**. **[Gei20, Abschn. 6.2]**
  - Ein Modell, das auf Artefakte statt auf Angriffe achtet, versagt im Einsatz und lässt sich leicht umgehen. Schon ein zusätzliches RST-Paket nach einem Port Scan reicht (siehe Folie 8). **[Jac22, Abschn. 7.4]**
- **Leitfrage auf der Folie:** *Was hat das Modell im Labor eigentlich gelernt?*

> ⚠️ **Bei Rückfragen:** Die > 99 % und die 0,28 stammen von *unterschiedlichen* Modellen. Die 99 % sind Literaturwerte (u. a. Random Forest auf den CSV-Features), die 0,28 gelten für nPrintML. Beide wurden auf CIC-IDS-2017 trainiert. **[Jac22, Abschn. 7.3 und 7.4]**

---

# Teil 2 – Grundlagen: Shortcuts, Clever Hans und Netzwerkverkehr

## Folie 3 – Was ist ein Shortcut?

**Kernaussage:** Richtige Antwort, falscher Grund.

**Inhalte:**

- **Der kluge Hans:** Ein Pferd, das Anfang des 20. Jahrhunderts in Deutschland scheinbar rechnen konnte. In Wirklichkeit reagierte es auf unbewusste Körpersignale seines Trainers. **[Ye25, Abschn. 1 und Abstract; Lap19, Einleitung]** In der Psychologie heißt das Verlassen auf solche Scheinkorrelationen deshalb *Clever-Hans-Phänomen*. **[Lap19]**
- **Definition Shortcut:** *„Shortcuts are decision rules that perform well on standard benchmarks but fail to transfer to more challenging testing conditions, such as real-world scenarios.“* **[Gei20, Abstract]**
- **Definition Clever-Hans-Effekt:** Ein Modell stützt sich auf Merkmale, die nur wegen einer Scheinkorrelation mit dem echten Signal vorhersagekräftig sind. Auf neuen Daten fällt die Leistung deutlich ab. **[Kau25, Results]** Die Abgrenzung zu „Shortcut Learning“ steht in [Kau25, Suppl. Note D]. Für die Präsi werden beide Begriffe gleichbedeutend verwendet.
- **Beispiele aus der KI** (auf der Folie: kluger Hans und Röntgenbilder, die anderen nur für Rückfragen):
  - **Pferdebilder:** Ein Bildklassifikator erkennt „Pferd“ am **Copyright-Tag** unten links, das auf etwa einem Fünftel der Pferdebilder steht. Mit Tag wird ein Ferrari zum „Pferd“. **[Lap19, Fig. 2a]**
  - **Röntgenbilder (COVID-19):** Ein medizinisches Modell beurteilt Ähnlichkeit anhand von **Textmarkierungen im Bild**. Auf der heterogeneren Teilmenge steigt die Falsch-Positiv-Rate auf **51 %**. **[Kau25, Tab. 1, Fig. 3]**
  - **Pneumonie:** Ein Modell erkennt das **Krankenhaus am Metall-Token** auf dem Scan statt der Lunge und versagt in neuen Kliniken. **[Gei20, Abschn. 1, Fig. 1]**
  - **Kühe:** Das Modell erkennt Kühe am Gras. Eine Kuh am Strand wird nicht erkannt. **[Gei20, Abschn. 4.1]**
- **Warum Modelle das tun:** Sie nehmen die einfachste Lösung, die auf den Daten funktioniert („Principle of Least Effort“). Shortcut-Gelegenheiten verschwinden auch in großen Datensätzen nicht. **[Gei20, Abschn. 4.1, 6.3]**

## Folie 4 – Generalisierung

**Kernaussage:** Der Test zeigt nur, *ob* das Modell richtig liegt, nicht *warum*.

**Inhalte:**

- **Ablauf überwachtes Lernen:** gelabelte Beispieldaten → Training → Test auf zurückgehaltenen Daten *aus derselben Quelle* → Kennzahl (z. B. „99 % richtig“).
- Diesen Test nennt man **i.i.d.-Test**: Trainings- und Testdaten stammen aus derselben Verteilung. **[Gei20, Abschn. 3]**
- **Taxonomie der Entscheidungsregeln** (gut als Grafik geeignet): alle Regeln ⊃ Regeln, die die Trainingsdaten lösen ⊃ Regeln, die den i.i.d.-Test bestehen (**hier liegen die Shortcuts**) ⊃ intendierte Lösung, die auch auf veränderten Daten (**o.o.d.**, out of distribution) funktioniert. **[Gei20, Abschn. 3, Fig. 3]**
- **Beispiel auf der Folie: Lernen für die Klausur.** Bob lernt das Kapitel auswendig, Alice will es verstehen. In der Multiple-Choice-Klausur bekommt Bob die bessere Note, bei offenen Fragen scheitert das Auswendiglernen (*surface learning*). Die Multiple-Choice-Klausur entspricht dem i.i.d.-Test, offene Fragen dem o.o.d.-Test. **[Gei20, Abschn. 2.2 und 6.2]**
- *Nur für Rückfragen:* Spielzeugbeispiel Sterne/Monde, bei dem das Netz die Position statt der Form lernt. **[Gei20, Fig. 2]**
- **Folgerung:** Solange nur i.i.d. getestet wird, lassen sich Shortcut und intendierte Lösung nicht unterscheiden. o.o.d.-Tests sollten die Regel werden. **[Gei20, Abschn. 3, 8]** Auch Standardmetriken können valides und Clever-Hans-Verhalten nicht auseinanderhalten. **[Lap19, Abstract]**
- **Übertragung auf IDS:** Die echte Campus-Messung aus Folie 2 ist genau so ein o.o.d.-Test. **[Jac22, Abschn. 7.4]**

## Folie 5 – Netzwerkgrundlagen

**Kernaussage:** Vier Begriffe aus Rechnernetze (Port, TTL, FIN, RST) und der Begriff Flow reichen, um die Shortcuts auf Folie 7 und 8 zu verstehen.

**Inhalte:**

- **Paket:** Daten werden in Paketen verschickt. Jedes Paket hat einen **Kopf** (Verwaltungsinformationen) und einen **Inhalt** (die eigentlichen Daten).
- **Im Kopf:**
  - Absender und Empfänger (IP-Adressen)
  - **Port:** welcher Dienst angesprochen wird, z. B. 80 für Web, 22 für SSH **[Sha18, Abschn. 5; Jac22, Abschn. 7.3]**
  - **TTL:** begrenzt die Lebensdauer eines Pakets. Der Startwert hängt vom Betriebssystem ab (Kali Linux 64, Windows 8.1 128). **[Jac22, Abschn. 7.4]**
  - **Flags** zur Steuerung einer TCP-Verbindung
- **Flags einer TCP-Verbindung** (auf der Folie als Tabelle):
  - **SYN:** Verbindung anfragen. Ein Port Scan besteht im Datensatz oft nur aus einem SYN. **[Jac22, Abschn. 7.4]**
  - **ACK:** Empfang bestätigen
  - **FIN:** fertig mit Senden. Laut TCP-Spezifikation ist die Verbindung erst zu Ende, wenn **beide** Seiten FIN geschickt haben. **[Eng21, Abschn. III-A1]**
  - **RST:** Verbindung sofort abbrechen, z. B. bei Ablehnung **[Eng21, Abschn. III-A3]**
- **Flow:** alle Pakete einer Verbindung mit gleichen Adressen, Ports und Protokoll (5-Tupel), zusammengefasst zu einer Tabellenzeile mit Messwerten **[Eng21, Abschn. III-A; Sha18, Abschn. 5]**
- *Hinweis:* Die TCP-Spezifikation selbst ist nicht in Zotero. Sie wird hier über Engelen et al. zitiert, die sich auf sie beziehen.

---

# Teil 3 – Kern: Wie ist der Datensatz aufgebaut?

## Folie 6 – Der Datensatz CIC-IDS-2017

**Kernaussage:** Der meistgenutzte Benchmark entsteht in einem künstlichen Testnetz. Jeder Schritt der Erzeugung kann Spuren hinterlassen.

**Inhalte:**

- **Herkunft:** Canadian Institute for Cybersecurity, Ziel: ein Datensatz, der alle 11 Kriterien des Bewertungsrahmens von Gharib et al. erfüllt. **[Sha18, Abschn. 1]** Er wird in der IDS-Forschung stark genutzt, meist ungeprüft. **[Eng21, Abschn. I]**
- **Testbed:** getrenntes Opfer-Netz (Windows, Ubuntu, macOS, Webserver) und Angreifer-Netz, verbunden über das Internet. **[Sha18, Abschn. 3, Fig. 1]**
- **Normaler Verkehr:** kein echter Nutzerverkehr. *B-Profile*-Agenten wurden auf menschliches Verhalten trainiert und simulieren Nutzer (HTTP(S), FTP, SSH, E-Mail). **[Sha18, Abschn. 3.2]**
- **Angriffe:** fünf Tage Aufnahme (3.–7. Juli 2017). Montag nur normaler Verkehr, danach nach festem Tagesplan Angriffe mit Standard-Tools: Patator (Brute Force), Slowloris/Hulk/GoldenEye (DoS), Heartleech, DVWA-Web-Angriffe, Metasploit, Ares-Botnet, LOIC (DDoS), Nmap (Port Scan). Angreifer ist meist ein Kali-Linux-Rechner. **[Sha18, Abschn. 4, Tab. 2]**
- **Vom Mitschnitt zur Tabelle:** Das Tool *CICFlowMeter* fasst Pakete zu **Flows** zusammen (eine Verbindung, definiert durch das 5-Tupel aus IPs, Ports und Protokoll). Pro Flow berechnet es **über 80 Merkmale** (Dauer, Paketanzahl, Längen, Abstände, Flags) und hängt ein **Label** an. **[Sha18, Abschn. 5; Eng21, Abschn. III-A]**
- **Größe:** über 2,8 Mio. Flows in 15 Klassen. **[Eng21, Abschn. II]**
- **Grafikidee:** Testnetz → Verkehr erzeugen → Flow-Tabelle (Beispielzeile mit erfundenen Werten, so gekennzeichnet).

## Folie 7 – Was begünstigt Shortcuts?

**Kernaussage:** Shortcuts entstehen bei der Datenerzeugung, nicht erst im Modell.

**Inhalte, gegliedert nach den Schritten der Pipeline:**

1. **Grundproblem Datenlage:** Echte Netzdaten sind privat oder proprietär. Öffentliche Datensätze sind daher synthetisch, stammen aus kleinen Testbeds oder sind stark anonymisiert. Labeln braucht Fachwissen (Protokolle, Netze), Crowdsourcing wie bei ImageNet geht nicht. **[Jac22, Abschn. 2.1]** In der Security-Literatur heißt das *Sampling Bias* (P1) bzw. *Lab-Only Evaluation* (P9). **[Arp22, Abschn. 2]**
2. **Testbed-Aufbau → verräterische Header:** Alle Angriffe kamen von außen, der normale Verkehr von innen. Kali Linux setzt die Start-TTL auf 64, die Windows-8.1-Rechner für DDoS auf 128. Das **TTL-Feld** trennt damit Angriff und Normalverkehr fast von allein. **[Jac22, Abschn. 7.4]**
3. **Wenige, fest konfigurierte Tools:** Jede Angriffsklasse stammt aus einem Tool mit unbekannter, vermutlich fester Konfiguration. Das Modell lernt Tool-Eigenheiten statt Angriffsverhalten. **[Eng21, Abschn. III-C2]** Das DoS-Hulk-Tool war sogar falsch implementiert (`Connection: Close`) und damit wirkungslos. **[Eng21, Abschn. III-C1]**
4. **Flow-Bildung:** CICFlowMeter beendet eine TCP-Verbindung schon beim *ersten* FIN-Paket. Laut TCP-Spezifikation ist sie erst nach FIN von beiden Seiten beendet. Die Reste werden eigene Flows mit dem Label der Verbindung: **25,9 % des Datensatzes**. **[Eng21, Abschn. III-A1, IV]**
5. **Labeling nur nach IP-Adresse und Zeitfenster:** Alles zwischen Angreifer und Opfer im Angriffszeitraum gilt als Angriff, auch Verbindungen ohne Nutzdaten oder abgelehnte Verbindungen. **[Eng21, Abschn. III-B2]**
6. **Shortcut-Spalten in der CSV:** Flow-ID, IP-Adressen, Ports und Zeitstempel sind mit enthalten. Da die Angriffe nach Tagesplan liefen, verraten Zeitstempel und Adressen das Label. **[Eng21, Abschn. III-D]**
7. **Sehr viele Merkmale, wenig Vielfalt:** Bei 4.480 Bit-Merkmalen pro Flow (nPrintML) findet das Modell fast immer *irgendein* trennendes Bit („Curse of Dimensionality“). **[Jac22, Abschn. 7.4]**

**Zusammenfassend:** Artefakte, die mit dem Sicherheitsproblem nichts zu tun haben, erzeugen „shortcut patterns for separating classes“. Arp et al. nennen das *Spurious Correlations* (P4). **[Arp22, Abschn. 2]**

## Folie 8 – Vom Datenfehler zum Shortcut

**Kernaussage:** Die Ursachen aus Folie 7 führen nachweisbar zu Shortcuts in konkreten Modellen. Die Funde stammen aus Analysen mit Erklärungsmethoden, die erst in der Abschlusspräsi vorgestellt werden.

**Beispiele** (auf der Folie als drei Karten: Port Scan, Bot, Heartbleed. Port und TTL stehen in einer Zeile „Weitere Funde“, die übrigen nur für Rückfragen):

| Klasse | Shortcut, den das Modell lernt | Woher er kommt | Quelle |
|---|---|---|---|
| **Port Scan** | „Kein zweites Paket im Flow = Scan“ | In der nPrint-Fassung des Datensatzes besteht ein Scan fast nur aus einem SYN. Echte Angreifer senden ein **RST** hinterher (gegen die SYN-Cookie-Abwehr), dann greift die Regel nicht mehr. | [Jac22, Abschn. 7.4] |
| **Bot** | „RST-Pakete = Bot“, d. h. *fehlgeschlagene* Verbindung statt Botnet-Verkehr | Grobes Labeling. 2 von 3 Verbindungsversuchen zum Botnet-Server wurden abgelehnt und trotzdem als Bot gelabelt. | [Eng21, Abschn. III-B2, IV-B2] |
| **Benign vs. Angriff, DDoS** | Bits des IP-TTL-Felds | Betriebssystem und Position der Angreifer im Testbed | [Jac22, Abschn. 7.4, Fig. 6] |
| **Heartbleed** | Max. Paketlänge / Gesamt-Interarrival-Zeit rückwärts | Die Verbindungen wurden im Datensatz nie geschlossen. Bei geschlossener Verbindung liegt F1 bei 0. | [Jac22, Abschn. 7.3, Tab. 4] |
| **SSH-/FTP-Patator** | Zielport (≤ 21,5 / ≤ 22,5) | Port-Spalte im Feature-Set | [Jac22, Abschn. 7.3, Fig. 4] |
| **TCP-Reste** | 4 eigentlich irrelevante Header-Merkmale (Fwd Header Len, Total Fwd Pkt, Min Seg Size Fwd, Init Win bytes Fwd) | Fehler in der Flow-Bildung (Folie 7, Punkt 4) | [Eng21, Abschn. IV-B1] |

**Optional, Beispiel außerhalb von CIC-IDS-2017:** Ein VPN-Klassifikator (1D-CNN) entscheidet über einzelne Bytes, die je nach Paket MAC-Adresse oder IP-Header sind, weil Non-VPN-Pakete einen Ethernet-Header haben und VPN-Pakete meist nicht. **[Jac22, Abschn. 7.2, Fig. 2/3]**

## Folie 9 – Sind Metriken noch aussagekräftig?

**Kernaussage:** Eine einzelne Gesamtkennzahl versteckt Shortcuts. Sie misst die Leistung nur auf Daten, die dieselben Fehler enthalten.

**Auf der Folie:** links die F1-Werte als Prozent (alle zusammen 99 %, Bot 60 %, XSS 18 %, SQL-Injection 11 %), rechts „80 % normaler Verkehr, manche Angriffe nur 11-mal“. Der Begriff F1 steht nur in der Quellenzeile, alles Weitere in den Notizen.

**Inhalte:**

- **Extremes Ungleichgewicht:** rund **80 % normaler Verkehr** (2.271.326 von ≈ 2,83 Mio. Flows). Heartbleed hat nur **11** Flows, SQL-Injection **21**, Infiltration **36**. **[Eng21, Tab. I, Spalte „Original“]** Im 25-%-Testsplit bleiben z. B. **3 Heartbleed-** gegen **680.000 DDoS-Beispiele**. **[Jac22, Abschn. 7.3]**
- **Gesamtwert gegen Klassenwert** (Random Forest, Originaldatensatz): **[Eng21, Tab. II]**
  - Accuracy und gewichteter F1: **0,99**
  - aber **Bot F1 0,60** (Recall 0,45), **Web-XSS F1 0,18**, **SQL-Injection F1 0,11**
  - Nachdem die Fehler im Datensatz korrigiert wurden, bleibt der Gesamtwert bei **0,99**, die Werte pro Klasse ändern sich dagegen stark. → „Analyzing the imbalanced dataset at the level of aggregated ML metrics is inadequate.“ **[Eng21, Abschn. IV-B]**
- **Schon das Originalpaper** berichtet nur gewichtete Mittelwerte über alle Klassen (RF: Pr 0,98, Rc 0,97, F1 0,97), keine Werte pro Klasse. **[Sha18, Tab. 4; Kritik in Eng21, Abschn. III-E]**
- **In der Security-Literatur verbreitet:** ungeeignete Metriken (P7) und *Base Rate Fallacy* (P8, Ungleichgewicht beim Interpretieren ignoriert). Alle 30 untersuchten Top-Paper hatten mindestens drei der zehn Pitfalls. **[Arp22, Abschn. 2, 3]**
- **Dasselbe Muster außerhalb der IDS:** Beim COVID-Modell liegt die Gesamtgenauigkeit bei 87,5 %, auf der realistischeren Teilmenge beträgt die FPR 51 %. Das fällt nur auf, wenn man die Datenherkunft kennt. **[Kau25, Tab. 1]**
- **Antwort auf die Folienfrage:** Nur eingeschränkt. Werte pro Klasse zeigen *dass* etwas nicht stimmt, aber nicht *was*. Und ein i.i.d.-Test kann einen Shortcut grundsätzlich nicht aufdecken (Folie 4). **[Gei20, Abschn. 3; Eng21, Abschn. IV-B]**

---

# Teil 4 – Abschluss

## Folie 10 – Problemstellung & Ausblick

**Kernaussage:** Wir brauchen einen Weg, sichtbar zu machen, *worauf* ein Modell achtet.

**Inhalte:**

- **Was nicht reicht:**
  - **Bessere Kennzahlen:** Sie zeigen Symptome, nicht die Ursache (Folie 9). **[Eng21, Abschn. IV-B]**
  - **Verdächtige Spalten löschen:** Das Modell findet den nächsten Shortcut. Ohne TTL und weitere Felder trennt nPrintML allein mit TCP-Options-Bits noch mit F1 0,99. Beim VPN-Modell wurden die drei verdächtigen Bytes manipuliert, und es nutzte andere. **[Jac22, Abschn. 7.2, 7.4]**
  - **Fehler von Hand suchen:** Engelen et al. haben die gesamte Pipeline manuell analysiert. Das ist aufwendig und für jeden Datensatz neu nötig (auch CSE-CIC-IDS2018 hat Fehler in der Flow-Bildung). **[Eng21, Abschn. III, V]**
  - Und: Findet man *keinen* Shortcut, ist das noch kein Beweis, dass das Modell vertrauenswürdig ist. **[Jac22, Abschn. 3]**
- **Empfehlungen aus der Literatur, die zur Abschlusspräsi überleiten:**
  - Feature-Wichtigkeit als „Sanity Check“ für jedes Modell. **[Eng21, Abschn. III-D]**
  - Erklärungsmethoden, um Scheinkorrelationen aufzudecken. **[Arp22, P4]**
- **Antwort auf die Leitfrage der Zwischenpräsi:**
  - Nachgewiesen sind Shortcuts über Header-Felder (TTL, Ports), Paketanzahl, Fehler in der Flow-Bildung und Labeling-Artefakte. **[Jac22; Eng21]**
  - Sie gehen fast immer auf die **Erzeugung und Aufbereitung der Daten** zurück. **[Jac22, Abschn. 2.1, 7; Eng21, Abschn. III]**
- **Ausblick Abschlusspräsi:** *Lassen sich Clever-Hans-Effekte in (anomaliebasierten) IDS mit XAI-Methoden aufdecken?* Dafür stehen die Methoden aus dem Basispaper **[Kau25]**, eine Einordnung mit Trustee **[Jac22]** und die Frage, ob man den Erklärungen selbst trauen kann **[Mas26]**. *(Auf der Folie nur als Frage, Methoden nicht erklären.)*

---

## Quellen (Backup-Folie)

1. Arp, D., Quiring, E., Pendlebury, F., Warnecke, A., Pierazzi, F., Wressnegger, C., Cavallaro, L., Rieck, K. (2022). Dos and Don’ts of Machine Learning in Computer Security. *31st USENIX Security Symposium*, 3971–3988.
2. Engelen, G., Rimmer, V., Joosen, W. (2021). Troubleshooting an Intrusion Detection Dataset: the CICIDS2017 Case Study. *IEEE Security and Privacy Workshops (SPW)*, 7–12.
3. Geirhos, R., Jacobsen, J.-H., Michaelis, C., Zemel, R., Brendel, W., Bethge, M., Wichmann, F. A. (2020). Shortcut learning in deep neural networks. *Nature Machine Intelligence*, 2, 665–673.
4. Jacobs, A. S., Beltiukov, R., Willinger, W., Ferreira, R. A., Gupta, A., Granville, L. Z. (2022). AI/ML for Network Security: The Emperor has no Clothes. *ACM CCS ’22*, 1537–1551.
5. Kauffmann, J., Dippel, J., Ruff, L., Samek, W., Müller, K.-R., Montavon, G. (2025). Explainable AI reveals Clever Hans effects in unsupervised learning models. *Nature Machine Intelligence*, 7, 412–422.
6. Lapuschkin, S., Wäldchen, S., Binder, A., Montavon, G., Samek, W., Müller, K.-R. (2019). Unmasking Clever Hans predictors and assessing what machines really learn. *Nature Communications*, 10, 1096.
7. Maseno, E. M., Sun, Y., Wang, Z. (2026). Reliability auditing of explanations for machine-learning-based intrusion detection systems. *Journal of Computer Virology and Hacking Techniques*, 22, 80.
8. Sharafaldin, I., Habibi Lashkari, A., Ghorbani, A. A. (2018). Toward Generating a New Intrusion Detection Dataset and Intrusion Traffic Characterization. *ICISSP 2018*, 108–116.
9. Ye, W. et al. (2025). The Clever Hans Mirage: A Comprehensive Survey on Spurious Correlations in Machine Learning. Preprint (arXiv).

---

## Abgleich mit dem bisherigen Entwurf (`forme/zwischenpraesi.forme`)

| Punkt | Bisher | Jetzt | Grund |
|---|---|---|---|
| Struktur | Motivation → Grundlagen → Datensatz → Problem | Motivation → Grundlagen → **Kern (Datensatz: Ursachen + Metriken)** → Problem | Besprechungsnotizen |
| Metriken | nur als Nebensatz auf Folie 8 | **eigene Folie 9** | „Sind Metriken noch aussagekräftig?“ als Kernfrage |
| i.i.d./o.o.d. | implizit („Test zeigt nur ob, nicht warum“) | Folie 4 mit Geirhos-Taxonomie | erklärt, *warum* Shortcuts unbemerkt bleiben |
| Ursachen | Folie 7 nur Datensatzfehler | Folie 7 entlang der ganzen Pipeline (Datenlage, Testbed, Tools, Flow, Label, Spalten) | „Was begünstigt Shortcuts?“ |
| Kluger Hans | „Berlin, um 1904“, Psychologe Oskar Pfungst | „Anfang des 20. Jh. in Deutschland“, Signale des Trainers | Ort, Jahr und Pfungst stehen in **keiner Zotero-Quelle**. Nur Ye25/Lap19 belegen die Geschichte. Entweder so formulieren oder Pfungst (1907/1911) in Zotero aufnehmen. |
| Klassenverteilung | öffentliche CSV-Version (BENIGN 2.273.097) | **Engelen Tab. I „Original“** (2.271.326, 80,3 %) | Die CSV-Zahlen stammen aus keiner Zotero-Quelle. Die Größenordnung ist identisch. |
| Kitsune „≈ 6× mehr Pakete“ | in der Übergabe erwähnt | **weggelassen** | In den Zotero-PDFs nicht belegt. Arp22 (Abschn. 4.4) zeigt nur, dass der Angriff anhand der Paketrate auffällt. |
| XAI | – | weiterhin nur als Frage im Ausblick | Absprache mit dem Betreuer |
| IDS-Folie | eigene Folie 2 | eine Zeile oben auf der Motivationsfolie, Rest in den Notizen | Platz für die Netzwerkfolie, Limit 10 Folien |
| Netzwerk-Grundlagen | – | **neue Folie 5** (Paket, Port, TTL, Flags, Flow) | Folie 7 und 8 setzen TTL, FIN und RST voraus. Das kann man von Info-Bachelorn nicht erwarten. |
| Zahlen auf Folien | viele Detailwerte | Alltagssprache, Details in den Notizen | Lesbarkeit für das Publikum |

## Offene Punkte

- [x] IDS-Folie in die Motivation integriert, Netzwerkfolie ergänzt (10 Folien + Quellen)
- [x] Beispiele gewählt: Folie 3 kluger Hans und Röntgenbilder, Folie 8 Port Scan, Bot, Heartbleed
- [x] Umsetzung in Forme (`forme/zwischenpraesi.forme`)
- [ ] `forme check` laufen lassen und gerendertes PDF gegenlesen (Textlängen, Folie 4 mit frei positionierter Grafik, Tabellen in Spalten auf Folie 5 und 9)
- [ ] Zotero: Engelen-Eintrag ergänzen (Autoren, Jahr, IEEE SPW, S. 7–12), bei Geirhos die Nature-MI-Fassung hinterlegen, ggf. Pfungst und die TCP-Spezifikation (RFC 793) aufnehmen
- [ ] Probedurchlauf auf Zeit (Ziel 10 min)
