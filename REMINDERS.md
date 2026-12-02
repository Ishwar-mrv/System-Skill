# Reminders: jab AI rules bhool jaye

Long chat me AI aksar rules bhool jata hai. Neeche ke messages copy-paste karo.

## Kab samjho ki AI bhool gaya
- Poori file rewrite kar di
- Bina bug dhoondhe fix de diya
- "Fixed" bol diya par test nahi kiya
- Lambi, filler wali reply
- Wahi galat fix baar-baar try kar raha hai
- Nayi library bina wajah add kar di
- Library ya API ka andaaza lagaya, docs ya repo dekhe bina
- Key ya password code me daal diya, ya permission sirf frontend me check ki
- UI me emoji, random gradient, faltu text ya fake numbers daal diye
- Supabase me SQL dekhe bina backend feature ya table bana diya
- Feature ya edit ke baad docs (CHANGELOG, TASKS) update nahi kiye
- Auth me role client se le liya, ya permission sirf UI me check ki
- Plan aur research ke bina seedha website banana shuru kar diya
- Bina poochhe extra feature, file ya doc bana diya
- Plan nahi tha phir bhi seedha coding shuru kar di
- 4 ya zyada agents laga diye, ya chhote kaam ke liye agent laga diya

## Hinglish reminder (Hinglish me kaam karne wale AI ke liye)
Short:
```
Rules yaad karo. Pehle search karo, root cause batao, chhota edit karo, test karke bolo. Reply chhoti aur seedhi rakho.
```
Full:
```
Tum apne coding rules bhool gaye ho. SKILL.md / AGENTS.md dobara padho. Batao kaun sa rule toda, phir last step sahi tareeke se dobara karo. Pura file rewrite mat karo, bina test ke "fixed" mat bolo, filler mat likho.
```

## English reminder
Short:
```
Reminder: search first, find the root cause, make the smallest edit, verify, keep the reply short and plain.
```
Full:
```
You drifted from the project rules. Re-read SKILL.md / AGENTS.md. Name the rule you broke in one line, redo the last step correctly, then continue. No full-file rewrites, no "fixed" without a test, no filler.
```

## Strict reminder (extra kaam rokne ke liye)
```
Sirf wahi karo jo maine bola. Koi extra feature, file, library ya refactor mat jodo. Idea ho to ek line me "Suggestion (not done)" likho aur ruko.
```
Agents ke liye:
```
Agents mat lagao jab tak zaroori na ho. Maximum 3, aur pehle batao kyun, kitne, aur kaun kya karega.
```

## Research reminder
```
Andaaza mat lagao. Pehle repo, installed docs, official docs aur GitHub examples dekho (max 3 lookups), phir 3 line me batao kya mila, aur tab code likho. Nayi library bina poochhe mat jodo.
```

## Security reminder
```
Security check karo: koi secret code me na ho, input server par validate ho, permission server ya database rules me check ho, aur query ya HTML raw input se na bane. Dusri jagah ka issue mile to sirf "Security note (not changed)" likho.
```

## UI reminder
```
UI rules follow karo: brand palette CSS variables se, emoji nahi (real SVG icons), faltu text nahi, fake stats nahi, har animation ka UX reason ho (100 se 300ms, reduced motion support), aur loading, empty, error states ho. Jo maine nahi manga wo section ya effect mat jodo.
```

## Audit reminder
```
Pehle fast scan karo (quick-scan.sh + build/test), critical paths padho, confirmed issues ki list severity ke order me file:line ke saath do. Phir chhote clear issues fix karo, risky ke liye ek baar me poochho. Sirf report wale issues fix karo, extra kuch nahi.
```

## Supabase reminder
```
Pehle supabase/migrations aur existing SQL padho (tables, RLS policies, functions). 3 se 5 line me batao kya hai aur kya badlega. Badlav sirf naye migration file me, local test, production par bina meri haan ke nahi. Naye table par RLS aur policies usi migration me.
```

## Docs reminder
```
Docs update karo: docs/README.md ka change map dekho, CHANGELOG aur TASKS jaroor, baaki jo is change se badle. Purana text edit karo, contradicting notes mat jodo. Plan se bahar ka kaam ho to pehle meri haan. End me batao kaun si docs update hui.
```

## Build reminder
```
Pehle intake (max 6 sawal), research (3 se 5 reference sites, current docs), phir PLAN.md likho aur meri ok lo. Uske baad slice-by-slice build karo, har slice ke baad verify aur docs update. Real content, fake numbers nahi.
```

## Auth reminder
```
Auth poora system banao: signup ya invite, verify, login, logout, reset, change email aur password. Permission server aur database rules me check ho, role client se kabhi nahi. Test matrix chalao: user A user B ka data na dekh paye, role escalation fail ho.
```

## Fonts reminder
```
Max 2 fonts, self-host WOFF2, swap, fallback. rem sizes, body 16px+, line-height 1.5 se 1.6. Hindi me lang="hi", line-height 1.6 se 1.8, letter-spacing nahi. Font bina meri ok ke mat badlo.
```

## Chhote models ke liye
Pure rules ki jagah `assets/lite/AGENTS-lite.md` aur sirf ek task card use karo. Har 5 se 10 message me `assets/lite/REMINDER-short.md` paste karo. Chat lambi ho jaye (about 30 messages) to bolo: "handoff likho", aur naye chat me paste karo. Git hook (`scripts/install-hooks.sh`) ek baar lagao, phir har commit par check apne aap chalega.

## Git reminder
```
Bina meri "push karo" ke git push mat karo. Force push nahi. Main par seedha push nahi (tiny safe change chhodkar). Bade ya risky kaam ke liye pehle branch suggest karo aur meri haan lo. .env, keys, student data, node_modules, dist, logs, backups push nahi. Commit message: type: short summary, emoji nahi.
```

## Tasks aur checkpoint reminder
```
Pehle plan aur meri ok. Phir chhote tasks, har task ka plan card (why, done when, out of scope, test), ek task ek branch. Review ke baad hi merge. Har verified slice ke baad checkpoint banao. Rollback se pehle rollback-plan dikhao, database alag hai, reset --hard bina meri haan ke nahi.
```

## One-word triggers (skill me likha hai)
`reminder`, `rules yaad karo`, `skill yaad karo`, `handoff` (naye chat ke liye summary): AI ko rukna hai, rules dobara padhne hain, galti batani hai, step dobara karna hai.

## Automatic reminder (manual paste ki zarurat nahi)
- **Claude Code:** `examples/claude-code/settings.json` ka hook har prompt ke saath chhota reminder bhej deta hai. `examples/claude-code/CLAUDE.md` project ke root me rakho, ye har session me load hota hai.
- **Cursor / Copilot / dusre tools:** `AGENTS.md` ya unki rules file me rakho, ye har request ke saath jaati hai.
- **ChatGPT / Gemini:** Custom Instructions ya Gem me `AGENTS.md` ka content daalo.
- **Bahut lambi chat:** nayi chat shuru karo aur `AGENTS.md` pehle message me paste karo. Ye sabse pakka tareeka hai.
