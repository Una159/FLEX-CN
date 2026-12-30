# FLEX-CN

[简体中文](README.md) · **English**

FLEX-CN is an independently maintained Simplified Chinese edition of [FLEX (Flipboard Explorer)](https://github.com/FLEXTool/FLEX), an in-app visual debugging toolkit for iOS developers. It preserves upstream architecture, APIs, and functionality, and is intended for applications developed by the user or explicitly authorized debugging environments.

## Localization and interface

- First-level entries, second-level categories, third-level actions, common dialogs, input hints, and error descriptions.
- Translations for existing view hierarchy, layout analysis, 3D snapshots, bookmarks, and tabs.
- Original class names, method names, system APIs, configuration keys, technical identifiers, and dynamic data remain intact.
- Native Liquid Glass toolbar on iOS 26; a light glass localization notice with black text opens once when the main debug menu is first shown, dismissing after five seconds. Earlier iOS versions use a light blur material.

## Upstream and maintenance

| Item | Current status |
| --- | --- |
| Upstream baseline | FLEX 5.22.10 · [dac6130](https://github.com/FLEXTool/FLEX/commit/dac6130e0c7aca0bbf7ff8c0b57ba284776bfdff) |
| Static source screening | 174 Objective-C / Objective-C++ implementation files and 254 headers |
| Localization patch | [Three-level menu localization](https://github.com/Una159/FLEX-CN/commit/0c702c762a4d8d1d2f0690663887c6a0e7ce6297) |
| Interface update | [Light glass localization notice](https://github.com/Una159/FLEX-CN/commit/e81e4bb39229388a0eaf8d09429fd158554626ef) |
| Physical-device testing | Latest changes pending verification |

See the [localization maintenance record](LOCALIZATION.zh-Hans.md) for the translation history. System-generated logs, exceptions, and dynamic application data are not fixed interface strings; static screening is not exhaustive runtime verification.

## Build and verification

The upstream Xcode project and Swift Package Manager configuration are retained. GitHub Actions provides a manually triggered iOS Simulator Debug compilation check. The latest changes have not completed physical-device acceptance testing; a successful build does not establish full compatibility.

[Build history](https://github.com/Una159/FLEX-CN/actions) · [Verification workflow](.github/workflows/verify.yml) · [Debug SDK packaging](.github/workflows/sdk.yml)

A separate manual SDK job creates a static XCFramework (arm64 for iOS devices, arm64/x86_64 for the simulator) for linking into Debug targets of apps you develop. It verifies the static archives and platform slices, and uploads the SDK, license, and source commit identifier. It does not produce a standalone installable or injectable plugin. Initial SDK build and integration testing are pending.

## Independent development modules

[VisualLab](Tools/VisualLab/README.md) · Chinese visual component preview and styling laboratory.

## Feedback

For translation, text truncation, or display issues, include the project commit, iOS version, and a screenshot of the relevant page. Do not include sensitive information.

[Report an issue](https://github.com/Una159/FLEX-CN/issues)

## License

The original FLEX [LICENSE](LICENSE) and copyright notices are retained. FLEX-CN is not an official Flipboard or FLEX release. Please do not misrepresent this free localization as an official or paid exclusive product; distribution is governed by the upstream license. The upstream license prohibits inclusion in applications submitted to the App Store.

Thanks to the FLEX community and all upstream contributors.
