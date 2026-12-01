---
name: quick-mockup
description: Generate UI mockups as standalone HTML pages using the Sailwind design token system. Use this skill when asked to create mockups, prototypes, or HTML previews for an app or feature — given a text description (app spec, PRD, feature brief) and/or a reference screenshot/image. Produces coherent multi-page HTML mockups styled exclusively from the Sailwind design tokens (colors, typography, spacing, gradients). Do NOT use the frontend-design skill for these tasks.
metadata:
  title: Quick Mockup
  prompt: "Use the quick-mockup skill to mock this up: "
  tags:
    - Define
  human-reviewer: Philip Levy
  last-reviewed: 2026-05-22
---

# Quick Mockup

Generate standalone HTML mockup pages for an app using the Sailwind design token system.

## UX Content Standards

When generating any UI copy (buttons, labels, dialog titles, error messages, tooltips, placeholders, confirmation messages), apply the rules from the `ux-content-standards` skill. The most common rules to internalize:

- **Buttons**: ALL CAPS, specific action verb, no punctuation
- **Dialog titles**: "Verb Noun" Title Case
- **Labels / headings / tabs**: Title Case
- **Everything else** (instructions, tooltips, options, placeholders): sentence case
- **No "please"**, no "invalid", no user blame in errors — use "we" framing

If the `ux-content-standards` skill is available in your context, read it for the full rule set. Apply the rules passively during generation — don't run a separate content audit pass after every iteration.

---

## Inputs

The user will provide one or both of:
- A text description / app spec / PRD (business context)
- A reference image or screenshot to match

## Workflow

1. At the **start of the session**, ask the user two quick setup questions (unless they've already told you):
   - **Screenshots?** Do they want PNG screenshots captured for each page? (See [Screenshots](#screenshots) for the options.) Default to asking rather than always capturing.
   - **Deploy?** Will they want to share this on a UX Site when it's ready? (You don't deploy until asked — this just sets expectations. See [Deploying to a UX Site](#deploying-to-a-ux-site).)
   Keep it to one short message; don't interrogate.

2. Read the design tokens from the live source: https://cdn.jsdelivr.net/gh/pglevy/sailwind@main/public/tokens.json
   - Fetch this URL at the start of every generation to get the current token values
   - Do NOT copy or embed the token file — always reference it live

3. Determine which pages/screens to generate based on the input. If the spec describes multiple views, generate each as a separate HTML file.

4. Generate each page as a standalone HTML file following the rules below. As files grow, watch for the complexity signals in [Handling Increasing Complexity](#handling-increasing-complexity).

5. Save files into an `html/` subfolder within the current working directory (or wherever the user specifies).

6. After all HTML files are saved, run the icon validation script to check for invalid Font Awesome icon references. The script is located at `scripts/validate-icons.sh` within the global skills directory where this skill is installed. Run it from the project root. If any invalid icons are found, fix them in the HTML files before proceeding — replace with valid free alternatives suggested by the script, or choose a different icon from the free set.

7. **If the user opted in to screenshots**, run the screenshot script to sync the `screenshots/` folder. The script is located at `scripts/screenshot.sh` within the global skills directory where this skill is installed. Locate and run it from there — do not copy it into the project. If they declined, skip this step.

8. Offer to start a local web server from the `html/` directory. Use the `serve.sh` script located at `scripts/serve.sh` within the global skills directory where this skill is installed. It automatically finds an available port (starting at 8000) so it won't conflict with other running servers. Report the URL it prints back to the user.

9. When the user wants to share the mockup beyond their own machine, offer to deploy it to a UX Site. See [Deploying to a UX Site](#deploying-to-a-ux-site).

## HTML Generation Rules

- Each file must be fully self-contained (no external CSS files, no shared stylesheets)
- Derive ALL styles directly from the token values you fetched — colors, typography, spacing, radius, gradients
- DO NOT assume any CSS framework (no Tailwind, Bootstrap, etc.)
- DO NOT use the `frontend-design` skill
- Navigation between pages should use relative links

### Icons
Use Font Awesome — include this CDN link in every page:
```html
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/7.0.1/css/all.min.css">
```
Do NOT use emoji as icons.

### Charts
If the design calls for charts, use Chart.js:
```html
<script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js"></script>
```

### Token Usage
Resolve all token aliases (e.g. `{color.blue.500}`) to their actual values when writing CSS. Base all design decisions on what you find in the fetched file — do not guess or infer token values.

## Output

- One `.html` file per screen/page
- Files placed in `html/` subfolder
- Pages should be visually coherent as a set
- Optionally, a `screenshots/` folder with a PNG per page (only if the user opted in)
- Optionally, deployed to a shared UX Site for stakeholder review

## Icon Validation

A script at `scripts/validate-icons.sh` within this skill's global install location checks all HTML files for Font Awesome icon classes that don't exist in the free CDN CSS.

- Fetches the FA 7.0.1 free CSS and extracts valid icon names
- Scans all `fa-*` classes in HTML files (ignoring style prefixes and utility classes)
- Reports invalid icons with suggested alternatives when available
- Exits with code 1 if any invalid icons are found

Many icons that AI agents "guess" are actually Font Awesome Pro icons not available in the free tier. Always run this validation before presenting mockups.

## Screenshots

Screenshots are **optional** — ask at the start of the session (Workflow step 1) rather than always capturing them. They're useful for sharing a static set of states in a doc or comment, but for a live, clickable mockup the local server or a UX Site deploy is often enough.

A script at `scripts/screenshot.sh` within this skill's global install location captures PNG screenshots of all HTML files.

- Screenshots are saved to a `screenshots/` folder at the project root
- Filename matches the HTML file without the `.html` extension
- Default resolution: 1600×1000 at 2x (retina), resulting in 3200×2000px images

To run manually, locate `screenshot.sh` in the global skills directory where this skill is installed and run it from the project root. Do not copy the script into the project.

Requires `uv` to be installed (`brew install uv` or https://docs.astral.sh/uv/getting-started/installation/).

### Variations (offer when they add value)

The default is a single viewport-height shot per page. When the user wants more, these are low-effort ways to add variation without complicating the core workflow — offer them, don't do them by default:

- **Full-page vs. viewport** — the default crops to the 1600×1000 viewport. For long, scrolling pages, a full-page capture (the entire scroll height) shows the whole layout. `shot-scraper` supports this; capture the key full-page shots manually when they matter.
- **States within a page** — to show an empty / populated / error / hover / modal-open state, generate that state as its own HTML file (or toggle it with a URL hash / query param) and screenshot each. Keeping states as separate files also keeps them easy to deploy and link.
- **Video walkthroughs** — for flows where motion matters (transitions, a multi-step interaction), a short screen recording communicates more than stills. Playwright can record video of a scripted click-through; reach for it only when a flow genuinely needs motion, and keep the script minimal.

Don't bolt all of these on automatically. Pick the one that answers the question the user is actually asking.

## Handling Increasing Complexity

Mockups are meant to stay *quick*. Watch for two signals that a mockup is outgrowing this skill, and nudge the user rather than silently pushing through:

### A single file is getting too big

- As a rough rule of thumb, when one HTML file passes **~1000 lines**, pause and offer to split it. Good split lines: separate pages/screens into their own files, or extract a large repeated block (a long data table, a complex form) into its own page.
- Splitting keeps each file readable, faster to regenerate, and easier to screenshot or deploy individually.
- Keep navigation between the split files working with relative links.

### The work is getting into component-level specifics

If the user starts asking for things that belong to a real build rather than a mockup — reusable components, real data binding, interactive state management, routing, a component library, or "can we make this the actual app" — that's the signal this has outgrown a quick mockup.

- Name it: explain that a quick mockup is a low-fidelity, throwaway artifact for aligning on direction, and that what they're describing is a real front end.
- **Offer to convert to a Sailwind project** using the `setup-sailwind` skill, which can stand up a new Sailwind project (from the sailwind-starter template) where components, real tokens, and app structure live properly.
- Let the user decide — some will want to keep iterating on the throwaway mockup a bit longer, and that's fine. The point is to surface the option, not force the migration.

## Deploying to a UX Site

When the user wants to share a mockup beyond their own machine, deploy the `html/` (and optionally `screenshots/`) to a shared UX Site. This pushes the mockup into the `docs/ux-sites` repo and opens a merge request; once merged, the mockup is browsable at a shared URL you can send to stakeholders.

A script at `scripts/deploy.sh` within this skill's global install location handles this. Run it from the project root (the folder containing `html/`):

```sh
bash <skills-dir>/quick-mockup/scripts/deploy.sh --site <site-name>
```

- `--site <site-name>` (required) — a short, url-friendly slug for the folder under `sites/` in `ux-sites` (e.g. `orders-redesign`). Reusing an existing name updates that site.
- `--no-screenshots` (optional) — deploy the `html/` only and skip the `screenshots/` folder.

The script clones `ux-sites`, syncs the mockup into `sites/<site-name>`, pushes a `deploy/<site-name>-NNNNN` branch, and opens an MR with `glab`. It does **not** merge — a human reviews and merges the MR. Requires `glab` to be installed and authenticated.
