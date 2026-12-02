# Premium UI/UX rules (anti-slop)

Goal: clean, branded, fast, easy to use. Premium comes from consistency and restraint, not from decoration.

## 0. Order of work
1. Look for an existing brand or design system first: CSS variables, Tailwind config, DESIGN.md, theme file, logo colors. Use it. Do not invent a new look for an existing product.
2. No design system: propose design tokens (palette, fonts, spacing, radius, shadows) in `docs/DESIGN.md`, wait for the user's ok, then build.
3. Build with tokens only. No hard-coded hex values or random pixel sizes scattered in components.
4. Before finishing, run the checklist at the bottom.

## 1. Color (branded palette)
- Structure: 1 primary brand color, 1 accent (used rarely), neutrals (5 to 7 steps), semantic colors (success, warning, danger, info). Rough balance: 60% neutral surfaces, 30% secondary/neutral text and borders, 10% brand and accent.
- Brand color is the user's. If they have a logo or brand, take colors from it. If not, choose a starting palette below and get approval.
- Define colors once as CSS variables (`--color-primary`, `--color-surface`, `--color-text`, `--color-muted`, `--color-border`, `--color-success`, ...). Components use the variables.
- Text contrast: at least 4.5:1 for normal text, 3:1 for large text and UI borders. Check with a contrast tool, do not guess. Light accent colors (gold, yellow, light green) are fills or accents with dark text, not text on white.
- Do not use color alone to show meaning (add icon or text). Max one accent color. No default purple-blue gradients, no rainbow, no neon glow.
- Dark mode only if the user asks. If added, define a full second token set, do not just invert.

### Starting palettes (pick one, adjust to the brand, then check contrast)
| Name | Primary | Accent | Surface | Text | Muted text | Border |
|---|---|---|---|---|---|---|
| Navy and Gold (education, institute) | #0F2A4A | #C9A24B | #F7F8FA | #14202E | #5B6B7D | #E3E7EC |
| Indigo and Slate (software, dashboards) | #4F46E5 | #14B8A6 | #F8FAFC | #0F172A | #475569 | #E2E8F0 |
| Teal and Charcoal (finance, accounts) | #0F766E | #F59E0B | #F9FAFB | #111827 | #4B5563 | #E5E7EB |
| Maroon and Warm Neutral (traditional, premium) | #7A1F2B | #B8863B | #FAF7F2 | #2B2024 | #6B5B5F | #E8DFD6 |

Semantic colors (text-safe on white): success #15803D, warning #B45309, danger #B91C1C, info #1D4ED8. Use light tints for backgrounds of alerts.

## 2. Typography
Full font rules, pairings, loading and Hindi text: `typography.md`. Starter tokens: `../assets/starter/tokens.css`.
- Max 2 font families (one is enough). Use what the project already uses. Adding a web font needs the user's ok. For Hindi use a Devanagari font (for example Noto Sans Devanagari) and set `lang="hi"`.
- Scale: 12, 14, 16, 20, 24, 32, 40. Body 16px (14px minimum for dense tables). Line height 1.5 for body, 1.2 to 1.3 for headings.
- Line length 60 to 75 characters. Left-align body text. No all-caps paragraphs. Max 3 weights.
- One H1 per page. Heading levels in order.

## 3. Layout and spacing
- Spacing scale on a 4px base: 4, 8, 12, 16, 24, 32, 48, 64. Use only these.
- One border radius family (for example 8px for controls, 12px for cards). Same everywhere.
- Shadows: at most 3 levels, soft and low opacity. Prefer 1px borders for structure.
- Align to a grid, keep consistent page padding. Group related items closer than unrelated ones.
- Mobile first. Check 360px, 768px, 1024px, 1280px. No horizontal scroll. Tables scroll inside their own container.
- No cards inside cards. No more than one hero per page. Whitespace is a feature.

## 4. Icons (real icons, no emoji)
- No emojis anywhere in the product: not in UI, buttons, headings, labels, placeholders, toasts, empty states, console logs, commit messages.
- Use real SVG icons from ONE set, one style (outline or filled), one stroke width. Sizes 16, 20 or 24px. Color follows text color via `currentColor`.
- Use the icon set the project already has. If none: ask before adding a library. Single-file HTML: inline SVG. If a library is loaded from a CDN, pin the version.
- Icon-only buttons need an accessible name (`aria-label`) and a tooltip. Decorative icons get `aria-hidden="true"`.
- Do not add an icon to everything. Icons help scanning: nav items, actions, status. Not every heading or paragraph.

## 5. Components (rules per element)
- **Buttons:** one primary action per view. Hierarchy: primary (filled), secondary (outline), tertiary (text), danger (red, only for destructive). Label = verb + noun ("Save student", "Download receipt"). Min height 40px desktop, 44 to 48px touch. States: default, hover, focus-visible, active, disabled, loading (spinner, label stays, no double submit).
- **Forms:** visible label above the field (placeholder is not a label). Correct input type, `autocomplete`, `inputmode`. Mark optional fields, not required ones, if most are required. Validate on blur and submit. Error text says what is wrong and how to fix it, next to the field. Keep entered data on error. One column on mobile. Submit button at the end, disabled only while sending.
- **Tables:** header row sticky for long tables, numbers right-aligned, consistent date and currency format, row actions at the end, sorting and search only if data is large, pagination or virtual scroll for long lists, empty state when no rows.
- **Cards:** one purpose, one main action. No decorative badges, no duplicate info.
- **Navigation:** 5 to 7 top-level items max, clear current-page state, same place on every page. Breadcrumbs only for deep levels. Mobile: bottom bar or drawer, big touch targets.
- **Modals:** only for decisions or short focused tasks. Trap focus, close with Esc and a close button, return focus after. Never stack modals. Confirm destructive actions, name what will be deleted.
- **Toasts / alerts:** short, auto-dismiss in 4 to 6 seconds for success; errors that need action stay until fixed. Do not use toasts for critical info.
- **Dropdowns, tabs, accordions:** keyboard operable, visible selected state. Tabs for peer views, not for steps.
- **Loading, empty, error states are required** for every data view. Skeletons for loads over 300ms, spinner for short actions. Empty state: one line what is missing and one action. Error: what happened and a retry.
- **Feedback:** every action shows a response within 100ms (pressed state, spinner, or result).
- **Destructive actions:** confirm or offer undo.

## 6. Motion (only with a UX purpose)
- Allowed reasons: feedback (press, success), orientation (where did this come from), continuity (state change), attention (one thing that needs it). If it has no reason, remove it.
- Timing: micro 100 to 200ms, transitions 200 to 300ms, large movements max 400ms. Enter: ease-out. Exit: ease-in, a little faster than enter.
- Animate `transform` and `opacity` only. Not width, height, top, left.
- Hover effects subtle (small color or elevation change). Do not rely on hover on touch screens.
- Page load: no animation that delays content. Stagger at most 3 elements, under 300ms total.
- Not allowed: looping decorative animations, bouncing, parallax everywhere, auto-playing carousels, cursor effects, animated gradient backgrounds, text that types itself, scroll-jacking.
- Always support `prefers-reduced-motion: reduce` (turn off non-essential motion).

## 7. Anti-slop: text and content
Every piece of text must have a job: label, instruction, status, or action. If it has none, delete it.
- No lorem ipsum, no "Welcome to our platform", no marketing filler, no paragraphs that restate the heading.
- Max one short subtitle line under a heading. Descriptions only where a user needs them to decide.
- No invented content: fake statistics ("1000+ students", "100% placement"), fake testimonials, fake logos, fake names, fake prices. Use the user's real content. If it is missing, use a short neutral placeholder and list what content you need from the user.
- Microcopy: short, active, specific. Same word for the same thing everywhere (do not mix "Delete", "Remove", "Discard").
- Error messages: what happened + what to do. No "Oops!", no blame, no jargon.
- Do not add sections, cards, banners, badges, tooltips, stats rows or "features" blocks that were not asked for. Strict scope applies to UI as much as to code.
- Do not repeat the same blurb in 3 places. Do not write a description under every button.

## 8. Anti-slop: visual
No gradient text, no neon glow, no glassmorphism or blurred blobs as default decoration, no purple-blue AI gradient, no random stock illustrations, no emoji bullets, no endless 3-column "icon in a circle" feature grids as filler, no thick borders plus heavy shadows together, no pill shapes on everything, no centered-everything layouts, no decorative dividers between every section, no more than one accent color.

## 9. Accessibility (part of premium)
Semantic HTML (`button`, `nav`, `main`, `label`), keyboard reachable with visible `:focus-visible`, alt text for meaningful images, contrast as above, touch targets 44px, text resizable, `lang` attribute set, no information only in color or animation.

## 10. Finish checklist
1. Colors, fonts, spacing and radius all come from tokens. No stray hex values.
2. No emoji anywhere. Icons are from one set and have labels where needed.
3. One primary action per view. Button labels are verb + noun.
4. Loading, empty and error states exist.
5. Every animation has a reason, uses transform/opacity, and respects reduced motion.
6. No filler text, no fake numbers, nothing added that was not asked for.
7. Checked at 360px width and with keyboard only.
8. Contrast checked for text and controls.
