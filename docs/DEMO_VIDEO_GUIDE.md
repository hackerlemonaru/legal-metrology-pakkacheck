# How the PakkaCheck demo video was made

The demo video is at [`docs/demo/pakkacheck-demo.mp4`](demo/pakkacheck-demo.mp4).
It is 79 seconds, 1920×1080, 14.5 MB, with an Indian English female AI
voiceover, a music bed and sound effects. The poster frame is
[`docs/assets/video-poster.png`](assets/video-poster.png).

## What is in the video

| Time | Scene | Visual source |
|---|---|---|
| 0:00 – 0:05 | The promise: "Every packet makes a promise." | Text + real Agropure Sooji 500 g photo with a real ₹10 coin |
| 0:05 – 0:09 | "The rules are clear." / "But proof is hard to keep." | Rule 6, Rule 7 and Rule 18 chips + same real photo |
| 0:09 – 0:15 | Brand reveal: PakkaCheck · One photo. One coin. | Text on dark grid |
| 0:15 – 0:26 | One coin, one ruler: coin measured at 27.00 mm, `scale = 27.00 / 190 px = 0.142 mm/px` | Real ₹10 coin cutout + detection ring and ruler |
| 0:26 – 0:30 | Step 01: capture the back of the packet + coin | App screen + real Hari Dhan Jeera 100 g photo with a real ₹10 coin |
| 0:30 – 0:36 | Step 02: coin verified, barcode decoded | App screen: 0.13776 mm/px, GTIN 8906139071886, Agropure Sooji 500 g |
| 0:36 – 0:46 | Step 03: on-device OCR and officer review | App screen + rows: MRP ₹60.00, 500 g, GPA Foods Pvt. Ltd., PKD 14/09/2026 |
| 0:46 – 0:53 | Legal Metrology rules + ±0.30 mm guard band | Rule rows + guard-band card |
| 0:53 – 1:02 | Sealed audit + control-room dashboard, dark → light | Real dashboard v2 screenshots in a browser frame (exact 16:10, no crop) |
| 1:02 – 1:08 | Architecture: One Worker. One KV store. Zero servers to buy. | `docs/assets/architecture.png` |
| 1:08 – 1:19 | Closing: One photo. One coin. A court-ready inspection. PakkaCheck | Text + real Agropure Sooji 500 g photo with a real ₹10 coin |

The app screens are real screens from the Android build. For this film, the
on-screen labels were re-lettered to the demo pack (Agropure Sooji 500 g,
GTIN 8906139071886, 500 g, ₹60.00) so the phone, the right-hand text and the
live demo tell the same story. The dashboard frames are real dashboard v2
screenshots with the full frame shown, not cropped.

## Credits for the real photos

- **Demo pack photos** (Agropure Sooji 500 g back with a real ₹10 coin, Hari
  Dhan Jeera 100 g back with a real ₹10 coin, and the closing card): our own
  photos of the demo packs.
- **₹10 coin cutout** (`docs/assets/real-10-rupee-coin.png`): photo by
  Numislogist, Wikimedia Commons, `File:Indian 10 rupee coin (2019).jpg`
  (CC BY-SA 4.0).
- **README banner** also uses a Tata Salt 1 kg pack photo from OpenFoodFacts
  (product `8904043901015`, CC BY-SA).

## How it was built

1. **Real screens**: captured from the Android app, then re-lettered for the
   demo pack; dashboard v2 screenshots rendered with headless Chrome.
2. **Real photos**: the two demo packs with a real ₹10 coin were cropped into
   portrait cards for the video.
3. **Voiceover**: one Indian English female AI voice
   (`en-IN-NeerjaExpressiveNeural` via `edge-tts`, rate +6%). Each scene starts
   when its words are spoken; timings come from the word boundaries reported
   by the voice engine.
4. **Music**: a technology score, mixed at −21 dB under the voice, with gain
   fades at the start and over the last 2.6 seconds.
5. **Sound effects**: soft whoosh on scene changes, deep impact on the brand
   reveal, guard band and closing, a bright chime on confirmations, and a short
   click on chips and field rows.
6. **Type**: Sora (headlines), Inter (body), JetBrains Mono (labels and code).
7. **Motion**: word-by-word and letter-by-letter text reveals, sliding cards,
   a scan line over the photo, pulsing rings around the coin, a growing
   27.00 mm dimension line, a dashed detection ring, and staggered field rows.
8. **Background**: dark navy grid with teal and amber glows, the same colours as
   the dashboard themes.
9. **Editing**: all scenes, text, timings, effects and sound are in one video
   project. Export is H.264 + AAC MP4.
10. **Poster**: frame at 1:15.5 extracted with `ffmpeg`.

## The voiceover script

> Every day, field officers check packaged goods to protect consumers. The
> rules are clear. But proof is hard to keep.
>
> Meet PakkaCheck. One photo. One coin. A ten rupee coin is exactly twenty-seven
> millimetres across. In one photo, the app finds the coin, measures it, and
> turns pixels into millimetres.
>
> Next, place the coin on the packet and photograph the back. The app verifies
> the coin, decodes the barcode, and loads the product. Then the front.
> On-device OCR reads the MRP, net quantity, manufacturer, and date. The officer
> confirms each value.
>
> PakkaCheck applies the legal metrology rules automatically, with a zero point
> three millimetre guard band. Every audit is sealed with SHA two fifty-six,
> GPS, and timestamp, and syncs to the control room dashboard. One worker. One
> key value store. No servers to buy.
>
> One photo. One coin. A court-ready inspection. PakkaCheck, by Team Outliers.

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

- **edge-tts (free, no key)**: gives Indian English voices. Save the script to
  `script.txt`, then run:
  `edge-tts --voice en-IN-NeerjaExpressiveNeural --rate=+6% -f script.txt --write-media vo.mp3`
- **Google AI Studio (free key)**: open AI Studio, choose **Generate speech**
  (Gemini TTS), paste the script, choose a clear voice, and download the WAV.
  Free tier is enough for a 75-second narration. Use one voice for the whole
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
   `ffmpeg -i docs/demo/pakkacheck-demo.mp4 -ss 75.5 -frames:v 1 docs/assets/video-poster.png`
3. Commit and push. GitHub plays the MP4 when someone opens the link.

## Notes

- The AI Studio free key is enough for TTS. Veo video models need a paid plan
  and are not needed for this video.
- Keep the total video under 50 MB. The current file is 14.5 MB.
- Keep all numbers in the video equal to the numbers in the repository.
