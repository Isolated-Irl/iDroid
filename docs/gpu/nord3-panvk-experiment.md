# Nord 3 PanVK experiment

Experimental integration, adapted from [LensusCode's upstream PR #730](https://github.com/tiann/iDroid/pull/730). Do not merge or distribute before validation.

- Base: ac184562454323426cbbaac285577d56ba3e5501. Preserve existing Turnip modes and display queue replacement.
- The current upstream patch series already has shaderOutputViewportIndex floor changes; do not apply the older PR's overlapping patch 0023.
- Candidate driver: [PanVK G710 MC10](https://github.com/AkSinghSidhu/panvk-g710-mc10). Verify binary checksum, provenance and complete notices before building with PANVK and PANVK_NOTICES. Android API 35+ only.
- First test the Android loader path; this particular ICD may require its own loader. Do not fake driver features. Verify PanVK driverID and Vulkan floor; inspect swapchain support, BC decode and synchronization.
- Stock and Turnip remain available; no-panvk beside the guest root disables experimental probing. This source branch does not yet change the application ID. Before any device install, build with an isolated package ID, provider authority, sockets and shortcuts; never uninstall or overwrite the existing app or firmware.
- Gates: compile all native and Java sources; inspect APK and licenses; isolated probe, display and fallback tests; sustained frame pacing, thermal and restart checks. No build or device tests have been performed.

## Packaging and isolated app

The branch workflow now fetches the exact RC3-lowmem driver with a pinned SHA-256, gathers source notices, requires PanVK in the final APK, verifies signing and checks the isolated `dev.idroid.panel.panvk` identity. It does not publish releases. Source notice completeness and device behavior remain review gates. The new identity has separate Android app data; it does not reuse the original firmware installation automatically. The first attempt still uses the Android Vulkan loader; direct ICD integration is not implemented yet. Do not run both installations simultaneously. Do not distribute before license and device validation.

## First device test: compositor isolation

On CPH2491, full PanVK initialization succeeds and GPU commands execute, but the display host reports missing present copies and the compositor later makes little progress. No explicit device loss was recorded. Default to hybrid (CPU backboardd, PanVK for eligible guest apps) using the existing --gpu-not mechanism; expose full GPU and CPU-only recovery in native Settings. Restart required. Camera routing and display synchronization remain unchanged in this first A/B test. Do not infer a confirmed deadlock or FPS improvement. Source only; compilation/device testing pending.
