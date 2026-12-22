# GPS and video on one timeline

Playback time is a whole number of microseconds from the start of the trip. Pauses take no time in it.

**Recording.** Each clip stores the host-clock and UTC time of its first video frame. A GPS fix is placed by the time it was *measured*, not when it arrived: `local = fix time − clip start time`.

**Clips.** A clip covers its start up to, but not including, its end. Long recordings roll over to a new clip every 60 seconds. Clips recorded without a break share a continuity number and position is continuous across them. A pause starts a new number and is never bridged.

**Position at a moment.**

| Situation | Result |
|---|---|
| Fixes on both sides, at most 3 s apart | Interpolated |
| Only one fix within 1 s | That fix, marked as nearest |
| Longer gap | No position. The marker disappears and the screen says so. |
| Accuracy worse than 30 m, or an implied speed over 100 m/s | Fix not used, but kept in the database |

The route line is also broken at gaps, in the app and in exports.

**Both directions.** Video time, slider, map tap and list tap all call `ReplayCoordinator.seek`. It publishes one snapshot that every part draws. A late answer from an older seek is ignored. When a route passes the same place twice, a tap prefers the visit nearest to the current time.

**Boxes.** A box comes from the analysed frame at that time. Between two analysed frames at most 0.2 s apart it may be interpolated and is marked as estimated.

**What a position means.** It is where the phone was, not where the object is. Only a position that a person set is shown as the object's own.
