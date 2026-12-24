<div align="center">

<img src="assets/images/play-store-512.png" alt="Memora app icon" width="120">

# Memora

Turn your photos into an animated video with music, right on your phone.

Android and iOS · Uzbek, Russian, English

</div>

A birthday, a trip or a family evening often leaves a pile of photos that nobody opens again. Memora is for people who want to turn them into a short video to keep or send, without learning a video editor.

## How it works

1. Choose 2 to 30 photos and drag them into order.
2. Pick animations and style the photos with filters, frames, text and icons.
3. Add music, or keep the video silent.
4. Preview it, make an MP4, and find it in your gallery, ready to share.

## Features

Animations, filters, brightness and frames can be set for all photos at once or for a single one.

**Animations**

- Calm: Smooth, Zoom, Blur, Light, Circle, Heart, Star, Polaroid (cards falling into a pile).
- Lively: Pendulum, Cube, Flip, Slide, Clock, Spin, Whip, Glitch.

**Filters and brightness**

- Bright, Dark, Warm, Cool, Vivid, Soft, Retro, Mono, Noir and Sepia, or the original colours.
- A brightness slider on top of any filter.

**Frames**

- Player (the photo becomes the cover of a song in a music player), Hearts, Wood, Gold, White, Flowers, Confetti, Film and Neon.

**Text and icons**

- Text in four fonts (Plain, Classic, Festive, Handwriting) and a choice of colours.
- Emoji icons for birthdays, love, travel and more.
- Move, resize and turn them on the photo.

**Music**

- A file from your phone or a track from the online list.
- Music shorter than the video repeats and fades out at the end.

**My videos**

- Finished videos stay in the app, where you can play, share or delete them.

## Privacy

Photos are processed on the phone and are not uploaded. There is no account, no ads and no analytics. The internet is used for online music and for checking the connection.

## Under the hood

- **Native encoding.** Video is encoded by Media3 on Android and AVFoundation on iOS through `pro_video_editor`, with no FFmpeg.
- **The preview matches the export.** Both follow one timeline, and frames, the pendulum and the reveal shapes are drawn by the same code.
- **Flat memory use for masked animations.** Pendulum, Heart and Star each use one masked image layer that holds one picture at a time, however many photos there are.
- **Online music in two ways.** The preview streams a track; the export downloads it first, because the encoder reads files only.
- **Built for a patchy connection.** With music from the phone, or none, a video needs no internet. A download or music list that failed is retried when the connection returns.
- **No database.** The video files are the list: each file name holds its creation time and length.
- **Layered code.** Clean Architecture with MVVM; view models depend on repository interfaces.

| Area | Technology |
| --- | --- |
| App | Flutter, Dart |
| State | Riverpod 3, without code generation |
| Video encoding | `pro_video_editor` |
| Audio playback | `just_audio` |
| Online music | A catalog file and songs on Cloudflare R2 |

## Planned

These are **not in the app yet**:

- Birthday posters for Telegram and Instagram.
- AI features.

---

Proprietary software, see [LICENSE.md](LICENSE.md). Also: [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md).
