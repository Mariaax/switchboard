# AppShack Offline reconstruction

A separate public-API app based on UI labels recovered from the provided AppShack IPA. It is not Apple's executable, a replica of AppleConnect, or a connection to any Apple service. All data are fictional. No account enrollment, installation, device inventory, or server functionality is implemented. No network access is needed or attempted by this source.

## Build

1. On a Mac with Xcode and the iOS SDK, run `bash build.sh` from this folder. Alternatively, upload the entire folder, including `.github/workflows/build.yml`, to a GitHub repository and run the **Build AppShack Offline** workflow under Actions. The resulting workflow artifact contains `AppShackOffline.ipa`.
2. Re-sign the IPA with a valid personal iOS signing certificate and provisioning profile compatible with `com.offlinepreview.appshack.rebuilt`. Install with your normal signing workflow.

The local environment validated Swift syntax, JSON, shell syntax and original Mach-O dependency inventory. Full iOS SDK type checking, linking and device runtime testing were not available. The included build workflow has not been run here.

## Original dependency audit

The original app links 40 entries, including weak imports. The bundled IPA contains no Frameworks directory. The sole app-relative framework is AppleConnectClient (current version 5511.0.0). The binary also has an internal framework runpath. Absolute system dependencies are not assumed missing merely because they are absent from the IPA: iOS may provide them from its shared cache, and availability/entitlements cannot be verified on a device from this archive.

See `Audit/dependencies.json` and `Audit/original-load-commands.txt` for the actual inventory. The rebuild implements local catalog data, reload, search, details, information fields, version history and an offline updates state through public SwiftUI and Foundation APIs rather than reproducing private framework ABIs. It uses the original icon resource and selected labels from the supplied storyboards. Layout and navigation are reconstructed, not pixel-exact.
