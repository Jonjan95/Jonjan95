# Plan: profile README, Night launch style

## Goal
Make github.com/Jonjan95 look like jonathanjansson.dev: up to date, designed, and short. A visitor should see in
a few seconds who Jonathan is, what he's building now, and the two pinned projects. No internship wording:
no LIA badge or dates (Jonathan, 8 Dec: the LIA will soon happen). He does seek a job, so a short "Open to junior
developer roles" badge is fine.

## What goes in (top to bottom)
1. **Banner** (`assets/banner.png`, 2x): near-black `#07080a` with the site's blue top glow, centred.
   An "Open to junior developer roles" badge (green dot, like the site's), the site hero line, and
   "Jonathan Jansson / Systems developer / Malmö, Sweden / Java · Spring · testing". No LIA badge or dates.
2. **Intro**, two or three lines: junior systems developer in Malmö; Java/Spring, testing, agentic development
   (works with Claude Code daily, inside guardrails). Nothing about the LIA or where it will be.
3. **Now building**: JobAgent (fetches job ads each morning, scores them against his profile with AI, emails the
   best matches) and the Hub (his setup for running many projects with Claude Code sessions: shared rules,
   skills, hand-overs). One line each, no private data.
4. **Featured**: two cards side by side, each an image linking to its repo.
   - **Jumps**: teal/green card (the site's `.art-jumps` gradient) with the jump duel as an animated GIF made
     from the site's `jumps-duel.mp4` (ffmpeg, small: about 600 px wide, a few seconds, under ~3 MB).
     Leaderboard, jump duels, syncs between players with no server.
   - **jonathanjansson-dev**: deep blue card with a screenshot of the site's hero. Astro, static, tested
     with Playwright and axe.
5. **Links** as a quiet row: jonathanjansson.dev · LinkedIn (linkedin.com/in/jonjan123) · CurseForge (Jumps) ·
   hello@jonathanjansson.dev.

Gone: the old focus list, AI-Powered-Test-Engineer and CortexGrid sections, and the hotmail address.

## Build order
1. `CLAUDE.md` and this plan. **Stop for Jonathan's OK.**
2. Banner: author it as HTML with the site's tokens and Geist, render to PNG with a headless browser, commit
   the PNG and its source (`assets/src/`).
3. Cards: the Jumps duel GIF and the site card, same pipeline.
4. `README.md` with the layout above.
5. Preview the rendered README (GitHub markdown, dark and light, phone width) and show it to Jonathan.
   **Stop for his OK.**
6. Commit (no Claude attribution) and push to `main` on his word.
