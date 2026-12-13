Latest bazomba build for iPhone 11 and newer (iOS 17+).

This release contains only the app. No game data is included — bring the
files from your own legally purchased Steam copy and follow the guide in
the README.

## Fixed lately

- First launch now rebuilds a broken/incomplete cache by itself, so nobody
  has to delete the app or the data files and start over by hand.
- The huge old pipeline archive no longer loads before the first frame,
  which was a cause of the black screen and memory kill on some phones.
- Shader building resumes by itself if it is interrupted, finishes in the
  same launch, and shows live progress. It is never skipped.
- File detection fixed: the app no longer asks for files that do not exist
  in a correct installation.
- New D-pad at the top of the screen: four small arrows in one circle,
  white/grey and see-through, move it like a stick, hold a direction for
  the long press. The original on-screen prompt picture is back.
- Detailed storage log at startup, so installs that grew too big can be
  diagnosed from the log.
- Logs now say more: build name, memory peak, whether a frame was drawn,
  and the cause when iOS kills the app.

## Still known

- Some installs can still hit a black screen — send the logs from that
  launch in an issue instead of deleting files.
- White strings beside cars/headlights/lamps/TVs, Campaign frame-rate
  drops, missing death-screen quote in some places, mystery box light
  flicker, and online play not working yet.

Install over the old app and do not delete anything first. On first launch,
let the building finish — it may look stuck but it is not.
