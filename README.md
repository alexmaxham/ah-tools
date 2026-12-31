# AH Tools

Browser tools for Android Headlines. They run on phones, tablets and computers, and images never leave the device.

- [Image Studio](image-studio/): featured images in every size with auto crop around people and phones, screenshot frames, photo comparisons, spec cards, review score cards and deal graphics.
- [Deal Helper](deal-helper/): cleans product links, adds the Amazon affiliate tag, and drafts headlines, a social post and the article intro. Opens the deal image in Image Studio with the details filled in.
- [Embargo Clock](embargo/): embargo and launch times across time zones, with live countdowns, calendar files and share links.
- [Category & Tag Links](links/): every Android Headlines category, plus tags with 20 or more articles, from A to Z. `links/terms.json` is the saved list; the page loads the current one from the site when it opens.
- [Article Finder](articles/): see if AH already covered a story, and get links for your draft.
- [Spec Library](specs/): save a phone’s specs once, then use them in tables and Specs cards.
- [Leak Tracker](leaks/): every leak on upcoming phones, with its source, status and AH article, plus an expected specs table. It reads the Leaks tab of the Spec Library sheet.
- [Title Generator](titles/): paste a draft and get 5 to 10 titles written for Google Discover. It runs on claude.ai with each person’s own Claude account; `titles/index.html` is its source.
- [Converter](convert/): turn foreign prices and metric sizes into article-ready text.

To try a tool locally, run `python3 -m http.server 8790` in this folder and open http://localhost:8790/.

## Mac app

`mac-app/` builds **AH Image Studio.app**, a small native window around the live Image Studio site, for keeping in the Dock. It saves files to Downloads, and when you're offline it opens the last copy it loaded. To rebuild and reinstall it (needs the Xcode command line tools):

```
./mac-app/build.sh --install
```
