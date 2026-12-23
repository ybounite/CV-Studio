# CV Studio

A developer-friendly CV generator built with **Typst, JSON, Docker and Make**. Edit your CV content directly in VS Code, customize its design independently, and generate a professional, selectable-text PDF without a frontend or backend application.

## Project architecture

![CV Studio architecture](docs/architecture.webp)

The architecture separates content, presentation and PDF generation:

| Component | Responsibility |
| --- | --- |
| `data/cv.json` | Stores personal information, summary, projects, education, activities, skills and languages. |
| `main.typ` | Loads the JSON data and calls the selected template. |
| `templates/professional.typ` | Defines typography, colors, margins, spacing and section layouts. |
| Docker + Typst | Compiles the content and template using the configured fonts. |
| `output/CV.pdf` | The generated professional CV. |

## Project structure

```text
CV-Studio/
├── assets/
│   └── fonts/
├── data/
│   ├── cv.json          # Fictional example
│   └── default.json     # Private working copy
├── docs/
│   └── architecture.webp
├── templates/
│   └── professional.typ
├── output/
│   └── CV.pdf
├── main.typ
├── Dockerfile
├── docker-compose.yml
├── Makefile
└── README.md
```

## Getting started

### Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose v2
- GNU Make
- A code editor such as VS Code

### Build and generate

From the project root, copy the fictional example to the private file that Typst reads. The `-n` flag keeps an existing CV intact.

```bash
cp -n data/cv.json data/default.json
make build
make pdf
```

Open `output/CV.pdf` to view the result.

### Choose a PDF filename

Pass `PDF_NAME` without the `.pdf` extension. Use underscores for spaces.

```bash
make pdf PDF_NAME=My_Resume
```

This creates `output/My_Resume.pdf`. Running `make pdf` without an override and using watch mode both write to `output/CV.pdf`.

Git ignores only the default PDF. Check `git status` before committing to keep custom PDFs private.

### Watch mode

```bash
make up
```

The Typst watcher regenerates the PDF when source files change. Use `Ctrl+C` to stop an attached watcher, or `docker compose down` to stop the service.

## Available commands

| Command | Description |
| --- | --- |
| `make build` | Build the Docker image. |
| `make pdf` | Compile the CV once. |
| `make up` | Start watch mode. |
| `make fonts` | List fonts available to Typst. |
| `make logs` | View service logs. |
| `docker compose down` | Stop the Compose service. |

## Edit your CV

Edit **`data/default.json`** and run `make pdf` again. Git ignores this file and `output/CV.pdf`. Keep [data/cv.json](data/cv.json) fictional because it is public.

| Field | What to enter |
| --- | --- |
| `personalInfo` | Name, job title, location, phone, email and profile URLs |
| `professionalSummary` | A short paragraph about your experience |
| `projects` | One object per project. Each string in `description` becomes a bullet. |
| `education` | School, degree, dates and a short description |
| `activities` | A title and description for each activity |
| `skills` | Category names paired with comma-separated skills |
| `languages` | A list of languages, optionally including proficiency |

The example shows projects with and without a repository. A project’s optional `github` URL appears at the end of its last bullet. Omit the field or use `null` or `""` to hide it.

## Customize the design

Edit `templates/professional.typ` to change the visual presentation. Keep design variables centralized and documented so the template is easy to maintain.

```typst
#let font-family = "DM Sans" // Main font
#let name-size = 21pt // Name font size
#let line-spacing = 4pt // Space between wrapped lines
#let bullet-spacing = 3pt // Space between bullet points
#let project-spacing = 8pt // Space between projects
```

These values are examples; adjust the actual template variables to suit your layout. Add custom font files to `assets/fonts/` and use `make fonts` to verify their availability.

## Troubleshooting

**Invalid JSON:** Validate the data file before compiling:

```bash
python3 -m json.tool data/default.json > /dev/null
```

**Missing GitHub property:** Use `project.at("github", default: none)` instead of accessing the property directly.

**Font not found:** Check that the font is present in `assets/fonts/` and that its family name matches the template.

**Layout overflow:** Adjust font sizes, margins and spacing in the template. Review the generated PDF after each change.

## Design goals

- Separate CV content from visual design.
- Generate PDFs locally with a reproducible Docker environment.
- Maintain an editable, reusable template with selectable text and clickable links.
- Support a compact, professional A4 layout suitable for internship and job applications.

