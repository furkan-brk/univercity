---
name: Package Comparison UniApp vs Nallagram
description: Side-by-side pubspec.yaml comparison — what UniApp has that Nallagram lacks and vice versa
type: project
---

## Package Inventory

**Why:** Knowing available packages prevents importing non-existent deps.
**How to apply:** Before using a package, verify it's in UniApp's pubspec.yaml. If only in Nallagram, add it to UniApp first.

### IN BOTH
- get ^4.6.6
- dio ^5.4.3
- flutter_secure_storage ^9.2.2
- hive ^2.2.3 + hive_flutter ^1.1.0
- cached_network_image ^3.3.1
- curved_navigation_bar ^1.0.4 (in UniApp pubspec but NOT used in nav.dart yet)
- dropdown_button2 ^2.3.9
- emoji_picker_flutter ^2.1.1
- file_picker ^8.0.5
- flutter_svg ^2.0.10+1
- font_awesome_flutter ^10.7.0
- image_picker ^1.2.1
- like_button ^2.0.2
- modal_progress_hud_nsn ^0.5.1
- story_view ^0.16.5
- web_socket_channel ^3.0.1
- timeago ^3.6.1

### ONLY IN UNIAPP (not in Nallagram)
- pinput ^5.0.0 (OTP pin input)
- url_launcher ^6.3.0
- path_provider ^2.1.5
- uuid ^4.4.0
- equatable ^2.0.8

### ONLY IN NALLAGRAM (not in UniApp)
- (none — UniApp is a superset of Nallagram's packages)

### FONTS
- Nallagram has: Pacifico, SourceSansPro, Billabong, Metropolis — all declared in pubspec with asset paths
- UniApp has: NO fonts declared in pubspec.yaml yet (images/ and fonts/ dirs not declared as assets either)
- IMPORTANT: UniApp's nav.dart and home_screen.dart use fontFamily: 'Metropolis' in TextStyle — this will silently fail until fonts are added to UniApp's pubspec.yaml

### ASSETS
- Nallagram declares: images/ directory
- UniApp: NO assets declared — all asset references will fail
