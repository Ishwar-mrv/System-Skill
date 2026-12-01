# Build mode: plan and build a complete premium website or app

Use when the user says: build a website, build an app, website banao, app banao, use this skill to build, make a complete site. Build mode follows the plan gate: no code before the plan is approved. It may use research anywhere (docs, GitHub, reference sites) to choose the best approach.

## Phase 0: intake (one short batch, max 6 questions)
Ask only what is missing: purpose and audience, pages or features wanted, brand (name, logo, colors, tone), content that already exists (text, photos, prices, contact), stack or hosting preference, login and roles needed, languages (English, Hindi, both), deadline. State an assumption for everything unanswered and go on.

## Phase 1: research (time-boxed, see `research-first.md`)
1. Find 3 to 5 reference sites or apps in the same category. Note structure, sections, tone, conversion path, what feels premium. Learn patterns, never copy layout, text, images or code.
2. Check docs and examples for the chosen stack (current versions). Pick libraries only when needed and ask before adding one.
3. Images and icons: only assets with a clear license (own photos, Unsplash or Pexels license, Lucide, Heroicons, Phosphor). Fonts: see `typography.md`.
4. Write 8 to 12 lines of research notes in docs (what you found, what you chose, why). No web access: say so, ask the user for 2 or 3 reference links.

## Phase 2: plan (docs/PLAN.md, then wait for the ok)
Fill from `assets/docs-templates/`. The plan holds:
- **Goal and audience**, one line each.
- **Sitemap** and **page specs**: for each page its purpose, sections in order, one primary action, content needed.
- **Features** as must, should, later. Only musts are built first.
- **Roles and permission matrix** if there is login (see `auth-and-profiles.md`), written in AUTH.md.
- **Data model** draft (tables or collections, relations).
- **Stack**, hosting, folder structure.
- **Design direction:** palette, fonts, icon set, motion level, in DESIGN.md as tokens (start from `assets/starter/tokens.css`).
- **Content plan:** real content from the user, what is missing, short neutral placeholders marked clearly.
- **Quality targets:** see Phase 5.
- **Phases** with a done-condition each, and the deploy plan.
Choose sections from the menu below. Do not include all of them.

## Section menu for websites (pick what the goal needs)
| Section | Rule |
|---|---|
| Header and navigation | Logo, 5 to 7 links, one clear call to action, sticky with a subtle scrolled state, mobile menu with big targets |
| Hero | One H1 with the value in plain words, one supporting line, one primary and at most one secondary action, one relevant visual (real photo or product view). Visible on a phone without scrolling |
| Trust | Real numbers, real logos, real photos, certifications, results. Nothing invented |
| What you offer | Courses, services or products as cards with price or duration, real details, one action each |
| How it works or process | 3 to 5 steps, only if the process is not obvious |
| Proof | Testimonials or results with real names and permission, only if they exist |
| Gallery or work | Consistent crop and treatment, lazy loaded, real photos |
| FAQ | Real questions people ask, accordion, answers short |
| Contact or enquiry | Few fields (name, phone or email, message), clear success state, spam protection, address, hours, map, phone and WhatsApp click-to-chat for local businesses |
| Footer | Contact, main links, social links, legal pages (privacy, terms) if data is collected. Have the legal text reviewed |
| Utility pages | Custom 404, error page, thank-you page |
For web apps add: onboarding, dashboard with the key numbers first, list and detail views, search and filters, empty states, settings, profile, notifications only if needed.

## Phase 3: foundations
Scaffold the project, git, env files (`.env.example` only), folder structure from the plan, `tokens.css` with the brand, fonts (self-hosted), icon set, base layout, a small component set (button, input, select, card, modal, toast, table, tabs, skeleton), routing, error handling, docs from templates. Verify the shell runs before features.

## Phase 4: build in vertical slices
Order: layout shell and design system, public pages, auth and profile (if needed), core features, admin side, polish, SEO and performance, security pass, deploy. For each slice: build, verify (run, test, check at 360px and 1280px), update docs, commit. A slice is done when it works end to end with loading, empty and error states.
Follow `ui-ux.md` for every element, `typography.md` for text, `security.md` always, `auth-and-profiles.md` for login, `supabase.md` for SQL. Agents: default 0, max 3, see `agents-and-tokens.md`.

## Premium bar (what makes it feel top-tier)
1. A visitor understands what this is and what to do within 5 seconds.
2. One consistent system: the same colors, type scale, spacing, radius and icons everywhere.
3. Restraint: few colors, few fonts, generous whitespace, one focal point per section.
4. Real content and real imagery with one consistent treatment (aspect ratio, tone). No stock-photo filler.
5. Fast: pages feel instant, images sized, fonts do not jump.
6. Details: hover, focus, pressed, disabled, loading, empty and error states exist everywhere. Forms feel good (right keyboard, autofill, clear errors).
7. Motion with purpose: subtle entrance, feedback and state changes, nothing decorative, reduced motion respected.
8. Accessible: keyboard works, contrast passes, text scales, screen reader landmarks.
9. Tight copy: every line has a job, active voice, same words for the same things.
10. Trust details: contact info, legal pages, working favicon and social preview, no broken links, no console errors.
The skill sets this bar and the checks. The result still depends on the model and tools running it, so verify by looking at the real pages.

## Phase 5: quality gates (before calling it done)
- **Performance targets:** LCP under 2.5 s, INP under 200 ms, CLS under 0.1. Run Lighthouse if available and aim for 90 or more on Performance, Accessibility, Best Practices and SEO. Not measurable: say "not verified".
- **Images:** WebP or AVIF, correct dimensions with `width` and `height`, `loading="lazy"` below the fold, the hero image preloaded, no image over about 200 to 300 KB without a reason.
- **Code:** small initial JavaScript (marketing pages ideally under about 170 KB compressed), no unused libraries, code splitting for heavy parts, caching headers.
- **SEO:** unique title (about 60 characters) and meta description (about 155) per page, one H1, semantic landmarks, alt text, canonical URL, `sitemap.xml`, `robots.txt`, Open Graph and Twitter tags with a share image, JSON-LD (Organization, LocalBusiness, Course as fits), clean URLs, internal links, `hreflang` if two languages.
- **Accessibility:** WCAG 2.2 AA basics, keyboard only pass, screen reader landmarks, focus visible, `lang` set.
- **Responsive:** 360, 768, 1024, 1440 px. No horizontal scroll. Check Chrome, Safari and Firefox at least once.
- **Forms:** every form submitted with good and bad data, spam protection, success and error states.
- **Security:** `security.md` checklist, `quick-scan.sh`, headers, no secrets, auth test matrix if login exists.
- **Content:** no lorem ipsum, no fake numbers, all placeholders listed for the user.
- **Analytics and cookies:** only if asked. If tracking is added, add a consent notice and mention it in the privacy page.

## Phase 6: deploy and handoff
Env variables set on the host, preview deploy first, custom domain and HTTPS, redirects, error monitoring (if asked), backup plan for the database. Write README (run, build, deploy), SETUP.md, and a short "how to update content" note. Run `docs-check.sh`.

## Final report (short)
What was built (pages and features), where it runs, how to run and deploy, quality results (measured or not verified), content still needed from the user, suggestions not done, docs updated.

## Mobile apps
Same phases. Also follow platform guidelines (Material 3 or Apple HIG), explain each permission before asking, handle offline and slow networks, deep links, secure token storage (Keychain or Keystore), signing and release steps. Stack details: `mobile-and-other.md`.
