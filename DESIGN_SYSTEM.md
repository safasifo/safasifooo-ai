# Design system

The two reference images decide how the app looks. The Dubai trip replay image wins for recording and replay.

| Token | Value | Use |
|---|---|---|
| Navy | `#081420` | Background |
| Raised | `#122438` | Cards and controls |
| Teal | `#40E2CA` | Actions, boxes, selected items |
| Amber | `#F4B860` | Sample labels, warnings, heat |
| White | `#FFFFFF` | Main text |
| Red | recording only | Record and stop |

- **Type:** Figtree for the interface, Whisper for the signature "Bt Frariho". Both are bundled.
- **Code:** colours and text styles in `lib/app/theme.dart`, shared controls in `lib/widgets/components.dart`, logo in `lib/widgets/brand.dart`.
- **Recording** shows no map, as in the reference.
- **Replay** order: video, scrubber, map, objects in this frame, speed. In landscape, video and map sit side by side.
- **Text** scales to at least 2× without overflow. Controls have spoken labels.
- **Icons and launch image** are drawn from the logo code: `flutter test tool/render_icons_test.dart`.

The reference screenshots are not used as app assets.
