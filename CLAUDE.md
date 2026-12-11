# CLAUDE.md

## Project Overview

Personal portfolio website for Jeremy Borthwick, a product designer based in Boston. Showcases UI/UX work for clients including Medium, Meta, Ten Percent Happier, Mapkin, MapQuest, Harvard Magazine, MINI, CS Monitor, Kill Screen, Franciscan, and Saucony.

## Tech Stack

- **Static HTML** with vanilla CSS
- **GitHub Pages** for hosting (jborthwick.github.io)
- **Jekyll** for includes/partials (minimal usage)
- **Google Fonts** - Merriweather for typography

## Project Structure

```
/
├── index.html           # Main portfolio page
├── casestudy_home.html  # Case study detail page
├── default.html         # Default layout template
├── template.html        # Base template
├── _includes/           # Jekyll partials
│   ├── head.html
│   └── footer.html
├── stylesheets/
│   ├── articles.css     # Main article/portfolio styles
│   ├── normalize.css    # CSS reset
│   ├── styles.css       # Additional styles
│   └── stylesheet.css   # Base styles
├── images/              # Optimized images for web
├── images_src/          # Source images (pre-optimization)
├── docs/                # PDFs (resume, etc.)
└── movies/              # Video files
```

## Development

No build step required. Edit HTML/CSS directly.

To run locally with Jekyll:
```bash
bundle install
bundle exec jekyll serve
```

## Features

- **Dark mode** - Automatically respects system preferences via `prefers-color-scheme: dark`
- **Smooth scroll** - CSS `scroll-behavior: smooth` for nav link animations
- **Active nav highlighting** - JavaScript tracks scroll position and highlights current section
- **SEO meta tags** - Open Graph and Twitter Card tags for social sharing
- **Accessibility** - All images have descriptive alt attributes

## Style Conventions

- Use `<span class="highlight">` for emphasized text within paragraphs
- Images use `article-img-large` class, with optional `series` or `long` modifiers
- Navigation links use anchor IDs (`#medium`, `#meta`, `#tenpercent`, etc.)
- Keep image filenames descriptive (e.g., `sqsphero_tph_1@2x.jpg`, `medium_tk_1.jpg`)
- New images: keep the original in `images_src/`, and put a compressed copy in `images/` (`sips -Z 1600 -s formatOptions 60` works well; large images display up to ~1150px wide)

## Content Updates

- Résumé source is `resume.html` (US Letter, sized in points). After editing it, regenerate the PDF with `swift tools/export_resume.swift`, which writes `docs/jborthwick_resume.pdf` and warns if content runs past one page
- Keep the phone number and street address off the public résumé
- Portfolio sections ordered in nav by prominence/recency
- Each project section uses `<h3 id="project-id">` for navigation targeting
