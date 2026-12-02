# Android development adapter

The development checkout is pinned to HaishinKit.kt **0.21.2**, commit
`6371cbabfdd2605990aa4607c568b28dece97c59`, in `Support/dependencies.json`.
The published VQMetrix transfer library remains independent of HaishinKit.

## Migration from the previous pin

The former pin, `8ea2b3e8abf6b46473c1e42e0c7f41963857aab8`, contained a
debug MCP server and composition-capture hooks absent from its common ancestor
with 0.21.2. Those files must not be blindly copied onto the release: 0.21.2
contains the newer optional MCP library and preserves the sample's
`DebugFrameCapture.attach` / `detach` lifecycle through its MCP adapter.
The old ad-hoc debug server is superseded by the release's authenticated MCP
server. The `app/scripts/mcp_smoke.rb` script is retained in the release; use it
with the authentication and connection instructions in the release's `app/README.md`.
Live MCP behavior is not established by the build checks below.

The VQMetrix Example integration was incorporated upstream in
`f71240b9` (HaishinKit.kt PR #470), including camera/MediaProjection capture,
the preferences entry, the `vqmetrix-example` module, and the explicit
`vqmetrixTransferDir` source override. It is present in 0.21.2.
`Support/HaishinKit.kt.patch` records the legacy integration and no longer
applies to the release. Preparation verifies the pinned checkout and the
existing module without applying that patch.

## Verify a checkout

Place HaishinKit.kt beside VQMetrix, check out the exact pinned commit, then run:

```sh
ruby Scripts/prepare_dependencies.rb android
ruby Scripts/test_prepare_android_dependency.rb
```

For source development, run these tasks from the HaishinKit.kt checkout with
JDK 17+, SDK 37, and its pinned Android native tools. Initialize the SDK's pinned
Vulkan submodules with `git submodule update --init --recursive` before building:

```sh
./gradlew :vqmetrix-example:testDebugUnitTest :app:assembleDebug \
  -PvqmetrixTransferDir=/absolute/path/VQMetrix/Android/transfer \
  -PvqmetrixTransferVersion=1.4.0
```

Build the transfer library independently from `VQMetrix/Android` using
`:transfer:testDebugUnitTest :transfer:lintDebug
:transfer:publishReleasePublicationToVerificationRepository`. Its generated
POM and Gradle metadata must contain no HaishinKit dependencies.
These checks validate preparation, compilation, and unit behavior; they do not
establish real-device capture or live transport interoperability.
