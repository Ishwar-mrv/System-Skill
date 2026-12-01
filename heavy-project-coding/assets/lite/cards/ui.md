# Card: page, screen, style, animation
1. Use the project's colors, fonts and components. Nothing yet? Propose tokens in docs/DESIGN.md and wait for the ok.
2. Colors only from CSS variables. Text contrast at least 4.5:1.
3. No emoji anywhere. Use real SVG icons from one set. Icon-only buttons need an aria-label.
4. One primary button per view. Button text = verb + noun. Inputs have visible labels.
5. Every data view has loading, empty and error states.
6. Fonts: max 2 families, rem sizes, body 16px or more, line height 1.5 to 1.6. Hindi: lang="hi", line height 1.6 to 1.8, no letter-spacing.
7. Animation only with a reason (feedback, orientation). 100 to 300 ms, transform and opacity only, respect reduced motion.
8. No filler text, no fake numbers, no extra sections or effects that were not asked for.
9. Check at 360px width and with the keyboard. Run preflight.
