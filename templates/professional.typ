
//
// ==================================================
// 1. DESIGN CONFIGURATION
// ==================================================
//

// Colors — extracted from the original PDF
#let primary = rgb("#202B3A")    // Name, headings and project titles
#let secondary = rgb("#546071")  // Dates, subtitle and contact details
#let link-color = rgb("#2357A5") // Email, LinkedIn and GitHub links
#let body-color = rgb("#26292D") // Paragraphs and descriptions

// Font family
#let font-family = "DM Sans" // Main typeface

// Font sizes — extracted from the original PDF
#let name-size = 21pt             // Full name
#let title-size = 11.6pt          // Professional title
#let contact-size = 10.2pt        // Contact information
#let section-size = 10.3pt        // Section headings
#let summary-size = 10.7pt        // Professional summary
#let project-title-size = 10.1pt // Project titles
#let description-size = 10.4pt   // Project descriptions
#let date-size = 8.5pt           // Project and education dates
#let education-title-size = 10pt // Education title
#let activity-size = 10.4pt      // Activities
#let skill-size = 10.4pt         // Technical skills
#let language-size = 10.4pt      // Languages
#let bullet-size = 10pt          // Bullet symbol
#let github-size = 9pt           // Optional project GitHub link

// Page and text metrics
#let page-format = "a4" // Reference paper size
#let margin = 29pt // Horizontal inset and minimum bottom clearance
#let name-baseline = 29pt // First baseline below the page top
#let ascent = 0.7 * description-size // Fixed line box above each baseline (DM Sans cap height)
#let title-step = 20pt // Name to professional title
#let contact-step = 16pt // Title to contacts
#let divider = "  |  " // Double spaces around contact separators

// Section distances measured from the preceding baseline
#let header-gap = 24pt // Contacts to first heading
#let summary-gap = 20.1pt // Summary to projects heading
#let projects-gap = 19.7pt // Final bullet to education heading
#let body-gap = 19.6pt // Before activities and skills headings
#let skills-gap = 18.6pt // Skills to languages heading
#let rule-offset = 4pt // Heading baseline to rule center
#let rule-width = 0.55pt // Thickness of full-width rules
#let summary-start = 20.7pt // Rule to first summary line
#let entry-start = 20pt // Rule to first dated title
#let body-start = 20.4pt // Rule to first undated body line

// Paragraph and entry baseline distances
#let summary-step = 14.8pt // Wrapped summary lines
#let project-step = 29.7pt // Last description line to next project title
#let description-start = 15.4pt // Project title to first bullet text
#let description-step = 14.1pt // Wrapped project lines
#let bullet-step = 17.1pt // Between distinct bullets
#let marker-indent = 3pt // Left margin to marker
#let marker-rise = 0.4pt // Marker baseline above description
#let body-indent = 15pt // Left margin to bullet text
#let date-gap = 8pt // Minimum title/date clearance retained for long titles
#let education-start = 16.4pt // Education title to description
#let education-step = 14pt // Wrapped education lines
#let activity-step = 16pt // Activity lines
#let skill-step = 15pt // Technical skill lines

// Each line ends at its baseline. Subtract the next line's ascent once.
#let gap(distance) = v(distance - ascent)

// Headings and rules stay in normal document flow.
#let section(title, before, after) = {
  gap(before)
  text(size: section-size, weight: "bold", fill: primary, upper(title))
  v(rule-offset)
  line(length: 100%, stroke: rule-width + primary)
  gap(after)
}

// A shared top edge aligns the date baseline with the first title line.
#let entry(title, date, title-size: project-title-size) = grid(
  columns: (1fr, auto), column-gutter: date-gap, align: (left, right),
  text(size: title-size, weight: "bold", fill: primary, title),
  text(size: date-size, fill: secondary, date),
)

// Use a separate marker column so wrapped lines retain the same indent.
#let bullets(items, suffix: []) = {
  for (i, item) in items.enumerate() {
    gap(if i == 0 { description-start } else { bullet-step })
    grid(
      columns: (body-indent, 1fr),
      [#h(marker-indent)#text(size: bullet-size, baseline: -marker-rise)[•]],
      [#item#if i == items.len() - 1 { suffix }],
    )
  }
}

// Main CV layout
#let resume(cv) = {
  set page(paper: page-format, margin: (rest: margin, top: name-baseline - ascent))
  set text(font: font-family, size: description-size, fill: body-color,
    kerning: false, ligatures: false, top-edge: ascent, bottom-edge: 0pt)
  set block(spacing: 0pt)
  set par(spacing: 0pt, leading: description-step - ascent)

  let info = cv.personalInfo // Contact fields shared by all header lines
  align(center, {
    text(size: name-size, weight: "bold", fill: primary, info.name)
    gap(title-step)
    text(size: title-size, fill: secondary, info.title)
    gap(contact-step)
    text(size: contact-size, fill: secondary, (
      info.location,
      link("tel:" + info.phone.replace(" ", ""), info.phone),
      text(fill: link-color, link("mailto:" + info.email, info.email)),
      text(fill: link-color, link(info.linkedin)[LinkedIn]),
      text(fill: link-color, link(info.github)[GitHub]),
    ).join(divider))
  })

  section("Professional Summary", header-gap, summary-start)
  block[
    #set par(leading: summary-step - ascent)
    #text(size: summary-size, cv.professionalSummary)
  ]

  section("Projects & Hackathon Experience", summary-gap, entry-start)
  for (index, project) in cv.projects.enumerate() {
    let url = project.at("github", default: none) // Optional repository URL
    // Keep the repository link with the last word of the final bullet.
    let suffix = if url != none and url.trim() != "" [~#text(fill: link-color, size: github-size)[\[#link(url.trim())[GitHub]\]]]
    let descriptions = bullets(project.description, suffix: suffix) // Visible bullet list
    block(breakable: false)[
      #entry(project.name + " / " + project.technologies, project.date)
      #descriptions
    ]
    if index < cv.projects.len() - 1 {
      // A wrapped link can use one line of the inter-project whitespace.
      layout(size => {
        let height(body) = measure(body, width: size.width).height // At actual column width
        let extra = height(descriptions) - height(bullets(project.description)) // Link overflow
        gap(project-step - calc.min(extra, description-step))
      })
    }
  }

  section("Education", projects-gap, entry-start)
  for (index, edu) in cv.education.enumerate() {
    if index > 0 { gap(project-step) }
    entry(edu.school + " - " + edu.degree, edu.date, title-size: education-title-size)
    gap(education-start)
    block[
      #set par(leading: education-step - ascent)
      #edu.description
    ]
  }

  section("Activities", body-gap, body-start)
  block[
    #set text(size: activity-size)
    #set par(leading: activity-step - ascent)
    #cv.activities.map(a => [#strong(a.title + ":") #a.description]).join(linebreak())
  ]

  section("Technical Skills", body-gap, body-start)
  block[
    #set text(size: skill-size)
    #set par(leading: skill-step - ascent)
    #cv.skills.pairs().map(((key, value)) => [#strong(key + ":") #value]).join(linebreak())
  ]

  section("Languages", skills-gap, body-start)
  text(size: language-size, cv.languages.join(" | "))
}
