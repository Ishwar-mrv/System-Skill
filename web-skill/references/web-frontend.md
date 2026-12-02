# Web frontend

## Plain HTML / CSS / JS (including huge single-file apps)
- Search by element id, class, function name. Edit only that block. Never reformat the file.
- Watch: duplicate ids, functions defined twice (last wins), global variable clashes, script load order, `null` from `getElementById` before DOM ready, event listeners added repeatedly.
- Mobile: check viewport meta, 100vh issue, overflow, touch targets.
- CSS bugs: inspect specificity, `!important` overrides, missing `box-sizing`, z-index stacking context, flex/grid min-width issues.

## React / Next.js
- State: stale closures, mutating state directly, missing keys, effect dependency arrays, infinite effect loops.
- Next: server vs client components (`"use client"`), hydration mismatch (random/date in render), env vars (`NEXT_PUBLIC_` prefix), route handler vs page.
- Data fetching: loading + error + empty states, race conditions, abort on unmount.

## Vue / Svelte / Angular
- Vue: reactivity lost on destructure, `ref` vs `reactive`, key on v-for.
- Svelte: reassign to trigger updates, store subscriptions.
- Angular: change detection, unsubscribed observables, module imports missing.

## Always
- Build passes, console has no errors/warnings, test the golden path + one error path + mobile width.
- Accessibility basics: labels, alt text, focus, contrast.
