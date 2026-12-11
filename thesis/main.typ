#import "template/lncs.typ": *
#import "@preview/glossarium:0.5.10": *
#import "chapters/00_02_glossary.typ": entry-list
#import "chapters/00_01_abstract.typ": abstract

#show: make-glossary
#register-glossary(entry-list)

#show: lncs.with(
  title: [Shortcut Detection with XAI Approaches],
  title-running: [Shortcut Detection with XAI Approaches],
  authors: (
    (name: "Florian Kaiser", inst: (1,), orcid: none),
  ),
  author-running: [],
  institutes: (
    [Hochschule Karlsruhe -- University of Applied Sciences, Karlsruhe, Germany \
     #email("kafl1018@h-ka.de")],
  ),
  abstract: abstract,
  keywords: ("Explainable AI", "Clever Hans Effect", "Shortcut Learning",
             "Intrusion Detection"),
  lang: "de",
)


= Einleitung

Modelle des maschinellen Lernens erreichen auf Testdaten oft eine hohe
Genauigkeit. Das heißt aber nicht, dass sie die eigentliche Aufgabe gelernt
haben. Enthalten die Trainingsdaten Scheinkorrelationen zwischen den Labels und Merkmalen, die mit der Aufgabe nichts zu tun haben, kann sich ein Modell auf genau diese Merkmale stützen. Solange Trainings- und Testdaten aus derselben Quelle stammen, fällt das nicht auf. Im Realbetrieb gilt die Korrelation jedoch nicht mehr, und die Leistung bricht ein @kauffmannExplainableAIReveals2025.

Ein solches Verhalten wird als Clever-Hans-Effekt oder auch Shortcut bezeichnet @lapuschkinUnmaskingCleverHans2019. Der Begriff Clever Hans geht auf ein Pferd zurück, das Anfang des 20. Jahrhunderts in Deutschland scheinbar rechnen konnte. Tatsächlich reagierte es auf unbewusste Körpersignale seines Trainers @lapuschkinUnmaskingCleverHans2019. Wie der kluge Hans liefert ein solches Modell die richtige Antwort aus dem falschen Grund.

== Motivation

Ein Modell, das Shortcuts gelernt hat, ist vor allem in sicherheitskritischen Anwendungen ein Problem, denn dort zählt nicht die Genauigkeit im Test, sondern die Fehlerrate im Einsatz. DeGrave et al. @degraveAIRadiographicCOVID192021 zeigen das an Modellen, die COVID-19 auf Röntgenaufnahmen des Brustkorbs erkennen sollen. Auf Testdaten aus derselben Quelle erreichten sie eine AUC von 0,99, auf Aufnahmen anderer Kliniken nur noch 0,76. Statt auf Veränderungen der Lunge stützten sie sich unter anderem auf Seitenmarkierungen im Bild.

Auch für @ids:pl sind solche Shortcuts belegt. Auf dem verbreiteten Benchmark-Datensatz CIC-IDS-2017 @sharafaldinGeneratingNewIntrusion2018 berichten mehrere Arbeiten Precision und Recall von über 99 % @jacobsAIMLNetwork2022. Jacobs et al. zeigen jedoch, dass ein darauf trainierter Random Forest Heartbleed-Angriffe nur daran erkennt, dass die Verbindungen im Datensatz nie geschlossen wurden. Von 1.000 neu erzeugten Angriffen mit ordnungsgemäß geschlossener Verbindung erkannte er keinen. Ein anderes auf CIC-IDS-2017 trainiertes Modell erkannte im realen Netzwerk einer Universität nur etwa jeden dritten Angriff @jacobsAIMLNetwork2022.

Bei der üblichen Evaluation fallen solche Shortcuts nicht auf. Sie prüft ein Modell auf Testdaten aus derselben Quelle wie die Trainingsdaten, und dort ist der Shortcut ebenso vorhanden @geirhosShortcutLearningDeep2020. Auch gängige Kennzahlen können eine valide Strategie nicht von einer Clever-Hans-Strategie unterscheiden @lapuschkinUnmaskingCleverHans2019.

Welche Merkmale ein trainiertes Modell tatsächlich nutzt, lässt sich auch an seinem Aufbau nicht ablesen. Diese Lücke adressiert die @xai. Ihre Methoden zeigen, welche Teile der Eingabe eine Entscheidung beeinflusst haben. Erst so wurden die genannten Shortcuts sichtbar, etwa die Seitenmarkierungen auf den Röntgenbildern @degraveAIRadiographicCOVID192021 oder der Heartbleed-Shortcut @jacobsAIMLNetwork2022. Eine Erklärung ist allerdings selbst kein Beweis. Maseno et al. zeigen für @ids:pl, dass Erklärungen meist nur beschreibend eingesetzt werden und eine hohe Erkennungsleistung keine verlässlichen Erklärungen garantiert @masenoReliabilityAuditingExplanations2026.

Diese Arbeiten untersuchen überwachte Modelle, die aus gelabelten Beispielen lernen. Ein wichtiger Teil der @ids:pl arbeitet jedoch anomaliebasiert. Solche Systeme lernen ohne Angriffslabels, wie normaler Verkehr aussieht, und melden Abweichungen davon, etwa Kitsune @mirskyKitsuneEnsembleAutoencoders2018. Damit fehlt die Klassengrenze, an der bisherige Erklärungen ansetzen. Kauffmann et al. zeigen, dass Clever-Hans-Effekte auch in unüberwachten Modellen wie Anomaliedetektoren verbreitet sind und sich mit angepassten Erklärungsverfahren aufdecken lassen @kauffmannExplainableAIReveals2025. Untersucht haben sie das allerdings nur an Bilddaten. Ob und unter welchen Bedingungen sich ihr Vorgehen auf anomaliebasierte @ids:pl übertragen lässt, ist offen. An dieser Stelle setzt die vorliegende Arbeit an.

== Fragestellung

Ausgehend von dieser Lücke untersucht diese Arbeit folgende Leitfrage:

#emph[Inwieweit eignen sich Methoden der @xai, um Clever-Hans-Effekte in anomaliebasierten @ids:long aufzudecken?]

Die Eingrenzung auf anomaliebasierte @ids:pl ergibt sich aus dem Forschungsstand. Für überwachte @ids:pl haben Erklärungsverfahren Shortcuts bereits nachweislich aufgedeckt @jacobsAIMLNetwork2022 @engelenTroubleshootingIntrusionDetection2021. Offen ist dagegen der Fall ohne Labels, den Kauffmann et al. bisher nur an Bilddaten untersucht haben @kauffmannExplainableAIReveals2025. Da die Arbeit ausschließlich auf Literatur aufbaut, kann sie die Eignung nicht experimentell nachweisen. Sie bewertet stattdessen anhand der vorliegenden Arbeiten, unter welchen Voraussetzungen ein solcher Ansatz tragfähig ist und wo seine Grenzen liegen.

Zur Beantwortung der Leitfragen dienen drei aufeinander aufbauende Forschungsfragen (FF):

/ FF1: Welche Shortcuts wurden in ML-basierten IDS nachgewiesen und worauf gehen sie zurück?
/ FF2: Wie decken Kauffmann et al. Clever-Hans-Effekte in unüberwachten Modellen mit Methoden der @xai auf?
/ FF3: Welche Kriterien muss eine Erklärung erfüllen, um in @ids als verlässlicher Hinweis auf einen Clever-Hans-Effekt zu gelten?

FF1 beschreibt das Problem. Sie zeigt, dass die bekannten Shortcuts auf die Erzeugung der Daten zurückgehen und deshalb auch Modelle des unsupervised learnings betrifft, die ohne eine Feature-Label beziehung auf Datenpunkten trainieren. FF2 beschreibt das Werkzeug, mit dem sich Clever-Hans-Effekte ohne Labels aufdecken lassen. FF3 klärt, wann einer solchen Erklärung überhaupt zu trauen ist. Kapitel 6 führt die Antwort auf die drei Fragen zusammen und beantwortet damit die Leitfrage.

== Vorgehen und Aufbau der Arbeit


= Grundlagen

== Netzwerkbasierte Intrusion Detection

@nids:pl überwachen den Verkehr an einer strategischen Stelle des Netzes auf bösartige Aktivitäten. Erkennen sie eine solche Aktivität, lösen sie einen Alarm aus, auf den Administratoren reagieren können @mirskyKitsuneEnsembleAutoencoders2018. Nach ihrer Platzierung lassen sich zwei Strategien unterscheiden @mirskyKitsuneEnsembleAutoencoders2018:

- *Punktuell:* Ein einzelnes @nids überwacht meist das Internet-Gateway. Es sieht damit nur Verkehr, der in das Netz hinein- oder aus ihm herausgeht, nicht aber Angriffe, die sich innerhalb des Netzes bewegen.
- *Verteilt:* Mehrere @nids:pl werden an Routern und Gateways im Netz platziert. Das ist allerdings nur praktikabel, wenn die einzelnen Systeme günstig und ressourcenschonend genug sind, um auf einfacher Netzwerkhardware zu laufen.

Ursprünglich arbeiteten @nids:pl mit festen, von Hand geschriebenen Regeln. Durch maschinelles Lernen haben sie sich zu automatisierten Entscheidungssystemen weiterentwickelt @engelenTroubleshootingIntrusionDetection2021. Da @ids:pl als unverzichtbare Verteidigungslinie kritischer Netze gelten @sharafaldinGeneratingNewIntrusion2018, ist diese Entwicklung von großer Bedeutung. Lernende Verfahren können Muster erfassen, die sich nur schwer als Regel formulieren lassen, und im Fall der Anomalieerkennung auch bislang unbekannte Angriffe erkennen @hanDeepAIDInterpretingImproving2021.

Eine Herausforderung ist dabei der Netzverkehr selbst. Er ist stark heterogen und verändert sich ständig, weshalb gerade in der @nids\-Forschung viel von repräsentativen Datensätzen abhängt @engelenTroubleshootingIntrusionDetection2021. Im Folgenden werden die beiden grundlegenden Erkennungsansätze unterschieden, die Darstellung von Netzverkehr für maschinelles Lernen beschrieben und die Funktionsweise anomaliebasierter Detektoren erläutert.




= Shortcuts in ML-basierten Intrusion-Detection-Systemen




= Clever-Hans-Effekte in unüberwachten Modellen



= Übertragung auf anomaliebasierte Intrusion-Detection-Systeme



= Diskusion



= Fazit und Ausblick

/**
#figure(
  // image("figures/fig1.svg", width: 100%),
  rect(width: 100%, height: 3cm, stroke: 0.5pt)[#align(center + horizon)[Platzhalter]],
  caption: [A figure caption is always placed below the illustration.
    Please note that short captions are centered, while long ones are
    justified by the macro package automatically.],
) <fig1>

#theorem[
  This is a sample theorem. The run-in heading is set in bold, while the
  following text appears in italics.
] <thm1>

#proof[
  Proofs, examples, and remarks have the initial word in italics, while
  the following text appears in normal font.
]

#definition(name: "Shortcut")[
  A shortcut is a decision rule that performs well on the training
  distribution but fails to transfer to the intended deployment setting.
]

#remark[Remarks are set with a bold heading and upright text.]
**/

#print-glossary(entry-list, disable-back-references: true, invisible: true)
#bibliography("biblio.bib")