# Fony | Project Zero: Street Signal
A standalone, verified character and motion benchmark. Nothing here changes the live game.

## Use it
- **Fony-Placket.blend:** editable 21-bone skinned character, 60 fps keyframes, separate board. Play frame 1 through 76.
- **Godot-Preview/assets/Fony-Placket.glb:** self-contained, metre-scale asset with a 1.25-second kickflip. One animation groups the character and independent deck tracks. Face color and normal, cloth palette and board materials are embedded.
- **Godot-Preview/project.godot:** open with Godot 4.7.2 and press F5. Space repeats the line. V changes the camera. The test carriage is 4.3 m/s and intended for 1× review. The existing Project Zero controller is not bundled or changed.

## Street Signal
Fony keeps the approved lean build and face. The headset, headband, microphone and cable are removed. His single-eye original skate display mounts on the temple, with a thin green optical surface and restrained route marks. The short half-open saffron shell removes the deep bib-shaped opening, simplifies the pockets, and replaces the chunky badge with a small printed mark.

The jacket collar grows out from the same neck seam into a taller, canted stand at the back and softer open lapels at the front. A shallow front scoop on the rib knit keeps it from reading as a choker. The shoulder, face, eyewear and trick timing have not been changed.

The closed main zipper now splits into two tapes that use the jacket opening's actual geometry. Each tape ends at the same position and bone weights as its collar root. The pocket zips use a mirrored angle and matching trim. The scouter, face, and movement are retained.

## Two outputs, one character
The path-traced Blender portrait was rendered from the same character model that supplied the independently exported animated GLB. The hero scene adds the pose and sets lighting, depth of field and scanned cloth detail; Godot uses baked game materials. The Godot clip is a fixed-step capture from the tracking camera at actual game timing. The asset uses the 1.25-second baked kickflip and pre-landing contact. Contact checks re-imported the rig and animated board in Godot, including inversion and both shoes reconnecting. The model is standalone and the live game was not changed.

The review folder contains the editable Blender animation asset, GLB, tested playable Godot scene and verification data. The optional hero scene is the posed portrait stage, not the source for editing the kickflip. Do not add a second physics vertical trajectory to the baked clip without retargeting.

## Credits
MakeHuman community core basemesh and male morph (CC0): https://www.makehumancommunity.org/about/license.html . Ginger skin: Margaret Toigo; head normal detail adapted from Mindfront's Aksel material (both CC0): https://static.makehumancommunity.org/assets/assetpacks/skins02.html . Only processed head textures are embedded here. Asphalt 012 and Concrete 034 textures: ambientCG (CC0): https://docs.ambientcg.com/license/ . Board wheel and truck geometry: authored in Sculta. Character adaptation, hair, garment fitting, rig, pose animation and Blender still: made here in Blender. Godot for the moving proof. No UniRig inference.

Cinematic textile: [Fabric 086](https://ambientcg.com/view?id=Fabric086) photometric scan, [ambientCG CC0](https://docs.ambientcg.com/license/). Path-traced portrait cleaned with [Open Image Denoise](https://github.com/RenderKit/oidn).

## Re-run the rig check
From this folder with Godot 4.7.2:

```sh
godot --headless --editor --path Godot-Preview --import
godot --headless --path Godot-Preview --script res://tests/verify.gd
```

The import may extract embedded materials next to the GLB. These generated
files are ignored; they are not extra runtime dependencies. The GLB is a
standalone test asset, not yet retargeted to the production skating controller.
