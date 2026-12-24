# Local Initial World release candidate

Use Godot 4.7.2 and the existing Arcade and legacy export tools in a disposable checkout to build the normal Pages composite. Keep that artifact as the rollback baseline. Verify assets/fony.glb against the approved sibling Fony runtime export, then export Glitchport with its normal Web preset to a separate directory. Run:

    python3 tools/release/stage_preview.py LEGACY_SITE GLITCHPORT_EXPORT NEW_CANDIDATE

Serve NEW_CANDIDATE as the root of the existing local composite server. The campaign starts at /open-world/. The opt-in link opens /open-world/glitchport/ and that page loads game/index.html. Return to campaign starts the default campaign shell. Escape outside fullscreen puts keyboard focus on the return link. The preview disables the Godot persistent filesystem mount. Account and save initialization belong to the legacy shell.

Compare the candidate tree with LEGACY_SITE. The expected delta is open-world/index.html and the new open-world/glitchport/ directory. Verify the existing composite's main and district pack report and measure the new preview PCK separately. Check both identity and compressed delivery at the final nested path; production header behavior requires a release-stage observation. Keep the publisher and account bridge outside this change.

For local rollback serve LEGACY_SITE again. To restore the opt-in experiment in a disposable staging tree, rebuild from that exact baseline and the same approved preview export. No save conversion or rollback migration is required.

## Pop!_OS review evidence

Built from 8c579e2646f5b04869cc387c34d46e0453b12cf5. A fresh guest campaign created character Spire QA and an active P.1 autosave. Chromium was closed before the synthetic profile was copied. Every IndexedDB file payload hash in the copy matched before and after entering, restarting, reloading and returning from free skate. Load Game remained enabled. A second, clean profile acquired no save and Load Game stayed disabled. Fullscreen entry, focused canvas input, Escape to the return link, browser Back and the legacy Arcade overlay return were exercised locally. Signed-in site behavior and actual hosted headers await an authorized release check.

Legacy main PCK: 28,202,280 bytes. Districts: Glass Row Edge 3,778,596 of 4,194,304 bytes; Solar Arcade Dark 641,568, Cold Row 23,396, Stillwater Flats 24,060 and Test District 21,368, each of 1,048,576. Preview PCK: 14,678,916; WASM: 39,514,754. Separate shell and loader files are additional. On the gzip cache fixture Chromium transferred 14,630,607 and 10,185,694 bytes respectively cold, and zero on both warm requests. The ordinary repository composite server uses identity encoding and no-store. Both fixture representations decoded to the original pack and engine hashes. Compression depends on the serving layer.

The legacy import logged a missing Glass Row kit Textures/colormap.png reference. Export and composite budget checks passed; legacy district visual fidelity was not assessed by the shell test. For manual review also ride through the south gate at speed and check for the intermittent post-startup hitch recorded under #99.
