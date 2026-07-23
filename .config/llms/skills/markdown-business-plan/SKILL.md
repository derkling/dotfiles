---
name: markdown-business-plan
description: >-
  Complete workflow guide for authoring, version-tracking, styling, asset-generating,
  and rendering multi-file Markdown business plans to PDF.
---

# Markdown Business Plan & Specification Workflow

## 1. Document Organization & Modular Hierarchy
- **Main Plan (`*_Business_Plan.md`):** Executive summary, market data, regulatory context,
  competitive landscape & SWOT, business setup, revenue models, execution roadmap.
- **App Specification (`*_App_Spec.md`):** Consumer/operator app features, user journeys,
  offline-first architecture (SQLite/WatermelonDB), infrastructure OPEX, API specs.
- **Financial Simulation Spec (`*_Simulation_Spec.md`):** Input parameter registry, dynamic yield
  pricing formulas, insurance models, municipal surcharge math, export data schema.
- **Review Archives (`reviews/NN_(Plan|Design).md`):** Log of all user review feedback rounds.
- **Reference Summaries (`references/*.md`):** Local summaries of official reports, laws, and competitor analysis.

## 2. Text Formatting & Formatting Rules
- **Line Length:** ALL Markdown text lines MUST be wrapped to **80 columns maximum**.
- **Whitespace:** Trailing whitespace must be removed from all lines.
- **No ASCII Art Tables:** NEVER create ASCII box drawings or ASCII tables.
- **Tables:** Use standard GFM Markdown tables or render PNG diagram cards under `assets/`.

## 3. Visual Asset Generation (Puppeteer)
- Maintain `scripts/generate_assets.js` using headless Puppeteer to generate high-resolution PNG diagrams:
  - `assets/revenue_share_diagram.png`
  - `assets/operator_onboarding_diagram.png`
  - `assets/gantt_roadmap.png`
  - `assets/swot_matrix.png`

## 4. PDF Rendering & Stylesheet Configuration
- Maintain `assets/pdf_stylesheet.css` specifying font families (Outfit, Inter), primary colors,
  card container borders, and orphan header protections:
  ```css
  h1, h2, h3, h4, h5, h6 { break-after: avoid-page !important; break-inside: avoid-page !important; }
  h1 + p, h2 + p, h3 + p { break-before: avoid-page !important; }
  ```
- Render PDFs via `md-to-pdf` using the custom stylesheet.

## 5. Build Automation & Git Hygiene
- **Justfile Targets:**
  - `install`: Checks if `node_modules` exists; if not, runs `npm install`.
  - `assets`: Runs `node scripts/generate_assets.js`.
  - `pdf`: Converts all `.md` files to `.pdf` using `md-to-pdf` and the CSS stylesheet.
  - `clean`: Removes generated `*.pdf` and `assets/*.png`.
  - `clean-all`: Removes `node_modules` and all build artifacts.
- **Git Ignore:** Keep `node_modules/`, `*.pdf`, and `assets/*.png` in `.gitignore`. Commit `package.json`, `justfile`, `assets/pdf_stylesheet.css`, and source `.md` files.
- **Commit Formatting:** Commit messages wrapped to 78 cols, imperative tone, `[Tag]` prefix, empty line, and `Signed-off-by`.
