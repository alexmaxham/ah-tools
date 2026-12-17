# AH Tools

Browser tools for Android Headlines. They run on phones, tablets and computers, and images never leave the device.

- [Image Studio](image-studio/): featured images, resizing and watermarks, screenshot frames, photo comparisons, spec cards and deal graphics.

To try a tool locally, run `python3 -m http.server 8790` in this folder and open http://localhost:8790/.

## Mac app

`mac-app/` builds **AH Image Studio.app**, a small native window around the live Image Studio site, for keeping in the Dock. It saves files to Downloads, and when you're offline it opens the last copy it loaded. To rebuild and reinstall it (needs the Xcode command line tools):

```
./mac-app/build.sh --install
```
