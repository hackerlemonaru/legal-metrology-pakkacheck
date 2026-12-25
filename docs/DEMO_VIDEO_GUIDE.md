# How the PakkaCheck demo video was made

The demo video is at [`docs/demo/pakkacheck-demo.mp4`](demo/pakkacheck-demo.mp4).
It is 66 seconds, 1920×1080, 15 MB, with an AI voiceover, a music bed and
sound effects. The poster frame is [`docs/assets/video-poster.png`](assets/video-poster.png).

## What is in the video

| Time | Scene | Visual source |
|---|---|---|
| 0:00 – 0:08 | The promise and the problem: "The rules are clear. But proof is hard to keep." | Text + real Tata Salt pack photo with a real ₹10 coin |
| 0:08 – 0:12 | Brand reveal: PakkaCheck · One photo. One coin. | Text on dark grid |
| 0:12 – 0:22 | One coin, one ruler: coin measured at 27.00 mm, `scale = 27.00 / coin_px` | Real ₹10 coin cutout + real coin detection photo |
| 0:22 – 0:25 | Step 01: capture the back of the packet + coin | Real screen from the Android build + real photo thumbnail |
| 0:25 – 0:29 | Step 02: coin verified, barcode decoded | Real screen: 0.142 mm/px, GTIN 8904210456789 |
| 0:29 – 0:38 | Step 03: on-device OCR and officer review | Real screen: MRP, net quantity, manufacturer, date |
| 0:38 – 0:43 | Legal Metrology rules + ±0.30 mm guard band | Text cards + band graphic |
| 0:43 – 0:51 | Control-room dashboard, dark → light | Real dashboard v2 screenshots in a browser frame |
| 0:51 – 0:55 | Architecture: One Worker. One KV store. Zero servers to buy. | `docs/assets/architecture.png` |
| 0:55 – 1:06 | Closing: One photo. One coin. A court-ready inspection. PakkaCheck | Text + real Tata Salt pack photo with a real ₹10 coin |

Every app screen and dashboard screen in the video is real. No mock UI is used.
The pack and the coin in the video are real product photos (see Credits below).

## Credits for the real photos

- **Tata Salt 1 kg pack**: photo from OpenFoodFacts, product barcode
  `8904043901015` (CC BY-SA).
- **₹10 coin (2019, reverse)**: photo by Numislogist, Wikimedia Commons,
  `File:Indian 10 rupee coin (2019).jpg` (CC BY-SA 4.0).
- The coin was cut out from its white background and placed on the pack photo
  with a soft contact shadow, using a Python (Pillow) script. The same two
  photos are used in the README banner, poster and video.

## How it was built

1. **Real screens**: captured from the Android app on the BlueStacks emulator
   with `adb exec-out screencap -p` and from the local dashboard (Worker on
   `127.0.0.1:8788`) with headless Chrome.
2. **Real photos**: the coin and the pack photo were composed into one image
   (`docs/assets/real-packet-coin.jpg`) and the coin was also made into a
   round cutout (`docs/assets/real-10-rupee-coin.png`).
3. **Voiceover**: one AI voice (clear, energetic male) reads the script below.
   Each scene starts when its words are spoken.
4. **Music**: a technology score, mixed 20 dB under the voice, with a 2.5 s
   fade out at the end of the video.
5. **Sound effects**: soft whoosh on scene changes, deep impact on the brand
   reveal, coin, guard band and closing, a bright chime on confirmations, and a
   short click on chips and field rows.
6. **Type**: Sora (headlines), Inter (body), JetBrains Mono (labels and code).
7. **Motion**: word-by-word and letter-by-letter text reveals, sliding cards,
   a scan line over the photo, pulsing rings around the coin, a growing
   27.00 mm dimension line, a marching dashed detection ring, and staggered
   field rows.
8. **Editing**: all scenes, text, timings, effects and sound are in one video
   project. Export is H.264 + AAC MP4.
9. **Poster**: frame at 0:03 extracted with `ffmpeg`.

## The voiceover script

> Every day, field officers check packaged goods to protect consumers. The
> rules are clear. But proof is hard to keep.
>
> Meet PakkaCheck. One photo. One coin. A ten rupee coin is exactly twenty seven
> millimetres across. In one photo, the app finds the coin, measures it, and
> turns pixels into millimetres.
>
> Next, photograph the back of the packet with the coin. The app verifies the
> coin, decodes the barcode, and checks the product. Then the front. On-device
> OCR reads the MRP, net quantity, manufacturer, and date. The officer confirms
> each value.
>
> PakkaCheck applies the Legal Metrology Rules with a point three millimetre
> guard band. Every audit is sealed with SHA two fifty six, GPS, and timestamp,
> and synced to the control room dashboard. One Worker. One key value store. No
> servers to buy.
>
> One photo. One coin. A court ready inspection. PakkaCheck, by Team Outliers.

## Make a new version with your own tools

You can redo or improve the video. You do not need paid tools.

### Step 1 — Record new footage (5 minutes)

Use the Android app and the dashboard.

- **Emulator or phone**: `adb exec-out screencap -p > home.png` for screens, or
  `adb shell screenrecord /sdcard/demo.mp4` for motion (180 s max). Pull it with
  `adb pull /sdcard/demo.mp4`.
- **Dashboard**: run the Worker locally on `127.0.0.1:8788` and use OBS Studio
  (free) with a 1920×1080 display capture.
- **Real packet photo**: place a real ₹10 coin on a real packet. Keep the coin
  flat, in the same plane as the back label, and in good light. Do not use
  drawings of packets or coins.

### Step 2 — Write or improve the script

- **ChatGPT Plus**: paste the script above and ask for a 60-second version for a
  jury, or a 30-second version for social media. Ask for one idea per sentence
  and numbers that match the repository.
- Do not let AI invent data. Use only values from the app and the dashboard.

### Step 3 — Make the voiceover

- **Google AI Studio (free key)**: open AI Studio, choose **Generate speech**
  (Gemini TTS), paste the script, choose a clear voice, and download the WAV.
  Free tier is enough for a 65-second narration. Use one voice for the whole
  video.
- **ChatGPT Plus**: use Voice Mode → record the script yourself, or ask it to
  polish the script for the voice actor.

### Step 4 — Make music (optional)

- Use YouTube Audio Library or Pixabay Music (free, no attribution needed) for a
  modern technology score. Keep the music 15–20 dB below the voice and fade it
  out at the end.

### Step 5 — Edit

- **CapCut** (free, Windows/Android/iOS) or **DaVinci Resolve** (free):
  - 1920×1080, 30 fps.
  - Put the phone screens on the left and the text on the right.
  - Use short fades (0.3 s) for every scene.
  - Keep each sentence on its own card.
  - Add one whoosh per scene change and one click per row that lands.
  - Keep the guard band value (±0.30 mm) and coin size (27.00 mm) in a big,
    high-contrast card.
- Export **H.264 MP4**, 1080p, 10–15 Mbps.

### Step 6 — Put it in the repository

1. Replace `docs/demo/pakkacheck-demo.mp4`.
2. Make a new poster:
   `ffmpeg -i docs/demo/pakkacheck-demo.mp4 -ss 3 -frames:v 1 docs/assets/video-poster.png`
3. Commit and push. GitHub plays the MP4 when someone opens the link.

## Notes

- The AI Studio free key is enough for TTS. Veo video models need a paid plan
  and are not needed for this video.
- Keep the total video under 50 MB. The current file is 15 MB.
- Keep all numbers in the video equal to the numbers in the repository.
