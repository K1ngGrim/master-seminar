// =============================================================================
//  lncs.typ – Typst-Nachbau der Springer-LNCS-Klasse (llncs.cls v2.22)
//
//  Satzspiegel 122 mm × 193 mm, 10 pt Computer Modern, Überschriften,
//  Captions, Abstract/Keywords, Running Heads und Theorem-Umgebungen wie
//  in samplepaper.tex. Literatur im Stil "springer-lecture-notes-in-
//  computer-science" (entspricht splncs04.bst).
// =============================================================================

// ---------------------------------------------------------------- Sprachtexte
#let _strings = (
  en: (
    abstract: "Abstract.", keywords: "Keywords:", references: "References",
    figure: "Fig.", table: "Table", proof: "Proof.",
    theorem: "Theorem", lemma: "Lemma", definition: "Definition",
    proposition: "Proposition", corollary: "Corollary",
    remark: "Remark", example: "Example", note: "Note",
    problem: "Problem", property: "Property", question: "Question",
    case: "Case", conjecture: "Conjecture", exercise: "Exercise",
    solution: "Solution", claim: "Claim", "and": "and",
  ),
  de: (
    abstract: "Zusammenfassung.", keywords: "Schlüsselwörter:",
    references: "Literatur",
    figure: "Abb.", table: "Tabelle", proof: "Beweis.",
    theorem: "Theorem", lemma: "Lemma", definition: "Definition",
    proposition: "Proposition", corollary: "Korollar",
    remark: "Bemerkung", example: "Beispiel", note: "Notiz",
    problem: "Problem", property: "Eigenschaft", question: "Frage",
    case: "Fall", conjecture: "Vermutung", exercise: "Aufgabe",
    solution: "Lösung", claim: "Behauptung", "and": "und",
  ),
)
#let _lang = state("lncs-lang", "en")
#let _str(key) = context _strings.at(_lang.get()).at(key)

// -------------------------------------------------- Theorem-artige Umgebungen
// Fett/kursiv:   theorem, lemma, definition, proposition, corollary
// Fett/aufrecht: remark, example, note, problem, property, question,
//                case, conjecture, exercise, solution
// Jede Umgebung hat (wie in llncs) einen eigenen Zähler und ist mit
// <label> versehen per @label referenzierbar.
#let _italic-envs = ("theorem", "lemma", "definition", "proposition", "corollary")
#let _roman-envs = ("remark", "example", "note", "problem", "property",
  "question", "case", "conjecture", "exercise", "solution")

#let _env(key) = (body, name: none) => figure(
  kind: "lncs-" + key,
  supplement: _str(key),
  numbering: "1",
  outlined: false,
  // name/body werden über metadata an die show-Regel durchgereicht
  [#metadata((name: name, italic: key in _italic-envs))#body],
)

#let theorem = _env("theorem")
#let lemma = _env("lemma")
#let definition = _env("definition")
#let proposition = _env("proposition")
#let corollary = _env("corollary")
#let remark = _env("remark")
#let example = _env("example")
#let note = _env("note")
#let problem = _env("problem")
#let property = _env("property")
#let question = _env("question")
#let case = _env("case")
#let conjecture = _env("conjecture")
#let exercise = _env("exercise")
#let solution = _env("solution")

// Unnummerierte Umgebungen: Kopf kursiv, Text aufrecht
#let qed = box(width: 0.6em, height: 0.6em, stroke: 0.5pt)
#let proof(body, qed-symbol: true) = block(width: 100%, above: 1.2em, below: 1.2em)[
  #emph(_str("proof")) #body
  #if qed-symbol { h(1fr); qed }
]
#let claim(body) = block(width: 100%, above: 1.2em, below: 1.2em)[
  #emph(_str("claim")) #body
]

// ---------------------------------------------------------- Hilfsfunktionen
#let email(addr) = text(font: "DejaVu Sans Mono", size: 0.85em, addr)
#let url(addr) = link(addr, text(font: "DejaVu Sans Mono", size: 0.85em, addr))

// Fortlaufende Seitenzahl/Kopfzeile
#let _header(title-running, author-running) = context {
  let p = here().page()
  if p == 1 { return }
  set text(size: 9pt)
  let num = counter(page).display()
  if calc.even(p) {
    num + h(1.5em) + author-running + h(1fr)
  } else {
    h(1fr) + title-running + h(1.5em) + num
  }
}

// ------------------------------------------------------------- Hauptfunktion
#let lncs(
  title: [Contribution Title],
  subtitle: none,
  title-running: none,      // Kurztitel für die Kopfzeile
  thanks: none,             // Fußnote am Titel (\thanks)
  authors: (),              // ((name: "...", inst: (1,), orcid: "..."), ...)
  author-running: none,     // z. B. [F. Author et al.]
  institutes: (),           // Liste von content, nummeriert ab 1
  abstract: none,
  keywords: (),
  lang: "en",               // "en" oder "de"
  running-heads: true,
  body,
) = {
  // ---------- Metadaten
  let plain-title = if type(title) == str { title } else { "" }
  set document(
    title: title,
    author: authors.map(a => if type(a.name) == str { a.name } else { "" }),
    keywords: keywords.filter(k => type(k) == str),
  )
  _lang.update(lang)

  // ---------- Seite und Satzspiegel (122 mm × 193 mm auf A4)
  set page(
    paper: "a4",
    margin: (x: (210mm - 122mm) / 2, y: (297mm - 193mm) / 2),
    header-ascent: 9mm,
    header: if running-heads {
      _header(
        if title-running != none { title-running } else { title },
        if author-running != none { author-running } else {
          authors.map(a => a.name).join(", ")
        },
      )
    },
    footer: none,
  )

  // ---------- Grundschrift
  set text(
    font: "New Computer Modern",
    size: 10pt,
    lang: lang,
    hyphenate: true,
  )
  show math.equation: set text(font: "New Computer Modern Math")
  show raw: set text(font: "DejaVu Sans Mono", size: 0.85em)
  set par(
    justify: true,
    leading: 0.5em,          // ≈ 12 pt Zeilenabstand
    spacing: 0.5em,          // kein Zusatzabstand zwischen Absätzen
    first-line-indent: 15pt, // erster Absatz nach Überschrift bleibt bündig
  )
  set footnote.entry(separator: line(length: 4.5em, stroke: 0.4pt), indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  set list(indent: 1em)
  set enum(indent: 1em)

  // ---------- Überschriften (vgl. Tabelle 1 der samplepaper)
  set heading(numbering: (..n) => {
    let n = n.pos()
    if n.len() <= 2 { numbering("1.1", ..n) }
  })
  // 1. Ebene: 12 pt fett, nummeriert
  show heading.where(level: 1): it => {
    set text(size: 12pt, weight: "bold")
    set par(first-line-indent: 0pt, justify: false)
    block(above: 18pt, below: 9pt, sticky: true, {
      if it.numbering != none { counter(heading).display(it.numbering); h(1em) }
      it.body
    })
  }
  // 2. Ebene: 10 pt fett, nummeriert
  show heading.where(level: 2): it => {
    set text(size: 10pt, weight: "bold")
    set par(first-line-indent: 0pt, justify: false)
    block(above: 14pt, below: 8pt, sticky: true, {
      if it.numbering != none { counter(heading).display(it.numbering); h(1em) }
      it.body
    })
  }
  // 3. Ebene: Run-in, fett, unnummeriert
  show heading.where(level: 3): it => {
    // leerer Block -> folgender Absatz wird nicht eingerückt (wie llncs)
    block(above: 12pt, below: 0pt, height: 0pt)
    strong(it.body)
    h(0.6em)
  }
  // 4. Ebene: Run-in, kursiv, unnummeriert (\paragraph)
  show heading.where(level: 4): it => {
    block(above: 12pt, below: 0pt, height: 0pt)
    emph(it.body)
    h(0.6em)
  }

  // ---------- Gleichungen
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)

  // ---------- Abbildungen und Tabellen
  show figure.where(kind: image): set figure(supplement: _str("figure"))
  show figure.where(kind: table): set figure(supplement: _str("table"))
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(gap: 8pt)
  show figure: set block(above: 14pt, below: 14pt)
  show figure: set text(size: 9pt)
  set table(stroke: none, inset: (x: 4pt, y: 2.5pt))

  // Caption: "Fig. 1." fett; kurze Captions zentriert, lange im Blocksatz
  show figure.caption: it => layout(size => {
    let content = [#strong[#it.supplement~#context it.counter.display(it.numbering).] #it.body]
    set text(size: 9pt)
    set par(first-line-indent: 0pt)
    if measure(content).width < size.width {
      align(center, content)
    } else {
      set par(justify: true)
      align(left, content)
    }
  })

  // Theorem-Umgebungen rendern
  show figure: it => {
    if type(it.kind) == str and it.kind.starts-with("lncs-") {
      let meta = it.body.children.first().value
      let rest = it.body.children.slice(1).join()
      set text(size: 10pt)
      set par(first-line-indent: 0pt)
      block(width: 100%, above: 1.2em, below: 1.2em, breakable: true, align(left, {
        strong[#it.supplement~#context it.counter.display(it.numbering)]
        if meta.name != none { [ (#meta.name)] }
        strong[.]
        h(0.5em)
        if meta.italic { emph(rest) } else { rest }
      }))
    } else { it }
  }

  // ---------- Querverweise: "Fig. 1", "Table 1", "Sect. 2"
  set ref(supplement: it => {
    if it.func() == heading { if lang == "de" { "Abschn." } else { "Sect." } }
    else if it.func() == math.equation { if lang == "de" { "Gl." } else { "Eq." } }
    else { it.supplement }
  })

  // ---------- Literaturverzeichnis (splncs04-Stil)
  set bibliography(
    style: "springer-lecture-notes-in-computer-science",
    title: _strings.at(lang).references,
  )
  show bibliography: set text(size: 9pt)
  show bibliography: set par(justify: true, first-line-indent: 0pt, spacing: 0.4em)
  show bibliography: it => {
    show heading: set heading(numbering: none)
    it
  }

  // ===================================================== Titelei (\maketitle)
  {
    set align(center)
    set par(first-line-indent: 0pt, justify: false)
    v(-1.5em)
    // Titel 14 pt fett
    block(below: 0pt, text(size: 14pt, weight: "bold", {
      title
      if thanks != none { footnote(numbering: "*", thanks) }
    }))
    if subtitle != none {
      block(above: 8pt, text(size: 12pt, weight: "bold", subtitle))
    }
    v(18pt)

    // Autoren mit Institutsnummern und ORCID
    let fmt-author(a) = box({
      a.name
      let sup = ()
      if "inst" in a and a.inst != none and a.inst.len() > 0 {
        sup.push(a.inst.map(str).join(","))
      }
      if "orcid" in a and a.orcid != none {
        sup.push("[" + a.orcid + "]")
      }
      if sup.len() > 0 { super(sup.join(" ")) }
    })
    let names = authors.map(fmt-author)
    let author-line = if names.len() <= 1 { names.join() }
      else if names.len() == 2 { names.join[ #_str("and") ] }
      else { names.slice(0, -1).join[, ] + [, #_str("and") ] + names.last() }
    block(below: 12pt, author-line)

    // Institute 9 pt
    set text(size: 9pt)
    for (i, inst) in institutes.enumerate() {
      block(above: 0pt, below: 6pt, {
        if institutes.len() > 1 { super[#(i + 1)] + h(1pt) }
        inst
      })
    }
    v(18pt)
  }

  // ======================================================= Abstract/Keywords
  if abstract != none or keywords.len() > 0 {
    block(inset: (x: 1cm), below: 24pt, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, justify: true)
      if abstract != none {
        strong(_str("abstract"))
        h(0.6em)
        abstract
      }
      if keywords.len() > 0 {
        v(6pt)
        strong(_str("keywords"))
        h(0.6em)
        keywords.join[#h(0.5em)$dot.c$#h(0.5em)]
      }
    })
  }

  body
}
