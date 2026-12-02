# Typography and fonts

Premium typography is few fonts, a clear scale, correct spacing, fast loading and correct Hindi rendering. Starter CSS with all of this: `assets/starter/tokens.css`.

## Choosing fonts
- **Maximum 2 families:** one sans for UI and body, optionally one display (serif or geometric) for headings. A mono font only where code is shown. One family is often enough.
- **Use what the project already uses.** Adding or changing a font needs the user's ok. Fonts must have a license that allows the use (Google Fonts are under the SIL Open Font License; check the license for anything else).
- **Pairing by personality** (pick one row, confirm with the user):

| Personality | Headings | Body | Devanagari (Hindi) |
|---|---|---|---|
| Trusted institute, education, clean | Plus Jakarta Sans | Inter | Noto Sans Devanagari |
| Modern software, dashboards | Inter or Geist | Inter or Geist | Noto Sans Devanagari |
| Premium, traditional, editorial | Fraunces, Playfair Display or Lora | Inter or Source Sans 3 | Noto Serif Devanagari for headings, Noto Sans Devanagari for body |
| Friendly, young learners | Poppins | Poppins or DM Sans | Poppins (has Devanagari) or Baloo 2 |
| Code or programming courses | any above | any above | add JetBrains Mono or IBM Plex Mono for code |

- Mixed Hindi and English: list the Latin font first and the Devanagari font second in the stack, so each character gets the right font. Pick two fonts with similar x-height and weight (Noto Sans + Noto Sans Devanagari match well).
- Avoid: decorative or script fonts for body text, more than 3 weights, faux bold or faux italic, fonts without the glyphs you need (check the rupee sign, Hindi conjuncts such as क्ष, त्र, ज्ञ, श्र, and the numerals).

## Loading (speed and no layout jump)
1. **Self-host** WOFF2 files (Fontsource or downloaded) instead of calling a third-party font server. It is faster, private and works offline. If a Google Fonts link is used: `preconnect` to both hosts and `display=swap`.
2. **Variable fonts** when available: one file for many weights.
3. **Subset** to what is used: Latin and Devanagari, only the weights used (400, 600 or 700 are usually enough).
4. `font-display: swap` for body text. `preload` only the one or two critical files (`<link rel="preload" as="font" type="font/woff2" crossorigin>`).
5. **Metric-matched fallback** (`size-adjust`, `ascent-override`, `descent-override` on a local fallback font) so the swap does not move the layout. Compute the values with a tool (Capsize, Fontaine, `next/font`), do not guess them.
6. Fallback stack always ends with `system-ui, sans-serif`.
7. Target: no visible layout shift from fonts (CLS under 0.1) and text visible at once.

## Scale and rhythm
- Sizes in `rem`, never fixed `px` for text (users can zoom). Body at least 1rem (16px). Captions at least 0.75rem. Form inputs at least 16px (smaller makes iPhones zoom in on focus).
- Fluid scale with `clamp()`: xs 12, sm 14, base 16 to 17, lg 18 to 20, xl 20 to 24, 2xl 24 to 32, 3xl 30 to 44, 4xl 36 to 56 px. Use only these steps.
- **Line height:** body 1.5 to 1.6, headings 1.15 to 1.3, large display text 1.1 to 1.2. Small UI text 1.4.
- **Line length:** 60 to 75 characters (`max-width: 70ch`).
- **Weight contrast:** headings 600 to 700, body 400, labels 500 to 600. Do not use light weights (300 or lower) for body text.
- **Letter spacing (Latin only):** large headings -0.01 to -0.02em, small uppercase labels +0.04 to +0.08em, body 0.
- **Alignment:** left-align body text. Center only short headings and short lines. No justified text on small screens. No ALL CAPS paragraphs.
- Headings `text-wrap: balance`. One H1 per page, levels in order. Max 3 different sizes inside one component.
- Numbers: `font-variant-numeric: tabular-nums` in tables, prices and stats. Format money with `Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR' })` so lakh grouping is right (1,25,000).
- Text color: not pure black on white (use about #14202E to #1A1A1A), muted text still at least 4.5:1 contrast. Links are underlined or clearly different from body text.

## Hindi and Devanagari rules
- Set `lang="hi"` on the page or the element. It selects the right glyph shapes and hyphenation.
- Line height 1.6 to 1.8 for body and at least 1.35 to 1.4 for headings. Matras above and below the line get clipped if it is tight.
- Devanagari looks smaller than Latin at the same size: use 1 to 2 px larger (or 1.05 to 1.1 times) when the text is Hindi.
- **No letter-spacing** on Hindi text (it breaks conjunct shapes). No uppercase transform, no italic, no faux bold. Turn hyphenation off.
- Do not cut Hindi words or break them with CSS tricks. Allow normal wrapping. Test long conjunct-heavy words.
- Do not put text in images. Real text is searchable, accessible and translatable.

## Test before done
Check at 200% zoom and at 360px width. Check the rupee sign and Hindi conjuncts render. Check on a low-end Android phone if possible. Reload with a slow network and confirm no jump when the font loads. Check the contrast of every text color.
