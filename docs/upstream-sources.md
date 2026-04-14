# Upstream sources used for this bundle

This bundle vendors the OpenViking OpenClaw context-engine plugin source under:

- `.openclaw/extensions/openviking`

Traceability:

- OpenClaw latest stable observed: `2026.4.12`
- OpenClaw latest prerelease observed: `2026.4.14-beta.1`
- OpenViking latest core release observed: `v0.3.6`
- ClawHub latest OpenViking plugin release observed: `2026.4.13`
- ClawHub-linked source commit vendored here: `cd978a2c4a172d6eb8318cab3f4b7ee17c486848`

Notes:

- The vendored plugin source commit is the source commit linked from the latest public ClawHub OpenViking plugin page at packaging time.
- The vendored `package.json` inside that source reports `2026.4.9`; this can differ from the ClawHub package release label.
- OpenViking plugin source is redistributed here with its upstream AGPLv3 license included under `licenses/OpenViking-AGPLv3-LICENSE.txt`.
