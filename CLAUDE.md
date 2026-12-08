# Jonjan95/Jonjan95: GitHub profile README

This repo is Jonathan's GitHub profile. `README.md` is what shows at https://github.com/Jonjan95, and
`assets/` holds the images it uses (banner and project cards). The plan and build order are in `docs/PLAN.md`.

## Style
Same look as jonathanjansson.dev, the "Night launch" direction: dark, cinematic, centred hero, project cards in
deep colours. Colours, fonts (Geist, Geist Mono) and wording come from the site repo
`C:\Users\Jonis\Documents\Dev\jonathanjansson-dev` (read only, never edit it from here). Rejected styles, don't
propose them again: helix, logbook, pipeline rail, calm editorial.

GitHub strips CSS and JS from READMEs, so all design lives in committed images (SVG or PNG). Text in an SVG
shown through `<img>` can't load web fonts, so images with text are committed as PNG (or SVG with text as paths).

The images are made by `sh assets/src/build.sh` (needs Microsoft Edge and ffmpeg) from the HTML in `assets/src/`,
with Geist from `assets/src/fonts/` (OFL). The banner PNG has transparent rounded corners. GIF has no soft alpha, so
the cards' corners are filled with GitHub's dark page colour (`#0d1117`); in light theme they read as square tiles.
Don't use `#gh-dark-mode-only` / `#gh-light-mode-only`: GitHub showed both images (checked live, 8 Dec 2026), and
a `<picture>` inside a link gets its image moved out of the link.
`_preview/` is a local, git-excluded preview and never committed.

## Checking
No tests. Check a change by previewing the rendered README (GitHub-flavoured markdown, dark and light theme,
desktop and phone width) before asking Jonathan to approve it.

## Rules
- No secrets and no personal data in committed files: no phone number, no home address, no hotmail address,
  nothing from JobAgent's `private/` folder. Describe JobAgent and the Hub without private data.
- The only contact address is `hello@jonathanjansson.dev`.
- Keep it short: Jumps and jonathanjansson-dev are his only pins, so the README is not a list of every repo.
- Commit and push only when Jonathan says so. Commits carry no Claude attribution and no `Co-Authored-By` line.
- Pushing to `main` publishes the profile live.
