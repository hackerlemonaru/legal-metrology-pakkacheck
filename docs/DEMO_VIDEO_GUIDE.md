# How the PakkaCheck demo video was made

The demo video is at [`docs/demo/pakkacheck-demo.mp4`](demo/pakkacheck-demo.mp4).
It is 75 seconds, 1920×1080, 11 MB, with an AI voiceover and a music bed.
The poster frame is [`docs/assets/video-poster.png`](assets/video-poster.png).

## What is in the video

| Time | Scene | Visual source |
|---|---|---|
| 0:00 – 0:10 | Title and the problem | Text on dark background |
| 0:10 – 0:28 | One coin, one ruler: `scale = 27.00 / coin_px` | Real CV output photo (`cv/test_results/real_inference_annotated.jpg`) |
| 0:28 – 0:32 | App step 1: capture the back of the packet + coin | Real screen from the Android build |
| 0:32 – 0:36 | App step 2: coin verified, barcode decoded | Real screen: 0.1420 mm/px, barcode 8904210456789 |
| 0:36 – 0:47 | App step 3: OCR and officer review | Real screen: MRP, net quantity, manufacturer |
| 0:47 – 0:54 | Rules applied automatically, ±0.30 mm guard band | Text cards |
| 0:54 – 1:02 | Control-room dashboard, dark and light | Real dashboard v2 screenshots |
| 1:02 – 1:06 | Three-zone architecture | `docs/assets/architecture.png` |
| 1:06 – 1:15 | Closing card and repository link | Text on dark background |

Every app screen and dashboard screen in the video is real. No mock UI is used.

## How it was built

1. **Real screens**: captured from the Android app on the BlueStacks emulator
   with `adb exec-out screencap -p` and from the local dashboard (Worker on
   `127.0.0.1:8788`) with headless Chrome.
2. **Voiceover**: one AI voice reads the script below (73.7 s, clear British
   female voice). Each scene starts when its words are spoken.
3. **Music**: a calm technology ambient track, mixed 20 dB under the voice,
   with a 3 s fade out.
4. **Editing**: all scenes, text, timings and transitions are in one video
   project. Export is H.264 + AAC MP4.
5. **Poster**: frame at 0:03 extracted with `ffmpeg`.

## The voiceover script

> Every day, field officers check packaged goods to protect consumers. The rules
> are clear. The declarations are small. And proof is hard to keep.
>
> PakkaCheck changes that with one simple idea: use a ten rupee coin as a ruler.
> The coin is exactly twenty seven millimetres wide. In one photo, the app finds
> the coin, measures it in pixels, and turns every measurement into millimetres.
>
> The officer photographs the back of the packet with the coin. The app verifies
> the coin, decodes the barcode, and checks the product. Then the front of the
> packet. On-device OCR reads the MRP, net quantity, manufacturer and date. The
> officer confirms each value.
>
> PakkaCheck applies the Legal Metrology Rules with a zero point three
> millimetre guard band. Every audit is sealed with SHA-256, GPS and a timestamp,
> and synced to a control room dashboard. One Worker, one key value store. No
> servers to buy.
>
> One photo. One coin. A court ready inspection. This is PakkaCheck, by Team
> Outliers.

## Make a new version with your own tools

You can redo or improve the video. You do not need paid tools.

### Step 1 — Record new footage (5 minutes)

Use the Android app and the dashboard.

- **Emulator or phone**: `adb exec-out screencap -p > home.png` for screens, or
  `adb shell screenrecord /sdcard/demo.mp4` for motion (180 s max). Pull it with
  `adb pull /sdcard/demo.mp4`.
- **Dashboard**: run the Worker locally on `127.0.0.1:8788` and use OBS Studio
  (free) with a 1920×1080 display capture.
- **Real packet photo**: use `cv/test_images/tata_salt_coin_valid_ean_test.jpg`
  so the demo shows a valid coin and barcode.

### Step 2 — Write or improve the script

- **ChatGPT Plus**: paste the script above and ask for a 60-second version for a
  jury, or a 30-second version for social media. Ask for one idea per sentence
  and numbers that match the repository.
- Do not let AI invent data. Use only values from the app and the dashboard.

### Step 3 — Make the voiceover

- **Google AI Studio (free key)**: open AI Studio, choose **Generate speech**
  (Gemini TTS), paste the script, choose a clear voice, and download the WAV.
  Free tier is enough for a 75-second narration. Use one voice for the whole
  video.
- **ChatGPT Plus**: use Voice Mode -> record the script yourself, or ask it to
  polish the script for the voice actor.

### Step 4 — Make music (optional)

- Use YouTube Audio Library or Pixabay Music (free, no attribution needed) for a
  calm technology track. Keep the music 15–20 dB below the voice and fade it out
  at the end.

### Step 5 — Edit

- **CapCut** (free, Windows/Android/iOS) or **DaVinci Resolve** (free):
  - 1920×1080, 30 fps.
  - Put the phone screens on the left and the text on the right.
  - Use short fades (0.3 s) for every scene.
  - Keep each sentence on its own card.
  - Burn no captions if you upload captions separately; the voiceover is clear.
- Export **H.264 MP4**, 1080p, 10–15 Mbps.

### Step 6 — Put it in the repository

1. Replace `docs/demo/pakkacheck-demo.mp4`.
2. Make a new poster:
   `ffmpeg -i docs/demo/pakkacheck-demo.mp4 -ss 3 -frames:v 1 docs/assets/video-poster.png`
3. Commit and push. GitHub plays the MP4 when someone opens the link.

## Notes

- The AI Studio free key is enough for TTS. Veo video models need a paid plan
  and are not needed for this video.
- Keep the total video under 50 MB. The current file is 11 MB.
- Keep all numbers in the video equal to the numbers in the repository.
