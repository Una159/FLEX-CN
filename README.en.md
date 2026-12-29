# FLEX-CN

[简体中文](README.md) · **English**

FLEX-CN is an independently maintained Simplified Chinese branch of [FLEX (Flipboard Explorer)](https://github.com/FLEXTool/FLEX), an in-app visual debugging toolkit for iOS developers.

The project focuses on interface localization while preserving upstream architecture, APIs, and functionality. It adds no runtime debugging mechanisms and is intended for owned applications and explicitly authorized development environments.

## Features

- View hierarchy browsing, property inspection, and layout analysis
- Three-dimensional view snapshots and image previews
- Bookmarks, tabs, and common shortcuts
- Log, network information, and data browsing interfaces
- Object information, technical metadata, and configuration interfaces

## Localization status

Based on FLEX **5.22.10**, all 174 Objective-C / Objective-C++ implementation files have been reviewed. As of [baa7b1d](https://github.com/Una159/FLEX-CN/commit/baa7b1d), 72 source files and 555 display-text occurrences have been updated.

A subsequent localization pass statically screened all 174 implementation files and 254 headers for first-level entries, second-level categories and third-level actions, including editor prompts and accessible log controls. See the maintenance record for remaining device validation.

Class names, method names, APIs, configuration keys, technical identifiers, and dynamic data retain their original meaning. System-generated logs and exceptions are not guaranteed to appear in Chinese. Complete interface coverage and physical-device compatibility still require verification.

See the [localization maintenance record](LOCALIZATION.zh-Hans.md) for details.

## Build and verification

The upstream Xcode project and Swift Package Manager configuration are retained. GitHub Actions verifies Debug compilation of the existing framework for the iOS Simulator.

- [Build history](https://github.com/Una159/FLEX-CN/actions)
- [Compilation workflow](.github/workflows/verify.yml)
- [Upstream documentation](https://github.com/FLEXTool/FLEX/blob/dac6130e0c7aca0bbf7ff8c0b57ba284776bfdff/README.md)

No independently published release has yet passed physical-device acceptance testing. Successful compilation does not establish complete interface coverage or compatibility with every iOS version.

## Maintenance and feedback

Translations are maintained independently while upstream fixes are reviewed for integration. When reporting a localization issue, include the FLEX-CN commit, iOS version, a screenshot of the relevant interface, and your suggested translation. Do not include account details, tokens, or other sensitive information in public issues.

[Report an issue](https://github.com/Una159/FLEX-CN/issues)

## License and acknowledgements

FLEX was developed by Flipboard and the FLEX community. FLEX-CN retains the original [LICENSE](LICENSE), upstream copyright notices, and distribution restrictions. FLEX uses private APIs; its license explicitly prohibits inclusion in applications submitted to the App Store.

Thanks to all upstream contributors. FLEX-CN is independently maintained and is not an official upstream release.
