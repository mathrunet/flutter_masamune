## 3.42.0

 - **FEAT**(core): improve initialization and transactions ([f81047e5](https://github.com/mathrunet/flutter_masamune/commit/f81047e51922087ad2ebaca06838325a6d620e06))
 - **FIX**(cli): protect secrets during project apply ([717755b1](https://github.com/mathrunet/flutter_masamune/commit/717755b120b32a52c08755a4ff39506b30f6f13a))
 - **CO-AUTHORED-BY**: Claude Haiku 4.5 <noreply@anthropic.com> ([f17f8d45](https://github.com/mathrunet/flutter_masamune/commit/f17f8d4598b133e15511efff08a6d98d356fba5f))
 - **FIX**(cli): improve security tests and turso/tidb integration ([f17f8d45](https://github.com/mathrunet/flutter_masamune/commit/f17f8d4598b133e15511efff08a6d98d356fba5f))
 - **CO-AUTHORED-BY**: Cursor <cursoragent@cursor.com> ([8e5dccbd](https://github.com/mathrunet/flutter_masamune/commit/8e5dccbd38821f1db5bfd2cae5d58015a088c542))
 - **FEAT**(cli): detect Cloudflare Rust language in source utils ([8e5dccbd](https://github.com/mathrunet/flutter_masamune/commit/8e5dccbd38821f1db5bfd2cae5d58015a088c542))
 - **CO-AUTHORED-BY**: use the deleteUser package that verifies the caller ([6faf7e68](https://github.com/mathrunet/flutter_masamune/commit/6faf7e6835033ec3496d58cf6fa95a5634eb24df))
 - **CO-AUTHORED-BY**: use the deleteUser package that verifies the caller ([6faf7e68](https://github.com/mathrunet/flutter_masamune/commit/6faf7e6835033ec3496d58cf6fa95a5634eb24df))
 - **FIX**(katana_cli): use the deleteUser package that verifies the caller ([6faf7e68](https://github.com/mathrunet/flutter_masamune/commit/6faf7e6835033ec3496d58cf6fa95a5634eb24df))

## 3.41.0

 - **FEAT**: add native app target selection and fix AI usage counts ([250c2b84](https://github.com/mathrunet/flutter_masamune/commit/250c2b8438800df208117e227fd0c4df4de0d252))
 - **FEAT**(katana_cli): support target-aware Firebase setup and iOS linkage ([f4db03e4](https://github.com/mathrunet/flutter_masamune/commit/f4db03e49e8300d5bfe88b4615f8283b5826cfcb))
 - **FIX**(katana_cli): repair misplaced Firebase build phase ([843b80c9](https://github.com/mathrunet/flutter_masamune/commit/843b80c9b754592db10e6912780f78e987351330))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([a9802c37](https://github.com/mathrunet/flutter_masamune/commit/a9802c37dff35b50aad177e087b79a71b613d310))
 - **FEAT**(katana_cli): add option to apply Firebase settings without deploy ([a9802c37](https://github.com/mathrunet/flutter_masamune/commit/a9802c37dff35b50aad177e087b79a71b613d310))
 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([9f4664e8](https://github.com/mathrunet/flutter_masamune/commit/9f4664e85118ec7d50481eaf19df483aa126703d))
 - **FIX**(katana_cli): preserve Firestore config entries and keep Firebase build phase order ([9f4664e8](https://github.com/mathrunet/flutter_masamune/commit/9f4664e85118ec7d50481eaf19df483aa126703d))

## 3.40.1

 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([ae0c2260](https://github.com/mathrunet/flutter_masamune/commit/ae0c2260389443cca9a236c1c900811d79a101f1))
 - **FIX**(katana_cli): make firebase-debug.log symlink creation idempotent ([ae0c2260](https://github.com/mathrunet/flutter_masamune/commit/ae0c2260389443cca9a236c1c900811d79a101f1))

## 3.40.0

 - **FIX**(firebase): secure Firestore dependency setup ([25338bfc](https://github.com/mathrunet/flutter_masamune/commit/25338bfcee862a7fe03a7d41f1fca1683cb909ce))
 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([e19f0245](https://github.com/mathrunet/flutter_masamune/commit/e19f02455837d6d104524bf17dc03fed74d76dae))
 - **FEAT**(katana_cli): support cloudflare.tidb.additional_grants ([e19f0245](https://github.com/mathrunet/flutter_masamune/commit/e19f02455837d6d104524bf17dc03fed74d76dae))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([aa03281c](https://github.com/mathrunet/flutter_masamune/commit/aa03281cd8c57eb2b1b9d5c86ceb99af752ff3b1))
 - **FEAT**(firebase): upgrade to FlutterFire BoM with firebase_core 5 ([aa03281c](https://github.com/mathrunet/flutter_masamune/commit/aa03281cd8c57eb2b1b9d5c86ceb99af752ff3b1))

### BREAKING CHANGES

 - The Firebase packages now require firebase_core 5, Dart 3.10 / Flutter 3.38, Firebase iOS SDK 13 and Android minSdk 24. Apps must upgrade their FlutterFire dependencies to the same release.

## Unreleased

 - **FEAT**: Add `katana apply --no-deploy` to add dependencies and apply settings without running or scheduling Firebase deploys (Firestore, Storage, Functions, Hosting, Data Connect), Storage CORS updates or new Cloudflare region Worker deployments. Normal apply and `--local` keep their behavior.
 - **FIX**: Support target-scoped Objective-C category linkage with `app.targets.<name>.ios_link_objc_categories`, preserving inherited flags and removing the override when switching targets.

 - **BREAKING**: Require cloud_firestore 7.1.0 or later during Firebase setup. Existing 6.x constraints are moved to the 7.1.0+ range to match the FlutterFire upgrade of the Masamune Firebase packages.
 - **FEAT**: Read `cloudflare.tidb.additional_grants` in `katana.yaml` and pass it to `provisionRuntimeUser` so the TiDB runtime user receives exact, declared privileges on tables outside the schema manifest. `database` defaults to the database of the current flavor and also accepts a string or a `dev`/`prod` map.
 - **FIX**: Upgrade affected Firestore constraints during Firebase setup, verify the resolved security patch, and preserve patched custom sources and newer constraints.
 - **FIX**: Install `firebase_ai` for Vertex AI configuration to match `masamune_ai_firebase` and use the configured Flutter executable for Firebase dependency updates.

## 3.39.0

 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([b6d7f1cf](https://github.com/mathrunet/flutter_masamune/commit/b6d7f1cf3d7d93498c2c2e78471b900a58cea478))
 - **FEAT**(katana_cli): validate TiDB dev/prod environment layout ([b6d7f1cf](https://github.com/mathrunet/flutter_masamune/commit/b6d7f1cf3d7d93498c2c2e78471b900a58cea478))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([b9892c8f](https://github.com/mathrunet/flutter_masamune/commit/b9892c8f6f1fe11b97f187b2887882fb82e50018))
 - **FEAT**(katana_cli): add shared Turso database and Firestore worker access to katana apply ([b9892c8f](https://github.com/mathrunet/flutter_masamune/commit/b9892c8f6f1fe11b97f187b2887882fb82e50018))

## 3.38.0

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([5f6401a1](https://github.com/mathrunet/flutter_masamune/commit/5f6401a1aaaaf779179128e06b1f82fef4a70ffd))
 - **FEAT**(katana_cli): add firebase.experiment.enable to install masamune_experiment ([5f6401a1](https://github.com/mathrunet/flutter_masamune/commit/5f6401a1aaaaf779179128e06b1f82fef4a70ffd))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([f3dbe866](https://github.com/mathrunet/flutter_masamune/commit/f3dbe866a8c099e3cd8b9bb0c278784e93aec1f5))
 - **FEAT**(katana_cli): add cloudflare.short_link apply action and preserve zone routes when syncing custom domains ([f3dbe866](https://github.com/mathrunet/flutter_masamune/commit/f3dbe866a8c099e3cd8b9bb0c278784e93aec1f5))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([4c3cdb48](https://github.com/mathrunet/flutter_masamune/commit/4c3cdb48613e75928e1082c7cfc1862a0abcaae6))
 - **FEAT**(katana_cli): support resolve_destination hook for cloudflare.short_link ([4c3cdb48](https://github.com/mathrunet/flutter_masamune/commit/4c3cdb48613e75928e1082c7cfc1862a0abcaae6))

## 3.37.0

 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([3829ea63](https://github.com/mathrunet/flutter_masamune/commit/3829ea632018624fe18ecc779dacc64755124a95))
 - **FEAT**(katana_cli): register PURCHASE_IOS_BUNDLEID secret for Cloudflare purchase Workers ([3829ea63](https://github.com/mathrunet/flutter_masamune/commit/3829ea632018624fe18ecc779dacc64755124a95))
 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([7298f1a2](https://github.com/mathrunet/flutter_masamune/commit/7298f1a2f353c7a4a265aee5e78e8f125776a3b0))
 - **FEAT**(katana_cli): register Firebase Functions secrets in Secret Manager without dotenv files ([7298f1a2](https://github.com/mathrunet/flutter_masamune/commit/7298f1a2f353c7a4a265aee5e78e8f125776a3b0))

## 3.36.1

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([1263a9cd](https://github.com/mathrunet/flutter_masamune/commit/1263a9cdb17c8f45715ddf82199deed75abdc253))
 - **FIX**(katana_cli): preserve custom Gradle content when saving build.gradle ([1263a9cd](https://github.com/mathrunet/flutter_masamune/commit/1263a9cdb17c8f45715ddf82199deed75abdc253))

## 3.36.0

 - **FEAT**(katana_cli): integrate dart defines into build and test commands ([fa18a26b](https://github.com/mathrunet/flutter_masamune/commit/fa18a26bbe7a5c6b04dfb6b6411ea899c6481057))
 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([9bde0d5a](https://github.com/mathrunet/flutter_masamune/commit/9bde0d5ae052fbc00d174031b90c00237dfec726))
 - **FEAT**(katana_cli): restore iOS signing from environment variables and resolve dart defines for VSCode ([9bde0d5a](https://github.com/mathrunet/flutter_masamune/commit/9bde0d5ae052fbc00d174031b90c00237dfec726))
 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([78aa3e73](https://github.com/mathrunet/flutter_masamune/commit/78aa3e737c85da866e90ca7f77245a6f048b7ecc))
 - **TEST**(katana_cli): avoid pub secret scanner false positive in iOS signing test ([78aa3e73](https://github.com/mathrunet/flutter_masamune/commit/78aa3e737c85da866e90ca7f77245a6f048b7ecc))

## 3.35.0

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([959d628a](https://github.com/mathrunet/flutter_masamune/commit/959d628a833483e57c886709e281cf6c018d9361))
 - **FEAT**(katana_cli): sign Android builds with keystore from environment variables ([959d628a](https://github.com/mathrunet/flutter_masamune/commit/959d628a833483e57c886709e281cf6c018d9361))

## 3.34.0

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([953682e3](https://github.com/mathrunet/flutter_masamune/commit/953682e3c3b965dd615d7290d7ee640cc4e8b994))
 - **FEAT**(katana_cli): expand ${NAME} environment variables in katana.yaml and katana_secrets.yaml ([953682e3](https://github.com/mathrunet/flutter_masamune/commit/953682e3c3b965dd615d7290d7ee640cc4e8b994))

## 3.33.0

 - **FEAT**(katana_cli): update Android billing version and enhance Cloudflare package validation ([a79359be](https://github.com/mathrunet/flutter_masamune/commit/a79359be48fc6e8b2ad72459b4e82f39e96cc27a))
 - **CHORE**: update package versions and dependencies across multiple modules ([ec0f36a7](https://github.com/mathrunet/flutter_masamune/commit/ec0f36a742e6071508389735108f13d17283a286))
 - **FEAT**: improve CLI, model transactions, and debugger tooling ([fada65a8](https://github.com/mathrunet/flutter_masamune/commit/fada65a8c34769d940664b72fd56f62320b0d419))
 - Update dependencies: katana.

## 3.32.0

 - **FIX**(katana_cli): migrate explicit legacy deeplink origins without removing unrelated native URL handlers.

 - **FIX**(katana_cli): separate background location capability from Always authorization and synchronize native permission flags.

 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([26b99840](https://github.com/mathrunet/flutter_masamune/commit/26b9984049e8a62b3a6ca953a4c481bdd8c60104))
 - **FIX**(katana_cli): deploy Cloudflare Pages from a static directory without building Flutter web ([26b99840](https://github.com/mathrunet/flutter_masamune/commit/26b9984049e8a62b3a6ca953a4c481bdd8c60104))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([499a83a1](https://github.com/mathrunet/flutter_masamune/commit/499a83a1bcf9db9dd6f39af6bc8de39a48f11b35))
 - **FIX**(katana_cli): attach Cloudflare Pages domains through the Cloudflare API ([499a83a1](https://github.com/mathrunet/flutter_masamune/commit/499a83a1bcf9db9dd6f39af6bc8de39a48f11b35))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([54e4a9f5](https://github.com/mathrunet/flutter_masamune/commit/54e4a9f5dee5ec1fdfa79688c5edd554ac5d76fb))
 - **FEAT**(katana_cli): register generated Workers in edge.ts or region.ts with --region ([54e4a9f5](https://github.com/mathrunet/flutter_masamune/commit/54e4a9f5dee5ec1fdfa79688c5edd554ac5d76fb))
 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([8b091583](https://github.com/mathrunet/flutter_masamune/commit/8b0915831a08e0eb07cf2ffeaca4e1d788b7e541))
 - **FIX**(katana_cli): generate workerType for region FunctionsAction templates ([8b091583](https://github.com/mathrunet/flutter_masamune/commit/8b0915831a08e0eb07cf2ffeaca4e1d788b7e541))

## 3.31.0

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([ecfea50d](https://github.com/mathrunet/flutter_masamune/commit/ecfea50d76ecc3faf6336df1f29a4ee06590fd51))
 - **FEAT**(katana_cli): add custom domains, R2 bucket provisioning, and Pages deploy ([ecfea50d](https://github.com/mathrunet/flutter_masamune/commit/ecfea50d76ecc3faf6336df1f29a4ee06590fd51))

## 3.30.0

 - **CO-AUTHORED-BY**: Claude Fable 5.1 <noreply@anthropic.com> ([7ed81cce](https://github.com/mathrunet/flutter_masamune/commit/7ed81cce88869e4b5c7b74669544f9d9956dd8b7))
 - **FEAT**(katana_cli): add katana apply --only and harden TiDB apply/migrate ([7ed81cce](https://github.com/mathrunet/flutter_masamune/commit/7ed81cce88869e4b5c7b74669544f9d9956dd8b7))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([b4a812cb](https://github.com/mathrunet/flutter_masamune/commit/b4a812cb56d8690edf3fc9deef9fdd274199853b))
 - **FEAT**(katana_cli): split Cloudflare Workers into edge and region entries ([b4a812cb](https://github.com/mathrunet/flutter_masamune/commit/b4a812cb56d8690edf3fc9deef9fdd274199853b))

## 3.29.0

 - **CO-AUTHORED-BY**: Claude Fable 5.1 <noreply@anthropic.com> ([fb3adcf3](https://github.com/mathrunet/flutter_masamune/commit/fb3adcf33d87fb44ade2d14d298ae415dd31cdcb))
 - **FEAT**(katana_cli): provision TiDB migration and runtime SQL users from katana apply ([fb3adcf3](https://github.com/mathrunet/flutter_masamune/commit/fb3adcf33d87fb44ade2d14d298ae415dd31cdcb))
 - **FIX**(katana_cli): preserve Cloudflare flavor configuration on apply and deploy ([3b1d3896](https://github.com/mathrunet/flutter_masamune/commit/3b1d3896c64c60bbe47a38e9b7c2dd1e78035885))

## 3.28.0

 - **FEAT**(katana_cli): release version 4.0.0 with migration support. ([26742b9b](https://github.com/mathrunet/flutter_masamune/commit/26742b9b19c2f46525057af6f191a21d88e560be))

## 3.27.0

- Add katana migrate and separate DDL from katana apply. Verify secrets for direct TiDB connections, shared schema aggregation, incremental generation, and reapplication consistency. Remove the legacy Data Service administration API.
- Validate Vectorize indexes and bindings against DO/KV vector schemas, and generate the KV SQLite coordinator class, migrations, and Worker configuration.

## 3.26.0

 - **FIX**(katana_cli): normalize Android manifest queries. ([0502add0](https://github.com/mathrunet/flutter_masamune/commit/0502add0d1cc57b0bfbfec5c94a9b572828aae1e))
 - **FEAT**(katana_cli): add application handover support. ([bbf9e1a8](https://github.com/mathrunet/flutter_masamune/commit/bbf9e1a8b55ad5d5c407240c47c5993e25bdd5a7))
 - **FEAT**(katana_cli): add debug command for capturing Firebase App Check tokens. ([a720a4d5](https://github.com/mathrunet/flutter_masamune/commit/a720a4d58748de5d0eff62c78f14e903e74162bc))

## 3.25.1

 - **FIX**(cloudflare): enhance TiDB CLI action with mode handling and worker function updates. ([9324e500](https://github.com/mathrunet/flutter_masamune/commit/9324e5002a0e501ca3d061cf48b3255b34ec87ab))

## 3.25.0

 - **FEAT**(katana_cli): introduce environment-specific configurations and enhance flavor management. ([bad7c5d7](https://github.com/mathrunet/flutter_masamune/commit/bad7c5d7f25362f1363a70efb3bc280e3415a9fb))

## 3.24.1

 - **FIX**(tidb): migrate to Data Service model and enhance state management. ([773aa5a5](https://github.com/mathrunet/flutter_masamune/commit/773aa5a57efbae84718c95cfefc163b10f07a413))

## 3.24.0

 - **FEAT**(firebase): add requiresFirebaseCliScaffold function and update .gitignore handling. ([8eac04b2](https://github.com/mathrunet/flutter_masamune/commit/8eac04b22f89783b491235ff0656076291beb011))

## 3.23.0

 - **FEAT**(katana_cli): enhance location permission handling and add endpoint synchronization check. ([7ac1da6b](https://github.com/mathrunet/flutter_masamune/commit/7ac1da6be35916db84f2f3091600b7c63eab9e7c))

## 3.22.0

 - **FEAT**(masamune_ai_debugger): enhance error handling and context reporting. ([a98e2db8](https://github.com/mathrunet/flutter_masamune/commit/a98e2db8a0b80b5d0e439a27a8eab1a3a972537e))

## 3.21.0

 - **FEAT**(cloudflare): add Firebase Authentication configuration for delete-user functionality. ([918e5a0a](https://github.com/mathrunet/flutter_masamune/commit/918e5a0ae16d4a67afbf57fc35261d916fd67be7))

## 3.20.1

 - **REFACTOR**(katana_cli): update import aliases for Firebase and Cloudflare modules. ([fb93f3a2](https://github.com/mathrunet/flutter_masamune/commit/fb93f3a249ab56846b32829b3c17c50f692bc3c5))

## 3.20.0

 - **FEAT**(turso): enhance TursoDB deployment and error handling. ([314a7502](https://github.com/mathrunet/flutter_masamune/commit/314a75021cbd72ece49cb7e8e8b23da6918611b0))

## 3.19.0

 - **FEAT**(debuggable): implement AI Debugger command and project synchronization. ([9341915f](https://github.com/mathrunet/flutter_masamune/commit/9341915f09b89c4d2a89a78b2ade18ee1afd17b3))

## 3.18.3

 - **REFACTOR**(tidb): streamline endpoint deletion and enhance server-side transport handling. ([06b37c59](https://github.com/mathrunet/flutter_masamune/commit/06b37c5935ef14719c8558029a2c7c8aba5d305f))

## 3.18.2

 - **FIX**(cloudflare): add smart placement option for Cloudflare Workers. ([9b9b8295](https://github.com/mathrunet/flutter_masamune/commit/9b9b8295eeae64ae0e90d39a9d5bb755a1ab7e0f))

## 3.18.1

 - **FIX**(tidb): enhance endpoint ownership management and pagination. ([a12bf5b6](https://github.com/mathrunet/flutter_masamune/commit/a12bf5b62ac82cdaa4cddc08851ab1754d014632))
 - **FIX**(tidb): wait for endpoint deletion deployments. ([d3d812f2](https://github.com/mathrunet/flutter_masamune/commit/d3d812f2e1f8ba8f73acef137af62ea73167e963))

## 3.18.0

 - **FEAT**(tidb): implement shared database prefixes for TiDB Data Service. ([b7f96d84](https://github.com/mathrunet/flutter_masamune/commit/b7f96d84539b05ef10275b95add093a0080aeb66))

## 3.17.2

 - **FIX**(cloudflare): enhance backup configuration in katana.yaml and update regression tests. ([e3f7d604](https://github.com/mathrunet/flutter_masamune/commit/e3f7d60437d870f1438d1fccbd7a74e8f94ed5c8))

## 3.17.1

 - **FIX**(tidb): implement TiDB apply CLI tool and enhance Cloudflare storage backup functionality. ([8f453563](https://github.com/mathrunet/flutter_masamune/commit/8f453563eaa06d258fddbab0aced955646f5c329))

## 3.17.0

 - **FEAT**(cloudflare): add secure TiDB Data Service setup. ([dc32c8c9](https://github.com/mathrunet/flutter_masamune/commit/dc32c8c96dde192fc5355b0d1cedb3ef99ad8925))

## 3.16.0

 - **FEAT**(cloudflare): add secure Turso token rotation controls and two-stage TiDB Data Service cutover.

## 3.15.0

 - **FEAT**(android): synchronize AndroidManifest placeholders with Gradle configuration. ([f39666df](https://github.com/mathrunet/flutter_masamune/commit/f39666df21b3d7b6bbad29d129340eb8dd8440e4))

## 3.14.1

 - **FIX**(cloudflare): enhance Cloudflare Wrangler configuration with project ID support. ([f38a6733](https://github.com/mathrunet/flutter_masamune/commit/f38a673353726f7c01eac8b99fabaa30f25dfcec))

## 3.14.0

 - **FIX**(messaging): enable Firebase Messaging configuration in katana.dart. ([e3845b49](https://github.com/mathrunet/flutter_masamune/commit/e3845b4965a707b07ac5df7e82c98aebc69ac14e))
 - **FIX**(cloudflare): update Cloudflare configuration and improve project ID handling. ([a6bc6eb0](https://github.com/mathrunet/flutter_masamune/commit/a6bc6eb028ab0fa15679668302aeee8a8543223f))
 - **FEAT**(cloudflare): integrate Cloudflare Workers support across various actions. ([6da90479](https://github.com/mathrunet/flutter_masamune/commit/6da90479d3c0601c2769fdf49cca62d6627d4860))

## 3.13.5

 - **FIX**(schedule): enhance server code generation for Firebase and Cloudflare. ([8f0ddc3e](https://github.com/mathrunet/flutter_masamune/commit/8f0ddc3ebe3d01321bfb9c848734ed72da03590a))

## 3.13.4

 - **FIX**(cloudflare): update Cloudflare configuration and enhance storage functionality. ([e1b63339](https://github.com/mathrunet/flutter_masamune/commit/e1b633391520f3face73495e53da39285972113b))
 - **FIX**(cloudflare): add support for Cloudflare R2 Storage. ([a503926a](https://github.com/mathrunet/flutter_masamune/commit/a503926a2d4bed1bcdc37abc0f236d4dd4493ec9))

## 3.13.3

 - **REFACTOR**(tidb): simplify secret loading and remove unused methods. ([b9cd5353](https://github.com/mathrunet/flutter_masamune/commit/b9cd535306b3a10aad4dd7e8ea85b8b81c9342e7))
 - **FIX**(cloudflare): add support for Cloudflare KV and TiDB deployment. ([35fdefd5](https://github.com/mathrunet/flutter_masamune/commit/35fdefd56ba1457fa35d462303e7ccc792957b01))

## 3.13.2

 - **FIX**(cloudflare): add Cloudflare Wrangler configuration generation. ([aa6ea4ba](https://github.com/mathrunet/flutter_masamune/commit/aa6ea4ba6bfa5af1c210e07e912b52b6238c557f))

## 3.13.1

 - **FIX**(cloudflare): add Flutter import for masamune_model_turso. ([90376b1d](https://github.com/mathrunet/flutter_masamune/commit/90376b1dba69132dfeb2ea07cc02f1fed1e661c9))

## 3.13.0

 - **FIX**(cloudflare): implement CloudflareTursoCliAction for Turso deployment. ([ba7c48df](https://github.com/mathrunet/flutter_masamune/commit/ba7c48df11f0e47a00a144937b214743b0e3f71c))
 - **FEAT**(cloudflare): add TursoDB deployment support and update Firebase SDK version. ([957461bb](https://github.com/mathrunet/flutter_masamune/commit/957461bb996e7ab23b9c6f54a1bd38a51e370da2))

## 3.12.2

 - **FIX**(cloudflare): enable Firebase Authentication in Cloudflare Workers. ([21834514](https://github.com/mathrunet/flutter_masamune/commit/2183451450b899ebfe40c42a4f397229e963d0e9))

## 3.12.1

 - **REFACTOR**(katana_cli): rename workers directory to functions in Cloudflare initialization. ([292bb093](https://github.com/mathrunet/flutter_masamune/commit/292bb0936b99adda640844c780c4ec979d70e283))
 - **FIX**(katana_cli): update comments to reflect 'functions' directory in Cloudflare init. ([aa9525c7](https://github.com/mathrunet/flutter_masamune/commit/aa9525c7424ba2636ec52aa0a94ec43f7f79426a))

## 3.12.0

 - **REFACTOR**(katana_cli): remove deprecated linter and analyzer rules in create.dart. ([2d435c6c](https://github.com/mathrunet/flutter_masamune/commit/2d435c6c7ee23dcb88ac0e9cc0545c0009450f7d))
 - **FIX**(katana_cli): update Firebase Crashlytics symbol upload command for iOS. ([cfdf36aa](https://github.com/mathrunet/flutter_masamune/commit/cfdf36aae510eb1aeb2ee452f9585847dbc6ba4b))
 - **FIX**(katana_cli): add Firebase Logger support in iOS build process. ([c3cedbf2](https://github.com/mathrunet/flutter_masamune/commit/c3cedbf2110c466fe6fd9f1b2171da00687a8556))
 - **FIX**(katana_cli): update .gitignore patterns to include nested results directories. ([20505e9a](https://github.com/mathrunet/flutter_masamune/commit/20505e9ae7bde526464fff685bc4deccd7b1d367))
 - **FIX**: use Utf8Decoder with allowMalformed option for better error handling in keystore and framework. ([6c3f47ea](https://github.com/mathrunet/flutter_masamune/commit/6c3f47ea915718baf0ef830d8fbc063d107b7e05))
 - **FEAT**(katana_cli): add Cloudflare configuration and integration. ([1fe78b14](https://github.com/mathrunet/flutter_masamune/commit/1fe78b14ba954cd7fc9c4027180f83720e9ec7cf))
 - **FEAT**(katana_cli): enhance iOS build process with Firebase App ID retrieval. ([08299fbd](https://github.com/mathrunet/flutter_masamune/commit/08299fbd354490089a4ec79767cf9ffd0ade0d43))

## 3.11.1

 - **FIX**(katana_cli): update analyzer exclude patterns in create.dart. ([2bbd57da](https://github.com/mathrunet/flutter_masamune/commit/2bbd57da8441c234a35c60bd2d17946d595d6cdc))

## 3.11.0

 - **FIX**(katana_cli): update gitignore patterns in create and zip commands. ([33abbe56](https://github.com/mathrunet/flutter_masamune/commit/33abbe56d308cb1df889476029a918749d216268))
 - **FIX**: add create command with flavor and package config. ([fd1491c2](https://github.com/mathrunet/flutter_masamune/commit/fd1491c2ee6aa4c156d81ba869409bec0a447db5))
 - **FIX**: remove obsolete AI design and documentation files. ([8219585b](https://github.com/mathrunet/flutter_masamune/commit/8219585bba4affc66454b4aed794ebc605c4d912))
 - **FIX**: add create command and flavor management. ([102d8e5f](https://github.com/mathrunet/flutter_masamune/commit/102d8e5ff135fc02a6710a2c14ae51e3074a16f5))
 - **FEAT**(katana_cli): update zip command to include additional ignore patterns. ([7f59206c](https://github.com/mathrunet/flutter_masamune/commit/7f59206c7e811cd12e3023808a00eab73b2463ba))
 - **FEAT**(katana_cli): add create command implementation. ([cc5746cc](https://github.com/mathrunet/flutter_masamune/commit/cc5746cc78389efa8d170bd2964e249dc9bfc547))
 - **FEAT**: add Test Flavor CLI command. ([6ebb7dc1](https://github.com/mathrunet/flutter_masamune/commit/6ebb7dc183c89b7a5f796228714f38af954ada2c))

## 3.10.2

 - **REFACTOR**: remove deprecated specification commands and related files. ([c4ccc316](https://github.com/mathrunet/flutter_masamune/commit/c4ccc316b0142fd28a5acb53e181d54bd85bf46f))
 - **FIX**: add .tmp directory to .gitignore. ([d07813c2](https://github.com/mathrunet/flutter_masamune/commit/d07813c234e390df6ed5a60ab6739a8406dbe671))
 - **FIX**: correct .gitignore entries for Maestra build directories. ([ad2abd17](https://github.com/mathrunet/flutter_masamune/commit/ad2abd175f89c961a52004d997ce2911cd5d5178))
 - **FIX**: update .gitignore entries for Maestra results and build directories. ([6b94b474](https://github.com/mathrunet/flutter_masamune/commit/6b94b4749ebb2673b9112abaf1625bdefac09f0e))

## 3.10.1

 - **REFACTOR**: remove deprecated '-legacy' flag from PKCS12 export command. ([5d4ceea3](https://github.com/mathrunet/flutter_masamune/commit/5d4ceea3b421ae035f0e20d4e6b8e99c9b77761c))
 - **FIX**: Add specification management commands for katana_cli. ([a4b68d63](https://github.com/mathrunet/flutter_masamune/commit/a4b68d6388699043054dca060aa9fe5ef057234a))

## 3.10.0

 - **REFACTOR**: streamline CLAUDE.md and update MCP server usage guidelines. ([43bef95c](https://github.com/mathrunet/flutter_masamune/commit/43bef95c675171f5bbe519098b10034d91f6a616))
 - **REFACTOR**: Rename AGENTS references to CLAUDE in GitAgentsMarkdownCliCode class. ([e7c79bbc](https://github.com/mathrunet/flutter_masamune/commit/e7c79bbce7e4c9ea768b57ea098382cb0af3b4f4))
 - **REFACTOR**: Remove GitClaudeSettingsCliCode and related settings.local.json generation. ([e65c94bb](https://github.com/mathrunet/flutter_masamune/commit/e65c94bbb77ceb8ab7adc81464904b59930046c8))
 - **REFACTOR**: Update testing commands and documentation for consistency. ([5a2e74f5](https://github.com/mathrunet/flutter_masamune/commit/5a2e74f51588aef00ec02ee82dec1ccae30e0024))
 - **REFACTOR**: Rename AGENTS.md to CLAUDE.md and remove unused Claude Code AI agent functionality. ([7f4489d7](https://github.com/mathrunet/flutter_masamune/commit/7f4489d73b3d0d90d22ae7d72a169b6db0982ffe))
 - **REFACTOR**: Update asset paths in create.dart for consistency and portability. ([a05814fa](https://github.com/mathrunet/flutter_masamune/commit/a05814fa63a0a6ed839b569e9217156b8a3aa4b1))
 - **FIX**: escape dollar signs in workflow-related strings. ([bfc5754b](https://github.com/mathrunet/flutter_masamune/commit/bfc5754b2095190eb9019dea33197ffe55d4b11a))
 - **FIX**: add a Theme usage guide to the AI documentation. ([a22a3865](https://github.com/mathrunet/flutter_masamune/commit/a22a386510f5aaa3e00a9ec050d8a315d6e6253f))
 - **FIX**: add new localized keys for "Region" and "Language". ([cac3f73d](https://github.com/mathrunet/flutter_masamune/commit/cac3f73dc12c328551ae16c9b23150ad3968979b))
 - **FIX**: add guest login subscription registration messages in multiple languages. ([02dc8312](https://github.com/mathrunet/flutter_masamune/commit/02dc8312802a1e392447fd793b0a5b53ebe8b4ed))
 - **FIX**(claude_code): escape dollar signs in completion messages. ([c1c8db5b](https://github.com/mathrunet/flutter_masamune/commit/c1c8db5b43c2bf700cac3cff4a79fb1f4dfefd0c))
 - **FIX**: add plugin documentation generation. ([e985a9c9](https://github.com/mathrunet/flutter_masamune/commit/e985a9c9341abd4168a4be23059b6d647c45bfc5))
 - **FIX**: Enhance template generation by creating parent directories for code views. ([64ecd88f](https://github.com/mathrunet/flutter_masamune/commit/64ecd88fc8a64454955c996f70e7bf14834adc68))
 - **FIX**: Introduce Firebase workflow configuration and related actions. ([86b0741a](https://github.com/mathrunet/flutter_masamune/commit/86b0741addb25a80663ace60af76b67b018dbee1))
 - **FIX**: Add store.yaml generation and asset creation command. ([c6fdf4a6](https://github.com/mathrunet/flutter_masamune/commit/c6fdf4a64f50ba3b11e83a28e4d7ad510a1e75ff))
 - **FEAT**(katana_cli): add CLAUDE.md generator for AI agent integration. ([6afd8f36](https://github.com/mathrunet/flutter_masamune/commit/6afd8f36890d15be47860e330da11a8787e20fe5))
 - **DOCS**(plugins): add Workflow plugin documentation and a plugin list. ([de9fd138](https://github.com/mathrunet/flutter_masamune/commit/de9fd138f6e7c101dc798feaaa36fdf0c9d45c44))
 - **DOCS**: Enhance purchase and workflow documentation for usage tracking and subscription management. ([288861f3](https://github.com/mathrunet/flutter_masamune/commit/288861f3b50c7009c2d3687244c5eb8a2c919af3))
 - **DOCS**: Add comments to clarify CollectionModel update mechanism. ([46afad65](https://github.com/mathrunet/flutter_masamune/commit/46afad6515889b45a89c9170df110b583563a3f6))
 - **DOCS**: Enhance model filter conditions and usage documentation. ([4c956c58](https://github.com/mathrunet/flutter_masamune/commit/4c956c589d69130ced05aa276559ee87cada52d3))
 - **DOCS**: Add detailed documentation for new workflow features including basic workflows, sales functions, and asset generation. ([ca4ba4dc](https://github.com/mathrunet/flutter_masamune/commit/ca4ba4dc8952554053fb15d9e90f525bd3d8b95e))
 - **DOCS**(katana_cli): Add workflow plugin documentation for AI code generation. ([c451cb17](https://github.com/mathrunet/flutter_masamune/commit/c451cb177a7840d242bbac855077d54609eb4101))
 - **DOCS**: Add documentation for new workflow features including basic workflows and sales functions. ([4c6d7466](https://github.com/mathrunet/flutter_masamune/commit/4c6d746617f7eb93a752d8d04526ff95dd6ec00f))
 - **DOCS**: Update pre-commit and testing documentation for CI image generation. ([01e49657](https://github.com/mathrunet/flutter_masamune/commit/01e4965722f63b5f29cdddf8fd0f92000c2abf2d))
 - **DOCS**: Enhance workflow configuration documentation and automate Firebase setup. ([bfe79304](https://github.com/mathrunet/flutter_masamune/commit/bfe79304cd4c6428caaa849f686eef5f5f15b7f5))
 - **DOCS**: Add comprehensive guide for URL recognition and MCP server selection in Claude Code. ([f1043227](https://github.com/mathrunet/flutter_masamune/commit/f10432275db13af534ca7cd30091153d4f1c834f))
 - **DOCS**(cli): add AI documentation for form components. ([6fd709f3](https://github.com/mathrunet/flutter_masamune/commit/6fd709f39ffc090eef55e52779bbaf2167ec8b3e))

## 3.9.1

 - **FIX**: Add a workflow plugin. ([20d795b2](https://github.com/mathrunet/flutter_masamune/commit/20d795b2b3b171f8ac5f9a97859168ade64cdb01))

## 3.9.0

 - **FEAT**: Deleted because Gmail functionality stopped working. ([a8bb6f22](https://github.com/mathrunet/flutter_masamune/commit/a8bb6f22e1f66e68322e3ad9b54bd09bf7a45ddd))

## 3.8.6

 - **FIX**: Updated multiple package dependencies and changed `katana_cli`'s localization logic. ([f17ffbec](https://github.com/mathrunet/flutter_masamune/commit/f17ffbec302c1f4c46b4db26ad55f2ca978bf0cb))

## 3.8.5

 - Update a dependency to the latest release.

## 3.8.4

 - **FIX**: Test code bug fix. ([10c81af4](https://github.com/mathrunet/flutter_masamune/commit/10c81af4d6b49a0e72abfe71fead990277970465))
 - **FIX**: Fixed a bug where initialization failed. ([b1a66e0f](https://github.com/mathrunet/flutter_masamune/commit/b1a66e0f9777c65a7378968e399ecb21db9b4af1))
 - **FIX**: Create AGENTS.md on compose. ([99c64c0d](https://github.com/mathrunet/flutter_masamune/commit/99c64c0d9694a63e6de6876a3d63379ef101d1f0))

## 3.8.3

 - Update a dependency to the latest release.

## 3.8.2

 - **FIX**: I have implemented the functionality to output files as Base64. ([03916fc9](https://github.com/mathrunet/flutter_masamune/commit/03916fc9a794959460f056e53e087c890bbe24ff))
 - **FIX**: Adjust to output responses in Japanese. ([81add249](https://github.com/mathrunet/flutter_masamune/commit/81add249afbcb55d1c323ce19b727f13f3bc58be))

## 3.8.1

 - **FIX**: Add items to exclude. ([e648c49f](https://github.com/mathrunet/flutter_masamune/commit/e648c49fecbb9f8b7664daca2757cca3cdb47828))

## 3.8.0

 - **FIX**: I decided to create settings.local.json. ([59994a8f](https://github.com/mathrunet/flutter_masamune/commit/59994a8f8b7659183d23fada14aa71982ea9cadb))
 - **FIX**: Add translation. ([75634eb6](https://github.com/mathrunet/flutter_masamune/commit/75634eb65ec83ca309c6ccd538e6b12d3b468bd5))
 - **FIX**: Add documentation for ModelVectorValue. ([c35b8dee](https://github.com/mathrunet/flutter_masamune/commit/c35b8deebe34ad034e5fa047a622d2569e97608c))
 - **FIX**: fix MCP secret handling. ([40fd36b3](https://github.com/mathrunet/flutter_masamune/commit/40fd36b34715946d57acbf5126f6068cc42c3c81))
 - **FIX**: Corrected widget name mismatch. ([75a6c3a6](https://github.com/mathrunet/flutter_masamune/commit/75a6c3a6d9e65dfadf5cba82d7d58a580eab721e))
 - **FIX**: Correct the error caused by the line break. ([c5d0d2b8](https://github.com/mathrunet/flutter_masamune/commit/c5d0d2b886ca598c8077ac4c249507eb38b58031))
 - **FIX**: Add documentation for ClaudeCode. ([11d25e18](https://github.com/mathrunet/flutter_masamune/commit/11d25e18123fd7f3d51ce26ea2fe8b8eb8871d81))
 - **FEAT**: Added image output functionality for debugging. ([5bed5d2e](https://github.com/mathrunet/flutter_masamune/commit/5bed5d2e41a193b2ebf9166b81040e4274abef51))
 - **FEAT**: Enabled building of ModelVectorValue. ([bd087525](https://github.com/mathrunet/flutter_masamune/commit/bd0875253b34b125c63b38d7c7809f8a6f2d48a0))
 - **FEAT**: Change the agent's mechanism. ([46975042](https://github.com/mathrunet/flutter_masamune/commit/469750427e87725185d1f07de1111a7ae1298c25))
 - **FEAT**: Add CachedImageBuilder. ([9792aaf4](https://github.com/mathrunet/flutter_masamune/commit/9792aaf4e2c30285c0481877214ae2480bd3380b))
 - **FEAT**: Add MCP server. ([a863c8b8](https://github.com/mathrunet/flutter_masamune/commit/a863c8b8528cfc567eb4053d66fbf1e7368592de))
 - **DOCS**: Add missing documentation. ([4bec9334](https://github.com/mathrunet/flutter_masamune/commit/4bec93342be14a7545085a6dda48b4c750b7ee9b))
 - **DOCS**: Document update. ([bd9ffd55](https://github.com/mathrunet/flutter_masamune/commit/bd9ffd552ac424b2f0a5b442310cff55ec9da182))
 - **DOCS**: Update agent documentation. ([edc514ee](https://github.com/mathrunet/flutter_masamune/commit/edc514ee6957a567012366854628de986b560053))
 - **DOCS**: ClaudeCode correction. ([0efe0f55](https://github.com/mathrunet/flutter_masamune/commit/0efe0f554dc5e7b3b8f8ab7bd2eee9cac392fa82))
 - **DOCS**: Update various documents. ([72ffd663](https://github.com/mathrunet/flutter_masamune/commit/72ffd663b6760a2df8e7cb991118da18c3393be2))
 - **DOCS**: Automate ClaudeCode documentation. ([73979840](https://github.com/mathrunet/flutter_masamune/commit/73979840237e48866a451a6c326b2f86ea5019c4))
 - **DOCS**: Add the remaining plugins. ([280a850d](https://github.com/mathrunet/flutter_masamune/commit/280a850d6c67d95dc1f0475a13ca93b51064b8c4))
 - **DOCS**: Additional plugins. ([ebc97535](https://github.com/mathrunet/flutter_masamune/commit/ebc97535c13a52a0429715b8ba7bb9282641b705))
 - **DOCS**: Add plugin documentation. ([df27bd6b](https://github.com/mathrunet/flutter_masamune/commit/df27bd6b84aad3224f12012880a26dbf2ec5cd73))
 - **DOCS**: Existing document maintenance completed. ([a6764ffd](https://github.com/mathrunet/flutter_masamune/commit/a6764ffd8177f677ad0fede3b98cd2fcdd59ce7c))
 - **DOCS**: Add katana.yaml configuration to notification documentation. ([3b5730c7](https://github.com/mathrunet/flutter_masamune/commit/3b5730c7c6e04e89860023947743489f7d6a2825))
 - **DOCS**: Add katana.yaml configuration to location and google_map documentation. ([460bcd67](https://github.com/mathrunet/flutter_masamune/commit/460bcd6788b163dfde75b6c2c0ee342a1768b7f9))
 - **DOCS**: Add katana.yaml configuration to plugin documentation files. ([ddae25a9](https://github.com/mathrunet/flutter_masamune/commit/ddae25a9b754401e91bb633f867b59221bb2662e))
 - **DOCS**: Further develop rules for AI. ([7492096a](https://github.com/mathrunet/flutter_masamune/commit/7492096a68db3b69ec59c17032935e9e6c9c3683))
 - **DOCS**: Update purchase plugin documentation. ([989a0cc2](https://github.com/mathrunet/flutter_masamune/commit/989a0cc271da0e9b7164d6a12efa01db1c87871d))
 - **DOCS**: Update location and google_map plugin documentation. ([055b0adb](https://github.com/mathrunet/flutter_masamune/commit/055b0adb1b8a00cdc96e32dd42459c6d5bcbb52a))
 - **DOCS**: Add remote notification plugin documentation. ([afd98117](https://github.com/mathrunet/flutter_masamune/commit/afd9811762d9fbfe39edab4187d84d71470cfce0))
 - **DOCS**: Plugin documentation maintenance. ([fbad27dc](https://github.com/mathrunet/flutter_masamune/commit/fbad27dc8347acd3c95b84ce654fd03efc18d754))
 - **DOCS**: Add plugin documentation. ([7d4ef248](https://github.com/mathrunet/flutter_masamune/commit/7d4ef24846878750afe3d9a97779c6491bd27a39))
 - **DOCS**: Documentation. ([7123b178](https://github.com/mathrunet/flutter_masamune/commit/7123b1786a526dc48870ed42e972add441230d26))
 - **DOCS**: Add missing class. ([66e60263](https://github.com/mathrunet/flutter_masamune/commit/66e60263373740b43f721e1573b3db4dc7ca6ad0))
 - **DOCS**: Organize the katana_ui documentation. ([11b26164](https://github.com/mathrunet/flutter_masamune/commit/11b26164bdf412159b1de7315844981c991d922f))
 - **DOCS**: Add multiple agents. ([8fba423b](https://github.com/mathrunet/flutter_masamune/commit/8fba423bd692f19596c57ba55399970010dc6878))
 - **DOCS**: Addendum to the form documentation. ([af10830b](https://github.com/mathrunet/flutter_masamune/commit/af10830b63c6c5ffc48df30bda3901d713beb198))
 - **DOCS**: Change the comment for FormTextField. ([2829328c](https://github.com/mathrunet/flutter_masamune/commit/2829328c1f922bf642f5f5f6576f2deaff4be37f))
 - **DOCS**: Apply various agent settings to other agents. ([1de38ba4](https://github.com/mathrunet/flutter_masamune/commit/1de38ba45382cdb07c29b557545eef6d55bccb5f))
 - **DOCS**: Add katana.yaml configuration to purchase documentation. ([0ba5ee12](https://github.com/mathrunet/flutter_masamune/commit/0ba5ee12ac6c2b06aee458d59ff1c5da0bcd538d))

## 3.7.1

 - **FIX**: Add path. ([5461b884](https://github.com/mathrunet/flutter_masamune/commit/5461b884ef9819ca6d41857e88315b0e33705e39))

## 3.7.0

 - **FIX**: Please delete it because double quotation marks are included. ([d23a6b52](https://github.com/mathrunet/flutter_masamune/commit/d23a6b522dda2d85cf815a96ec58c2a9fe5e3e23))
 - **FIX**: Copy the configuration file during a store build. ([b629e1d5](https://github.com/mathrunet/flutter_masamune/commit/b629e1d561d0526667281f7402895e4325cbc9ab))
 - **FIX**: Bug fix. ([251860c0](https://github.com/mathrunet/flutter_masamune/commit/251860c0b2f5c31c25c9d3fc784fe279fa010ae2))
 - **FEAT**: Add flavor command. ([4f86ebb9](https://github.com/mathrunet/flutter_masamune/commit/4f86ebb96b5de18730836c202eee5f4f319e4d7b))
 - **FEAT**: Supports dart_defines files. ([0f96c304](https://github.com/mathrunet/flutter_masamune/commit/0f96c304985c9d5a152fdc012f3c9d7a4ecec7b5))
 - **DOCS**: Add comment. ([273cae58](https://github.com/mathrunet/flutter_masamune/commit/273cae58c8778afd88734a78e1b783777a285089))

## 3.6.9

 - **FIX**: Retry the iOS platform download. ([549b879c](https://github.com/mathrunet/flutter_masamune/commit/549b879cf9aab2718c8468499654893ac42981ad))

## 3.6.8

 - **FIX**: Resolve GitHub errors. ([2d562c2f](https://github.com/mathrunet/flutter_masamune/commit/2d562c2f9ae849cc4820e0579939270a48e1ddf7))

## 3.6.7

 - **FIX**: Add translation. ([21783b2f](https://github.com/mathrunet/flutter_masamune/commit/21783b2f7ceec7ab9e46a4421c4c65395a4c6bb9))

## 3.6.6

 - **FIX**: Add size check. ([14baab0b](https://github.com/mathrunet/flutter_masamune/commit/14baab0b2d03346e097d01300978d281af7fb534))

## 3.6.5

 - **FIX**: Changes to storage rules. ([c6057549](https://github.com/mathrunet/flutter_masamune/commit/c60575495f337fc52d3329748eefbfb328da575a))

## 3.6.4

 - **FIX**: Skip if the test directory does not exist. ([271df10d](https://github.com/mathrunet/flutter_masamune/commit/271df10d557e75a0317cab1157a2f13c205e0d27))
 - **FIX**: Made PlatformInfo globally available. ([02451a0f](https://github.com/mathrunet/flutter_masamune/commit/02451a0fc235fc173f2c8a01e0434f6e4bdef7cf))

## 3.6.3

 - Update a dependency to the latest release.

## 3.6.2

 - **FIX**: Package update. ([0c24ea94](https://github.com/mathrunet/flutter_masamune/commit/0c24ea9444e019b80146018ee8c88c80e653bf44))

## 3.6.1

 - **FIX**: Installed FlutterFire. ([7236336f](https://github.com/mathrunet/flutter_masamune/commit/7236336f82852959e4cd50d7f4d502f7f11fc6aa))

## 3.6.0

 - **FIX**: Supports ClaudeCode's Max Plan. ([11fec8a1](https://github.com/mathrunet/flutter_masamune/commit/11fec8a147b90ad6a10f99744d55081cdffcc763))
 - **FEAT**: Support for MaxPlan by ClaudeCode. ([140fa681](https://github.com/mathrunet/flutter_masamune/commit/140fa681126e7e3bede9c9b0d4b969dc69b84c9e))

## 3.5.5

 - **FIX**: Remove Deprecated. ([67a254a8](https://github.com/mathrunet/flutter_masamune/commit/67a254a8b4e6d89e58aaae548b441fe945ccb447))
 - **FIX**: Fix imports for deleted packages. ([d7e54897](https://github.com/mathrunet/flutter_masamune/commit/d7e5489731460a7e2040f24cb411e423a4077c93))
 - **FIX**: Enabled GitHub login. ([1872e96d](https://github.com/mathrunet/flutter_masamune/commit/1872e96d206377251220cf78a320e3e0859a4d84))
 - **FIX**: Make UsCentral default. ([fd4eb5ad](https://github.com/mathrunet/flutter_masamune/commit/fd4eb5ad74a9109c566c342b3753b743722c2daf))

## 3.5.4

 - **FIX**: Bug fix in build.yaml. ([9e6ac559](https://github.com/mathrunet/flutter_masamune/commit/9e6ac559bcef651562cb32f257c7af46a780b297))
 - **FIX**: Delete, as saving to a temporary file is dangerous. ([04c8bdc9](https://github.com/mathrunet/flutter_masamune/commit/04c8bdc912a0d7e7647fdaaa620506b326c7fe93))

## 3.5.3

 - **FIX**: Delete, as saving to a temporary file is dangerous. ([04c8bdc9](https://github.com/mathrunet/flutter_masamune/commit/04c8bdc912a0d7e7647fdaaa620506b326c7fe93))

## 3.5.2

 - **FIX**: Various upgrades. ([05d3decc](https://github.com/mathrunet/flutter_masamune/commit/05d3decc391ddfc22fe83f2fe528fe4b15e82b45))
 - **FIX**: Decided to temporarily move pubspec_overrides.yaml. ([2e880b84](https://github.com/mathrunet/flutter_masamune/commit/2e880b842fda62aad18153bf7015406512b8afd2))

## 3.5.1

 - **FIX**: Add translation. ([5857cead](https://github.com/mathrunet/flutter_masamune/commit/5857ceadde8ad8aaeed5cf63e3e180de3704c0ff))
 - **FIX**: Added the ability to specify the Yaml version. ([f33f7cc2](https://github.com/mathrunet/flutter_masamune/commit/f33f7cc2eff3336f4e97a1d468b04562ca47425e))
 - **FIX**: Fixed an issue where Localization failed to build properly. ([b15b4815](https://github.com/mathrunet/flutter_masamune/commit/b15b481568a8ea2a98c2fd4f595aa96f43823993))

## 3.5.0

 - **FIX**: Add a newline at the end. ([34e29229](https://github.com/mathrunet/flutter_masamune/commit/34e2922958f466781f0e8bf4b80f744bd9208601))
 - **FIX**: Add Claude and Cursor to Docs. ([a5f9332f](https://github.com/mathrunet/flutter_masamune/commit/a5f9332fd370fa8dd66fda0d433eccdcfc52940b))
 - **FIX**: Fix the error in the initial command. ([d8c2a723](https://github.com/mathrunet/flutter_masamune/commit/d8c2a7238c2d3c9f228e1e6160e689b64e1a7e08))
 - **FIX**: Escaping has been made stricter. ([8bf5cb42](https://github.com/mathrunet/flutter_masamune/commit/8bf5cb42e89c82b676a60c586dce95ea8075d655))
 - **FIX**: Add environment.json. ([f94a61d1](https://github.com/mathrunet/flutter_masamune/commit/f94a61d1c311ce19e155b103e9db27501086ddcb))
 - **FIX**: Platform bug fixes. ([017f0f3b](https://github.com/mathrunet/flutter_masamune/commit/017f0f3b6f631484351d657bd9f2292b4aa32174))
 - **FIX**: Fixed a bug where folders are not automatically created. ([5ed11e36](https://github.com/mathrunet/flutter_masamune/commit/5ed11e362ee20b6824dcd701f28e44d06143c6bd))
 - **FIX**: Enabled the workflow to run during PR reviews as well, using a PAT. ([6a1b543f](https://github.com/mathrunet/flutter_masamune/commit/6a1b543fb6ae01ac113ae03e3a87ceda1e4d5c31))
 - **FEAT**: Add Localize command. ([1b535d4a](https://github.com/mathrunet/flutter_masamune/commit/1b535d4afaa62c2526f0faa59cb3748875c898b4))
 - **FEAT**: Added YamlLocalize feature. ([3fe6488e](https://github.com/mathrunet/flutter_masamune/commit/3fe6488e06f968e2779b0150a6296dbdb2b5391d))
 - **FEAT**: Add settings for Cursor. ([f6630ee4](https://github.com/mathrunet/flutter_masamune/commit/f6630ee492da3df4dc5c395303a73f9ba1fe7134))

## 3.4.2

 - **FIX**: Commit bug fix. ([763bf432](https://github.com/mathrunet/flutter_masamune/commit/763bf4325ef36429c8ac144daa226e6aade208e2))

## 3.4.1

 - **FIX**: I started checking file paths using the `code` command. ([c5c4dc0c](https://github.com/mathrunet/flutter_masamune/commit/c5c4dc0c40f6814fdabca13be5100569d028407f))

## 3.4.0

 - **FEAT**: Add issue template. ([490786a7](https://github.com/mathrunet/flutter_masamune/commit/490786a7ae8aef20c4c8b0fd7e7b9f8a10c7a391))

## 3.3.2

 - **FIX**: Pull Request specification change. ([03cde22b](https://github.com/mathrunet/flutter_masamune/commit/03cde22b9145eec458231a5a77a775bdefcd269b))

## 3.3.1

 - **FIX**: Fix Pull Request. ([defdeb40](https://github.com/mathrunet/flutter_masamune/commit/defdeb40465d203a6b7532ec88a5167fe63bc523))

## 3.3.0

 - **FEAT**: Add a new command for git. ([2502f991](https://github.com/mathrunet/flutter_masamune/commit/2502f9918ddc6b0b699bd1071c8a7d1c847eeab8))

## 3.2.3

 - **FIX**: Modify to report error termination. ([b9805dd4](https://github.com/mathrunet/flutter_masamune/commit/b9805dd4ed0097252239c21dc3540f4c09877582))

## 3.2.2

 - **FIX**: Ensured that tests always run in a Linux environment. ([5f42255c](https://github.com/mathrunet/flutter_masamune/commit/5f42255c6dfbfc819f014b0d1b03af944ca5a485))

## 3.2.1

 - **FIX**: Support for Golden tests within GitHub Actions. ([f331d6d0](https://github.com/mathrunet/flutter_masamune/commit/f331d6d0a867055597772f08911330411587c841))

## 3.2.0

 - **FEAT**: Add katana test run. ([f6b9ca5f](https://github.com/mathrunet/flutter_masamune/commit/f6b9ca5f22b89735ca5195ba849c706f1aaafd5c))

## 3.1.1

 - **FIX**: Fixed bug where target is not recognized properly. ([150c62cb](https://github.com/mathrunet/flutter_masamune/commit/150c62cbe532296af6ee1f14950dc1cd4db29972))

## 3.1.0

 - **REFACTOR**: Handle strict Lint. ([361a632a](https://github.com/mathrunet/flutter_masamune/commit/361a632a5807d95cdde8f42f82e8b9a3dfbd36e3))
 - **REFACTOR**: Fix Lint issues more strictly. ([f5a782d9](https://github.com/mathrunet/flutter_masamune/commit/f5a782d91267f1407f74778205a47fee9624110a))
 - **FIX**: Corrected incorrect command. ([a7841a25](https://github.com/mathrunet/flutter_masamune/commit/a7841a25697a3a4016de290d5a3525c7bb904f07))
 - **FIX**: Fix the bug in Build.yaml. ([123a10ee](https://github.com/mathrunet/flutter_masamune/commit/123a10eeac0db40f027d20332882536d7bea9558))
 - **FIX**: Enabled model assignment. ([f6bf2e69](https://github.com/mathrunet/flutter_masamune/commit/f6bf2e6976bc2bf06eb27ffc85becd5fce5799a2))
 - **FIX**: Test bug fix. ([19b785ad](https://github.com/mathrunet/flutter_masamune/commit/19b785ad496be58dcdbcc3d6bd90fc9900a3decc))
 - **FIX**: Disable use_build_context_synchronously. ([11f0b9ec](https://github.com/mathrunet/flutter_masamune/commit/11f0b9ecd6f2d83a423d2be79c3bc0a6368c727a))
 - **FIX**: Change `use_build_context_synchronously` to warning. ([cb28b9a1](https://github.com/mathrunet/flutter_masamune/commit/cb28b9a129ef676d2684b311433fd1fd726d392b))
 - **FEAT**: Add StatusCheck workflow. ([1ef4eb59](https://github.com/mathrunet/flutter_masamune/commit/1ef4eb5906e7b7a3e239a4714857f620725957d3))
 - **FEAT**: Implementation of ClaudeCodeActions. ([bfdb0594](https://github.com/mathrunet/flutter_masamune/commit/bfdb0594a5eb0d25b5645fdf410b31377f138a5e))
 - **DOCS**: Fixes around Claude. ([f9550183](https://github.com/mathrunet/flutter_masamune/commit/f9550183e2309432569716890daf11b230ca69e9))
 - **DOCS**: Add AI documentation. ([72cd0b1d](https://github.com/mathrunet/flutter_masamune/commit/72cd0b1da9c03ebf6d3127d073a551039044a783))

## 3.0.2

 - **FIX**: Test code fix. ([6f159bd1](https://github.com/mathrunet/flutter_masamune/commit/6f159bd1efb6405eb50a2a74a6ca3b4bacdba9c2))

## 3.0.1

 - **FIX**: Supports Clock. ([cf921b20](https://github.com/mathrunet/flutter_masamune/commit/cf921b2085f4f50e0cb46f2f29735b313febf450))

## 3.0.0

 - Version update to further evolve as an AI-friendly Flutter Framework.

 - **REFACTOR**: Set linting strictly. ([3d3c9e7c](https://github.com/mathrunet/flutter_masamune/commit/3d3c9e7c3b6901faf76f1b3b5b40ea518f319eb4))
 - **REFACTOR**: Apply strict Lint. ([79dfd383](https://github.com/mathrunet/flutter_masamune/commit/79dfd3830287b30c75e954e073b09c5c12fb74ed))
 - **REFACTOR**: Address strict Lints. ([4206ea6b](https://github.com/mathrunet/flutter_masamune/commit/4206ea6bcd737eb912ef7e997d14cecad06a6f3e))
 - **FEAT**: Added testing mechanism. ([25e60cbc](https://github.com/mathrunet/flutter_masamune/commit/25e60cbc61c9cf1f6a24bf43f61e5f456930e0f2))
 - **DOCS**: Ensured DartDoc is always included. ([1b816454](https://github.com/mathrunet/flutter_masamune/commit/1b8164542f2939dd4d14cad2b89e3fa80a7332be))
 - **DOCS**: Add comment. ([16ce60eb](https://github.com/mathrunet/flutter_masamune/commit/16ce60ebc706bcbf5cf55b9591385eccd997f984))

## 2.42.0

 - **FEAT**: The call to Masamune's main.dart is now made via a package. ([984163b9](https://github.com/mathrunet/flutter_masamune/commit/984163b9c88ce558b4ccf8e70350de3b2fec3814))
 - **DOCS**: Prepare test items for each command. ([1967255e](https://github.com/mathrunet/flutter_masamune/commit/1967255ee85df9a279099cbeb7e80477fae935d9))
 - **DOCS**: Add Router implementation. ([8f4798d1](https://github.com/mathrunet/flutter_masamune/commit/8f4798d1aa0faee583cb35f0aa8cc7af357757ce))
 - **DOCS**: Separate Add and Edit in AI. ([36cf5764](https://github.com/mathrunet/flutter_masamune/commit/36cf5764c24cf0085d621a849f556e0d5bac5740))
 - **DOCS**: Add docs for compilation. ([3f4ecb5f](https://github.com/mathrunet/flutter_masamune/commit/3f4ecb5f53ca906fd9b28fae476f3c0fcebaade1))
 - **DOCS**: Improve UniversalUI Docs. ([6af8eb25](https://github.com/mathrunet/flutter_masamune/commit/6af8eb25fb710b97f1ebd9d7b92df35d6357d4b8))
 - **DOCS**: Adjust AIDocs for kanata_ui. ([059f5ce2](https://github.com/mathrunet/flutter_masamune/commit/059f5ce22ec956864dbe02a53440cce52b70578a))
 - **DOCS**: Form description complete. ([aca5f879](https://github.com/mathrunet/flutter_masamune/commit/aca5f8799828d2a90d4a9ddead0c75965b2b38c9))
 - **DOCS**: Revise the documentation up to form_password_builder. ([30f14254](https://github.com/mathrunet/flutter_masamune/commit/30f1425491499f46131900a60363f66294073ffa))

## 2.41.1

 - **DOCS**: FormMedia completed. ([5c53b0d9](https://github.com/mathrunet/flutter_masamune/commit/5c53b0d9f4ba719551a282267295d6a569402581))

## 2.41.0

 - **FIX**: Correct various documents. ([87fbe066](https://github.com/mathrunet/flutter_masamune/commit/87fbe06643f6e2c14765f00848a444c3cce1bec0))
 - **FIX**: Modify Form's AIDocs. ([bfa4af67](https://github.com/mathrunet/flutter_masamune/commit/bfa4af674f5a3d5e7868c4da43adcf3bc30a8531))
 - **FEAT**: Change Cursor-specific documentation to general AI documentation. ([e5d7ec71](https://github.com/mathrunet/flutter_masamune/commit/e5d7ec7107a12ae75213811365bf7dc5c490ca46))

## 2.40.3

 - **FIX**: Add command for snippets. ([dec7b515](https://github.com/mathrunet/flutter_masamune/commit/dec7b515d13843d3e1845b5c3af1d496cdf7db85))
 - **FIX**: Add snippet functionality. ([89a43e44](https://github.com/mathrunet/flutter_masamune/commit/89a43e44df59d43b2af171eadaabd55cf5770f70))

## 2.40.2

 - **FIX**: Corrected the import syntax. ([afd4b79a](https://github.com/mathrunet/flutter_masamune/commit/afd4b79a3e853cc082c1e45eb3c4a8d515cc8a3f))

## 2.40.1

 - **FIX**: Fixed an issue with the generated file names. ([b63f9f23](https://github.com/mathrunet/flutter_masamune/commit/b63f9f23b0481d3cf1ea88be6f7b890e2a98609e))
 - **FIX**: Fixed an issue with the generated file names. ([bc5aad3a](https://github.com/mathrunet/flutter_masamune/commit/bc5aad3a90a48ab4edf5752a5c38795b05a20630))

## 2.40.0

 - **FEAT**: Changed to also generate an options file when generating the Model CLI. ([fc5aa7f6](https://github.com/mathrunet/flutter_masamune/commit/fc5aa7f64a5940b44855baf57a9863a5559890c4))

## 2.39.0

 - **FEAT**: Add a command for Functions. ([dfb105b0](https://github.com/mathrunet/flutter_masamune/commit/dfb105b02e727841ec42d03e1ae91d3be77845b6))

## 2.38.9

 - **FIX**: Add BuildContext to toTile. ([00110e04](https://github.com/mathrunet/flutter_masamune/commit/00110e04d5dcaf93bdfef5166316d46c8ef9e155))
 - **FIX**: Fixed because necessary items were excluded. ([defe0cf4](https://github.com/mathrunet/flutter_masamune/commit/defe0cf4e5eaac0502bd527c473b052884b6176d))
 - **FIX**: Fixed a bug where the Firebase plugin was mixed in for testing. ([c7f2dc2e](https://github.com/mathrunet/flutter_masamune/commit/c7f2dc2e7aba490d00e67e72b35717668efe12b3))
 - **FIX**: Modify FirebaseMessaging initial settings. ([8ecf153c](https://github.com/mathrunet/flutter_masamune/commit/8ecf153cb488964b9de005d2ec94a60b0ad87559))

## 2.38.8

 - Update a dependency to the latest release.

## 2.38.7

 - Update a dependency to the latest release.

## 2.38.6

 - Update a dependency to the latest release.

## 2.38.5

 - **FIX**: Add items to skip in Stripe. ([9624ee7b](https://github.com/mathrunet/flutter_masamune/commit/9624ee7bdef8185ed335d3f87cab3b3083f53293))
 - **FIX**: Add missing questions. ([888f438a](https://github.com/mathrunet/flutter_masamune/commit/888f438a9d9d68a0027f30a2de18aa4f17427df4))

## 2.38.4

 - **FIX**: Fixed local_notification settings not being reflected properly. ([ecc6b87e](https://github.com/mathrunet/flutter_masamune/commit/ecc6b87ec05a65eba9f3cd5f0ee61b10b943fb0f))

## 2.38.3

 - **DOCS**: Add Github badge. ([f43beb54](https://github.com/mathrunet/flutter_masamune/commit/f43beb54ebcbac9c24233bbae139fbb8ac87cb6a))
 - **DOCS**: Up-to-date changes around SNS. ([de4980a9](https://github.com/mathrunet/flutter_masamune/commit/de4980a99c46835ab2558591a81debe00856163a))

## 2.38.2

 - **FIX**: Apply import sorter. ([1a8cea80](https://github.com/mathrunet/flutter_masamune/commit/1a8cea80fd718883bc7871bf27d9e99e77cf3ca3))

## 2.38.1

 - **FIX**: Added icon setting item to LocalNotification. ([4b1e65db](https://github.com/mathrunet/flutter_masamune/commit/4b1e65db7a925aa87c2fffda55857a6a2a28692a))

## 2.38.0

 - **FIX**: More Kotlin settings. ([85e0c51a](https://github.com/mathrunet/flutter_masamune/commit/85e0c51a435acad68c9abef66e3696979f979e23))
 - **FIX**: Fixed code changes around Android. ([92419a57](https://github.com/mathrunet/flutter_masamune/commit/92419a579457e8f143e4bf657d34b4e4d1cbfcfb))
 - **FEAT**: Kotlin support. ([a678045b](https://github.com/mathrunet/flutter_masamune/commit/a678045b98ebdadf64e0efefe5b9c7bfa6fca3ff))

## 2.37.0

 - **FIX**: Support for build.gradle.kts. ([33824c57](https://github.com/mathrunet/flutter_masamune/commit/33824c57d0b75f9690ef1d73c595c043cae887ee))
 - **FEAT**: Support for gradle.kts. ([9ef48b4c](https://github.com/mathrunet/flutter_masamune/commit/9ef48b4cb5eabab495e7050520a8c472f0ae9667))

## 2.36.2

 - **FIX**: Freezed Migration. ([9b040235](https://github.com/mathrunet/flutter_masamune/commit/9b04023582b87c09215976ab7bcefc1428f0fcb3))

## 2.36.1

 - **FIX**: Added command for package creation. ([2eb6aa92](https://github.com/mathrunet/flutter_masamune/commit/2eb6aa920f1093356060082c23282fbfc6079759))

## 2.36.0

 - **FEAT**: Change ID. ([c5883683](https://github.com/mathrunet/flutter_masamune/commit/c588368319424d419f6c9e249162ea1f6c8872d2))

## 2.35.4

 - **FIX**: Addition of debug flags for AppCheck. ([964355c7](https://github.com/mathrunet/flutter_masamune/commit/964355c7cafbd3bb82a44675d911185fd3aeb88a))

## 2.35.3

 - **FIX**: Fixed a bug that prevented builds from being performed properly. ([feb19e29](https://github.com/mathrunet/flutter_masamune/commit/feb19e29b8a75a5faed24cd9d92f9c0cdde4f881))

## 2.35.2

 - **FIX**: Changed to add AppleSignIn for Firebase. ([a6994f8d](https://github.com/mathrunet/flutter_masamune/commit/a6994f8d4fabad99e05ca40c66358865ce7ec08d))

## 2.35.1

 - **FIX**: Add Import. ([c287b76f](https://github.com/mathrunet/flutter_masamune/commit/c287b76f37d49d39c20cf95b777719c3e110e6fa))

## 2.35.0

 - **FIX**: Analytze error avoidance. ([ac10b28d](https://github.com/mathrunet/flutter_masamune/commit/ac10b28d9aee72164a720932e86bb86968e8892f))
 - **FEAT**: Add Log code. ([76afce93](https://github.com/mathrunet/flutter_masamune/commit/76afce93813bd1ab1a8c037d26520b7b18cb51b8))

## 2.34.0

 - **FIX**: Added setting to make vertex_ai available. ([bc809210](https://github.com/mathrunet/flutter_masamune/commit/bc80921062a8391651ef0baf97dce84c2affe04b))
 - **FEAT**: ModelTime and ModelTimestampRange, ModelDateRange, and ModelTimeRange were added. ([cc99233a](https://github.com/mathrunet/flutter_masamune/commit/cc99233a666adbf6c1dfa39d999ae9f50ffd94fc))

## 2.33.0

 - **FEAT**: FirebaseAppCheck made available. ([897c1170](https://github.com/mathrunet/flutter_masamune/commit/897c1170b8af2105e834e55872deabc6e8bd37c7))

## 2.32.0

 - **FIX**: Added RemoteConfig settings. ([18431d96](https://github.com/mathrunet/flutter_masamune/commit/18431d96c67b7fd000c1271e4fa07329710aed93))
 - **FIX**: Fixed Zip was not working. ([f6acb07c](https://github.com/mathrunet/flutter_masamune/commit/f6acb07ca975b1b4446dcd89eec82ff9b6ffd0d3))
 - **FEAT**: Changed the specification of runMasamuneApp. ([d4d7a0fa](https://github.com/mathrunet/flutter_masamune/commit/d4d7a0fa7819fb6a38da308bfc1cde4fc96470e9))

## 2.31.0

 - **FIX**: Correction of eslint. ([ef60a19d](https://github.com/mathrunet/flutter_masamune/commit/ef60a19dcd7cdb9ee1ba0399463a0424e2bb4727))
 - **FIX**: Match the output method of index.html on the Web to the latest version. ([332a5083](https://github.com/mathrunet/flutter_masamune/commit/332a50837982eee37e29a6126815662edae71807))
 - **FEAT**: Added forced updates and app reviews. ([96704a95](https://github.com/mathrunet/flutter_masamune/commit/96704a95fdc8e0d0bff67abba85026917e0c3e15))

## 2.30.5

 - **FIX**: Add gitignore. ([b3b7c953](https://github.com/mathrunet/flutter_masamune/commit/b3b7c953a90ff82186452f4cabed09dc0da205c1))

## 2.30.4

 - **FIX**: Removed Renderer because it can no longer be specified. ([880a6cda](https://github.com/mathrunet/flutter_masamune/commit/880a6cda6dfd322be1560547d7171bb09fd73ab6))

## 2.30.3

 - Update a dependency to the latest release.

## 2.30.2

 - **FIX**: Update to 3.29. ([f4e69b90](https://github.com/mathrunet/flutter_masamune/commit/f4e69b90dfd42d2d0e479250ab828c870b503bb0))

## 2.30.1

 - **FIX**: Corrected incorrect notation. ([80528099](https://github.com/mathrunet/flutter_masamune/commit/805280997772e2088bc2c4dd2cfb3f5a7fd01671))
 - **FIX**: Correction of globs. ([eede073f](https://github.com/mathrunet/flutter_masamune/commit/eede073f6cec573e193a19337f4eeb19b5d5f9d2))
 - **FIX**: Complex implementations are further divided into smaller pieces. ([7d6279d8](https://github.com/mathrunet/flutter_masamune/commit/7d6279d85fdb3796e6b462ee1306b71b48b8f007))
 - **FIX**: The plugin was not included, so I added it. ([8518d692](https://github.com/mathrunet/flutter_masamune/commit/8518d6928de3d16ae627ba165a8a31cf83c491e9))

## 2.30.0

 - **FIX**: Plugins added. ([e93ae3ca](https://github.com/mathrunet/flutter_masamune/commit/e93ae3ca52fdfcae7abda3dd5416e0b5d9a562e1))
 - **FIX**: Added implementation of Page. ([6faffcbd](https://github.com/mathrunet/flutter_masamune/commit/6faffcbd195124ed97c034c290e26a130373a744))
 - **FIX**: Plug-ins added. ([3fe1987d](https://github.com/mathrunet/flutter_masamune/commit/3fe1987d2d9059ad1668604795d9d88b5a2bb526))
 - **FIX**: Add flutter_widget. ([7e0d6b3a](https://github.com/mathrunet/flutter_masamune/commit/7e0d6b3a7d35c6a28a54178ea509120ef087de38))
 - **FIX**: Error resolved. ([2e5b3d45](https://github.com/mathrunet/flutter_masamune/commit/2e5b3d45cd0fb51c3ea88ef69817f68ad3d4072e))
 - **FIX**: Widget Design Documentation. ([f5b763c8](https://github.com/mathrunet/flutter_masamune/commit/f5b763c8677877461d62cf32a5ed6d1322216725))
 - **FIX**: Split Masamune documentation. ([c67f736a](https://github.com/mathrunet/flutter_masamune/commit/c67f736a86f1b54d9c1161732f475c6a7d7c688e))
 - **FIX**: Corrected the wording of the description. ([223e0c92](https://github.com/mathrunet/flutter_masamune/commit/223e0c9239cf8ec2044ebfc0d047aa5805ca19a9))
 - **FIX**: The table was not ready, so it was corrected. ([21d8f9f3](https://github.com/mathrunet/flutter_masamune/commit/21d8f9f363a53b2760150d58b6802dc3e4f70664))
 - **FIX**: Add forms. ([0b036f8d](https://github.com/mathrunet/flutter_masamune/commit/0b036f8d76ad627b6b3594181f0e45cb7fb8cbf2))
 - **FIX**: Added UI area. ([2d43c406](https://github.com/mathrunet/flutter_masamune/commit/2d43c406eb0cc962833334ed152038a9a62eff74))
 - **FIX**: Added UniversalUI. ([75ef1818](https://github.com/mathrunet/flutter_masamune/commit/75ef1818e30ab12753af0f3b3c641cac5c0b7c76))
 - **FIX**: Add PageType. ([d440d9bf](https://github.com/mathrunet/flutter_masamune/commit/d440d9bff64f3a176ef6a924b3693acf6c78c07e))
 - **FIX**: More documentation added. ([357a3065](https://github.com/mathrunet/flutter_masamune/commit/357a30656a19e677e4dfb512dd9d0d24b24a1f1e))
 - **FIX**: Prompt Correction. ([e82dc26e](https://github.com/mathrunet/flutter_masamune/commit/e82dc26eb7200e117dfbb3ba52c1532d393103d2))
 - **FIX**: Added about the type. ([1a12c2ff](https://github.com/mathrunet/flutter_masamune/commit/1a12c2ff5a89e89a5a3e47b8583980af7fa73186))
 - **FIX**: Add some ModelFieldValue. ([dfa93a44](https://github.com/mathrunet/flutter_masamune/commit/dfa93a44363a0c9ae9127dd19534323c42ef5809))
 - **FIX**: Fixes to MasamuneFramework. ([6257ec36](https://github.com/mathrunet/flutter_masamune/commit/6257ec3674619aee7d19f8937f682a350ca06026))
 - **FIX**: Added usage. ([167f159f](https://github.com/mathrunet/flutter_masamune/commit/167f159fb834e0b558d319883fd63fb7cbf0091d))
 - **FEAT**: Added view command. ([06f4d1e1](https://github.com/mathrunet/flutter_masamune/commit/06f4d1e14ba980dfb03aa8a3e86f680ab0ed5af8))
 - **FEAT**: Creating Code for AI. ([f5d3f807](https://github.com/mathrunet/flutter_masamune/commit/f5d3f8079158612447eca2db6819f486b61abe7a))

## 2.29.0

 - **FEAT**: CSAEs can now be added. ([340a3e0c](https://github.com/mathrunet/flutter_masamune/commit/340a3e0cf107a5a44ebc25b41fd31bbd6055bf99))

## 2.28.0

 - **FIX**: Fixed a bug that the test name was not displayed properly. ([da348364](https://github.com/mathrunet/flutter_masamune/commit/da3483643e3c4cb7ca2a90a17e7f6dbccfc12950))
 - **FEAT**: Modal can be created. ([08b75a4a](https://github.com/mathrunet/flutter_masamune/commit/08b75a4a1434b0af7f50672a54845b19ce5af5ff))

## 2.27.1

 - **FIX**: Fix changes_not_sent_for_review. ([127013ca](https://github.com/mathrunet/flutter_masamune/commit/127013caaf19fc21ef68b7abb946865f9e83f30e))
 - **FIX**: DataConnect was excluded from the analyzer. ([b1e310d8](https://github.com/mathrunet/flutter_masamune/commit/b1e310d8f5573638d99191d9708f8f7385a97409))

## 2.27.0

 - **FEAT**: Added user deletion function. ([58153f92](https://github.com/mathrunet/flutter_masamune/commit/58153f921f1f520839f9c644c375f6c6e7680eed))

## 2.26.2

 - **FIX**: Enhance AndroidManifestQueryType with category support. ([8a8244ed](https://github.com/mathrunet/flutter_masamune/commit/8a8244ede53c0ea8d9aa67709d3c68476756b10f))
 - **FIX**: Correct regex group reference in GradleLoadProperties to improve property loading functionality. ([d663b446](https://github.com/mathrunet/flutter_masamune/commit/d663b4461c7c6ce4c6374a2ecd19f38205754695))

## 2.26.1

 - **FIX**: Added the ability to specify the location of text for simple icons. ([37ab4b40](https://github.com/mathrunet/flutter_masamune/commit/37ab4b406d4bf5a3b1961fd50550af5c0cdfb563))

## 2.26.0

 - **FIX**: Fixed a bug that prevented Firebase init from working. ([38ccfd18](https://github.com/mathrunet/flutter_masamune/commit/38ccfd187093e30bfc8d18bcfe51fac3112a1ee3))
 - **FEAT**: made masamune_model_firestore_builder available. ([c836a47b](https://github.com/mathrunet/flutter_masamune/commit/c836a47b4f77a3f3fa69323ff3f3018f45f58e36))

## 2.25.2

 - **FIX**: Fixed a bug that caused Functions folders to be generated when they were not needed. ([9b9ff057](https://github.com/mathrunet/flutter_masamune/commit/9b9ff057e373f5a4ff4ec85e86210cc403b99c0e))

## 2.25.1

 - **FIX**: Fixed an error when downgrading. ([ae488def](https://github.com/mathrunet/flutter_masamune/commit/ae488def3d9c26f974f016e987ca7d9a65a7551c))

## 2.25.0

 - **FIX**: Update on flutter_lints. ([698a5845](https://github.com/mathrunet/flutter_masamune/commit/698a584541e257a3d1f7daad4f0b98ce8aca66d7))
 - **FIX**: Addition of Eslintrc settings. ([1dc653a4](https://github.com/mathrunet/flutter_masamune/commit/1dc653a4f4b44b334dc9b7ecc0a5c142837727b6))
 - **FIX**: Added the ability to automatically create icons. ([0e7bb4b1](https://github.com/mathrunet/flutter_masamune/commit/0e7bb4b1cc5387066760b24efa37dce2effa9fe5))
 - **FIX**: Fixed a bug that KeyProperties was not applied. ([cd81a1b3](https://github.com/mathrunet/flutter_masamune/commit/cd81a1b359126824b523ce8a63c5204af0890a90))
 - **FEAT**: Maintenance of server-side test code. ([7dd95a03](https://github.com/mathrunet/flutter_masamune/commit/7dd95a03784802566bf06f9832231ce41391883d))

## 2.24.3

 - **FIX**: Resize screenshots. ([81d33d5b](https://github.com/mathrunet/flutter_masamune/commit/81d33d5be9ce6875caa29b403bb8d6f819c95996))

## 2.24.2

 - **FIX**: Added the ability to add index pages to TermsAndPolicy. ([8016e49c](https://github.com/mathrunet/flutter_masamune/commit/8016e49cd7cf4644b02316913ed7ef8d787813c5))
 - **FIX**: It is all concentrated in the command method. ([21fde356](https://github.com/mathrunet/flutter_masamune/commit/21fde3564c7eab8a2f88333b435fba25e5bc358e))

## 2.24.1

 - **FIX**: Fixed a bug in the Working Directory. ([38601f58](https://github.com/mathrunet/flutter_masamune/commit/38601f58a396f5ac65b7e120b617a8f39e7a7427))

## 2.24.0

 - **FIX**: Added the ability to specify the database with respect to FirestoreTriggered. ([ced9e82d](https://github.com/mathrunet/flutter_masamune/commit/ced9e82d0f043b52d72cc4fb714da0991900da3a))
 - **FEAT**: Added Action for DataConnect. ([051be1a5](https://github.com/mathrunet/flutter_masamune/commit/051be1a52f2bfd09851e55fca0cbac8e1ccae7b8))

## 2.23.7

 - **FIX**: ModelAdapter modifications. ([fab8e955](https://github.com/mathrunet/flutter_masamune/commit/fab8e955286893d600acbf1f183e51201d2f90cc))
 - **FIX**: Fixed linter error. ([30645610](https://github.com/mathrunet/flutter_masamune/commit/30645610fc5427e0519ce26938bf0d1725c7991c))
 - **FIX**: Fix typo. ([cc7e0483](https://github.com/mathrunet/flutter_masamune/commit/cc7e04838ae1f34bf760800c1b958f2a84f43989))

## 2.23.6

 - **FIX**: Added camera audio settings. ([78fcffb3](https://github.com/mathrunet/flutter_masamune/commit/78fcffb3afe4a524aa39f0544592cc00cce16a54))
 - **FIX**: Upgrade actions/upload-artifact version. ([91071d13](https://github.com/mathrunet/flutter_masamune/commit/91071d13ef52b0cd49837fd60cb2296512ba9184))

## 2.23.5

 - **FIX**: Fixed a bug in manifest creation. ([a6a7f2de](https://github.com/mathrunet/flutter_masamune/commit/a6a7f2dea6072166e661ff781fec4097edbe5ad9))
 - **FIX**: Added permissions to Picker to use the camera. ([16666d8f](https://github.com/mathrunet/flutter_masamune/commit/16666d8f3b5ccd8592591299df4ec7fb138998d2))

## 2.23.4

 - **FIX**: Addition of Firebase trigger server script creation. ([00a3ae85](https://github.com/mathrunet/flutter_masamune/commit/00a3ae85ed6a15a0f7c3f6e10fd612f6969430a2))
 - **FIX**: Bug fix. ([5f22b196](https://github.com/mathrunet/flutter_masamune/commit/5f22b19604f1b5d132ff9d7923b7f604b50fddd6))

## 2.23.3

 - **FIX**: Add att. ([b8d0f86f](https://github.com/mathrunet/flutter_masamune/commit/b8d0f86f07584ad116eba5e3bb43dc457a60bcf7))

## 2.23.2

 - **FIX**: Modifications around Gradle's CompileSDK. ([05a95ac0](https://github.com/mathrunet/flutter_masamune/commit/05a95ac086c8186b2ef30ab0d1e9a711140d2185))

## 2.23.1

 - **FIX**: Modified GPT4 model. ([b74110ec](https://github.com/mathrunet/flutter_masamune/commit/b74110eca2af7cbda4055ee8e5af710f0cad22d1))

## 2.23.0

 - **FEAT**: Added automatic review function. ([3e010952](https://github.com/mathrunet/flutter_masamune/commit/3e010952daf9f9882d095427730ec2276e8b19a3))

## 2.22.4

 - **FIX**: Support for Gradle changes in Android. ([61b3ee0d](https://github.com/mathrunet/flutter_masamune/commit/61b3ee0da23c5491387dabaa6ab53f1111642517))

## 2.22.3

 - **FIX**: Firebase can now be initialized. ([7c247af3](https://github.com/mathrunet/flutter_masamune/commit/7c247af3350a2644dfd0d585a990752818a7351a))

## 2.22.2

 - **FIX**: Corresponds to changes in AndroidGradle specifications. ([a5086ff0](https://github.com/mathrunet/flutter_masamune/commit/a5086ff0fe8fb50b5eb6cc44d515d2c407497ff2))

## 2.22.1

 - **FIX**: When there is no cer, it goes through. ([91a3f4b8](https://github.com/mathrunet/flutter_masamune/commit/91a3f4b8b1a9410b0bb6e0c0a541a9f507de5ba0))

## 2.22.0

 - **FEAT**: Added commands around Cer. ([ae0b0477](https://github.com/mathrunet/flutter_masamune/commit/ae0b047709ac4d6f3d0589747c9baf6840923545))

## 2.21.6

 - **FIX**: Support for changes in spreadsheet URLs. ([182034d8](https://github.com/mathrunet/flutter_masamune/commit/182034d80e6f1563d372ba994bbc03710b7e3f44))

## 2.21.5

 - **FIX**: Additional camera features. ([678cb701](https://github.com/mathrunet/flutter_masamune/commit/678cb701fb02081b9bc95adaf5a259633c1a35ba))

## 2.21.4

 - **FIX**: Change document path. ([6a106125](https://github.com/mathrunet/flutter_masamune/commit/6a106125e7f4dabacabf5529c5de4744615f1285))
 - **FIX**: Remove spaces due to errors. ([c1bf2f19](https://github.com/mathrunet/flutter_masamune/commit/c1bf2f198e9dfc168e5e2a02760b1ef6c41935b7))

## 2.21.3

 - **FIX**: Update Pakcages. ([71a244da](https://github.com/mathrunet/flutter_masamune/commit/71a244da130fb76cbed6ca88cf0128f99d258574))

## 2.21.2

 - **FIX**: Fixed a bug that caused a blank screen during HotRestart. ([108d3681](https://github.com/mathrunet/flutter_masamune/commit/108d3681de9b3800c24c2aeb92ec0aac503888fe))

## 2.21.1

 - **FIX**: katana pub upgrade to pod. ([3063a334](https://github.com/mathrunet/flutter_masamune/commit/3063a33482ec62086de51d9d9e72a4460645624f))

## 2.21.0

 - **FIX**: Fixed StripStyle for Agora. ([b720cc41](https://github.com/mathrunet/flutter_masamune/commit/b720cc41e05806b1bbc7b9c2f3d5b2a93ec07cfc))
 - **FEAT**: Added LocalNotification. ([d458f2e0](https://github.com/mathrunet/flutter_masamune/commit/d458f2e0fc7f233c987a59c8b46f0d52a83117b5))

## 2.20.1

 - Update a dependency to the latest release.

## 2.20.0

 - **FEAT**: Added Exception command. ([7de91e0d](https://github.com/mathrunet/flutter_masamune/commit/7de91e0d9b06e5ff6cb56cc9d90976afd65c7315))

## 2.19.7

 - **FIX**: Agora's authorization measures. ([1907a431](https://github.com/mathrunet/flutter_masamune/commit/1907a431558448cea891bc2dcc070e2538f3f680))

## 2.19.6

 - Update a dependency to the latest release.

## 2.19.5

 - **FIX**: Include Linter. ([466b5147](https://github.com/mathrunet/flutter_masamune/commit/466b51474e24ec09d9c90271d04cba15f409c38f))

## 2.19.4

 - **FIX**: Fixed a bug in create. ([0453c740](https://github.com/mathrunet/flutter_masamune/commit/0453c7406c1c174779bcdb7ff14059be00ed5c82))

## 2.19.3

 - **DOCS**: Match comments to current model. ([c831d415](https://github.com/mathrunet/flutter_masamune/commit/c831d415105b80766c767b796b5b8641f69c66e3))

## 2.19.2

 - **FIX**: Fixed an occasional error bug. ([b23b54b7](https://github.com/mathrunet/flutter_masamune/commit/b23b54b7af7026608c1732e18c30e97e32dd9832))

## 2.19.1

 - **FIX**: Fixed package at create. ([c2a9a5b9](https://github.com/mathrunet/flutter_masamune/commit/c2a9a5b90e9e70aee6d10e7df6464000a475d1b4))
 - **FIX**: Package Update. ([a3d13da7](https://github.com/mathrunet/flutter_masamune/commit/a3d13da7158e694342aec93b935800e13b5d866c))

## 2.19.0

 - **FEAT**: Added Animate. ([72d7f0c0](https://github.com/mathrunet/flutter_masamune/commit/72d7f0c05ef5cac41a158adf43675ad9ddbcacd3))

## 2.18.9

 - **DOCS**: Corrected comment. ([6859bcbb](https://github.com/mathrunet/flutter_masamune/commit/6859bcbbf0a5ccc0f08452d94538f3265a240b17))

## 2.18.8

 - **FIX**: add PrivacyManifest support. ([da71970b](https://github.com/mathrunet/flutter_masamune/commit/da71970b1eaf7fc0f52a4e248065c93bf7610138))

## 2.18.7

 - **FIX**: Skip if no package is available. ([d26a33c7](https://github.com/mathrunet/flutter_masamune/commit/d26a33c7c1b70729c91fffd15b92a257e10c09d0))

## 2.18.6

 - Update a dependency to the latest release.

## 2.18.5

 - **FIX**: Java version can be specified in Android. ([9b9cbc60](https://github.com/mathrunet/flutter_masamune/commit/9b9cbc604af65a1254d114189b3f2d166dcc1ed2))

## 2.18.4

 - Update a dependency to the latest release.

## 2.18.3

 - **FIX**: Package upgrade. ([aa9f1982](https://github.com/mathrunet/flutter_masamune/commit/aa9f1982aa2111eade4b66b21b7facb7ef567b06))

## 2.18.2

 - **FIX**: Command acceleration. ([ea270c9d](https://github.com/mathrunet/flutter_masamune/commit/ea270c9d632921a1c63507f5482811f726738e62))

## 2.18.1

 - **FIX**: MasamuneTest is placed by default. ([7944c50b](https://github.com/mathrunet/flutter_masamune/commit/7944c50b2aa1cd176c69ee5844d976366eae3ca9))

## 2.18.0

 - **FEAT**: When creating the code, the test code was created together if necessary. ([d4909891](https://github.com/mathrunet/flutter_masamune/commit/d49098918aeca92330fa47610107580292c9406a))

## 2.17.5

 - **FIX**: Path setting. ([f7474bac](https://github.com/mathrunet/flutter_masamune/commit/f7474baca34041f52cd74bb4ffece5639a58d25f))

## 2.17.4

 - **FIX**: Camera permissions were not included, so I added them. ([c371a041](https://github.com/mathrunet/flutter_masamune/commit/c371a04190396f0e1ec1c76101d1edfb7c9b06cc))

## 2.17.3

 - **FIX**: Fixed to not include .fvm in Zip. ([bf6c9b15](https://github.com/mathrunet/flutter_masamune/commit/bf6c9b157af3e1267ed14651d6c5718328f82832))

## 2.17.2

 - **FIX**: Fixed a bug with = in the .env value. ([7187d984](https://github.com/mathrunet/flutter_masamune/commit/7187d9842ecbefbbaa121a9ffc0c66a24d63a08f))

## 2.17.1

 - **FIX**: autoVerify=true is now given. ([f82d8b0e](https://github.com/mathrunet/flutter_masamune/commit/f82d8b0e5df85279597c55b026d19198faf33a0b))

## 2.17.0

 - **FEAT**: Permissions can now be granted. ([c3c1a05c](https://github.com/mathrunet/flutter_masamune/commit/c3c1a05cad13c2b05df360439667a2f4bad4a94a))

## 2.16.2

 - **FIX**: Fixed a bug that caused a password error. ([1212d96a](https://github.com/mathrunet/flutter_masamune/commit/1212d96a14e87ec5fd2fab16e480943c4954b254))

## 2.16.1

 - **FIX**: Fixed a bug in uploading. ([db28040b](https://github.com/mathrunet/flutter_masamune/commit/db28040b32b83b769e3596748b27671874034223))

## 2.16.0

 - **FEAT**: Changed Android billing to authentication by service account. ([be5db120](https://github.com/mathrunet/flutter_masamune/commit/be5db120de6567112fd6d97727fea4617109cb42))

## 2.15.8

 - **FIX**: Modification of request. ([381d18b4](https://github.com/mathrunet/flutter_masamune/commit/381d18b432d4bb97e5c457646d08feb7ffde72a3))

## 2.15.7

 - Update a dependency to the latest release.

## 2.15.6

 - Update a dependency to the latest release.

## 2.15.5

 - **FIX**: Adding Android services for billing. ([00d31e88](https://github.com/mathrunet/flutter_masamune/commit/00d31e8831159d1b233382eb59d38a60ef8036f0))

## 2.15.4

 - **FIX**: Fixed a bug in Navigation. ([3187db7c](https://github.com/mathrunet/flutter_masamune/commit/3187db7c25006dbc4ea0102bf94a3b6518706a5a))

## 2.15.3

 - **FIX**: Division of main.dart. ([ced0d883](https://github.com/mathrunet/flutter_masamune/commit/ced0d8830187639e7f10f6ce4f2cd28272b24c2e))

## 2.15.2

 - **FIX**: Respond to "Would you like to delete these indexes?". ([b0eb3c4d](https://github.com/mathrunet/flutter_masamune/commit/b0eb3c4df25d99dcd2d30aa50f901c104ce2cd7a))

## 2.15.1

 - **FIX**: Refactoring. ([d566e73d](https://github.com/mathrunet/flutter_masamune/commit/d566e73d13681856bcd1421655b0b20cd5afa3da))

## 2.15.0

 - **FEAT**: Addition of katana_test and katana_builder. ([4ac65b26](https://github.com/mathrunet/flutter_masamune/commit/4ac65b260c3dae608d990ac6f868fde13f947551))

## 2.14.1

 - **DOCS**: Changed ModelAdapter comment. ([e8c4bce3](https://github.com/mathrunet/flutter_masamune/commit/e8c4bce3a32a8436ecc57ac13250de533675c4a1))

## 2.14.0

 - **FEAT**: Added ModelAdapter command. ([fd85f00e](https://github.com/mathrunet/flutter_masamune/commit/fd85f00e6311e50d4e80faecb6434e2af8a10ebc))

## 2.13.4

 - Update a dependency to the latest release.

## 2.13.3

 - **FIX**: Added Algolia. ([ea0efba8](https://github.com/mathrunet/flutter_masamune/commit/ea0efba8edf86797f7a8a475292a3684876dbd22))

## 2.13.2

 - **FIX**: Addition of Settings.json. ([908007c1](https://github.com/mathrunet/flutter_masamune/commit/908007c14b265ed97edc1e640bee8e3c1eb56d8f))

## 2.13.1

 - **FIX**: Added GitIgnore settings. ([3a31e028](https://github.com/mathrunet/flutter_masamune/commit/3a31e02800c1d5ad19f1679e570c2651a1f64fe4))

## 2.13.0

 - **FEAT**: Compatible with FirebaseFunctionsV2. ([7bf68993](https://github.com/mathrunet/flutter_masamune/commit/7bf68993a43958b5fce130cda419d562ca8c4f98))

## 2.12.9

 - **FIX**: Bug fixes. ([d0d472c3](https://github.com/mathrunet/flutter_masamune/commit/d0d472c3efbc29d38e8a4f79bb0c067089d84af4))

## 2.12.8

 - **FIX**: The default language of the AppStore is now configurable. ([52f2ee9b](https://github.com/mathrunet/flutter_masamune/commit/52f2ee9ba2df0c257a247cbe65403c2716118984))

## 2.12.7

 - **FIX**: Rename Android GitHubActions json file. ([eab7f9c4](https://github.com/mathrunet/flutter_masamune/commit/eab7f9c424da3e282efa12118a9b910406aeee4d))

## 2.12.6

 - **DOCS**: Changed license. ([f86ff4a1](https://github.com/mathrunet/flutter_masamune/commit/f86ff4a15e03469a58f92e94016a77fcda1c995e))

## 2.12.5

 - **FIX**: Added BackgroundMode. ([e35bc871](https://github.com/mathrunet/flutter_masamune/commit/e35bc8714d38850c7527fe0d5b6bca09b11c7a39))

## 2.12.4

 - **FIX**: Added the ability to add background color to adaptive icons. ([ba8074fd](https://github.com/mathrunet/flutter_masamune/commit/ba8074fda5eff650d92b030d7a820cb53cd38d69))

## 2.12.3

 - **FIX**: Fixed a bug in specifying parameters for functions in purchase. ([55e18bc0](https://github.com/mathrunet/flutter_masamune/commit/55e18bc0330fdfff26375eeffd0981d2517d1f1f))

## 2.12.2

 - **FIX**: Added an argument to skip Functions commands. ([b1c31aa3](https://github.com/mathrunet/flutter_masamune/commit/b1c31aa340bf355674ef7ac0f7c0a32a05616246))
 - **FIX**: fix command-related issues. ([bf05b40f](https://github.com/mathrunet/flutter_masamune/commit/bf05b40f71aa5a2817e1a03d3124aa2b702ebe34))

## 2.12.1

 - **FIX**: Fixed templates for tab and navigation. ([3b0c2bb5](https://github.com/mathrunet/flutter_masamune/commit/3b0c2bb5a2ecbef58e1c3a61d8124921475f21e3))

## 2.12.0

 - **FIX**: Fixed a bug in adding icons. ([56ee79dd](https://github.com/mathrunet/flutter_masamune/commit/56ee79dd321e3cc5c5bbc76f93e379348d7de87a))
 - **FEAT**: Add tab and navigation to Template. ([f97f8001](https://github.com/mathrunet/flutter_masamune/commit/f97f80016234d5db5247029de258cf44de2d9cf0))

## 2.11.8

 - **DOCS**: Added description for Google login. ([fb0b2012](https://github.com/mathrunet/flutter_masamune/commit/fb0b2012145da307a450ece95dc10735c0479a78))

## 2.11.7

 - **FIX**: Added notification icon settings for Android. ([0cb631aa](https://github.com/mathrunet/flutter_masamune/commit/0cb631aaf226200428287368b8d87693aff3f70d))

## 2.11.6

 - **FIX**: Organize Bluetooth permissions. ([c626d0f2](https://github.com/mathrunet/flutter_masamune/commit/c626d0f22d10cf5cae2fb3dc949905e3cc2258cd))

## 2.11.5

 - **FIX**: Change the package when in BackgroundMode. ([2d98efb4](https://github.com/mathrunet/flutter_masamune/commit/2d98efb44b64064d21e6fd52a2c212dfef7d9cb0))

## 2.11.4

 - **FIX**: Added a page on how to delete. ([f0dfeb98](https://github.com/mathrunet/flutter_masamune/commit/f0dfeb98006a3646e496cf3ea4300ee70a58ed63))

## 2.11.3

 - **FIX**: Support for changes in Functions commands. ([c9ea5039](https://github.com/mathrunet/flutter_masamune/commit/c9ea503906e21567265467bf0fdb34ecda60c75e))

## 2.11.2

 - **FIX**: command was invalid, corrected. ([2d53a89f](https://github.com/mathrunet/flutter_masamune/commit/2d53a89f6cd99418f53598fbdedccb84eaf57969))

## 2.11.1

 - Update a dependency to the latest release.

## 2.11.0

 - **FEAT**: Added a setting for Permission for Podfile. ([8eaae3df](https://github.com/mathrunet/flutter_masamune/commit/8eaae3df4203ad7482be2e3daef7bac4ae3b886b))

## 2.10.27

 - Update a dependency to the latest release.

## 2.10.26

 - Update a dependency to the latest release.

## 2.10.25

 - Update a dependency to the latest release.

## 2.10.24

 - Update a dependency to the latest release.

## 2.10.23

 - **FIX**: Package name change. ([7c5f05bd](https://github.com/mathrunet/flutter_masamune/commit/7c5f05bd1a57e890aa7721eb4d1734f8b1f902ed))
 - **FIX**: Added Geocoding section. ([edd86cb2](https://github.com/mathrunet/flutter_masamune/commit/edd86cb244b5a2aeef3b4a7ea9df999401c568fc))

## 2.10.22

 - Update a dependency to the latest release.

## 2.10.21

 - Update a dependency to the latest release.

## 2.10.20

 - **FIX**: Added Pod repo update. ([589afb49](https://github.com/mathrunet/flutter_masamune/commit/589afb493b0a93c9db6947cfbbde66de8777d47d))

## 2.10.19

 - **FIX**: Support for multiple designations of Google Spreadsheets. ([2a106d79](https://github.com/mathrunet/flutter_masamune/commit/2a106d79b65ac1e75631ebbc2235683c65114a0d))

## 2.10.18

 - **FIX**: Added CORS settings for Storage. ([e5adf741](https://github.com/mathrunet/flutter_masamune/commit/e5adf741bca04a55ac1e2a06099bccf2dd8064a9))

## 2.10.17

 - Update a dependency to the latest release.

## 2.10.16

 - **FIX**: New Gradle support. ([3f5bd31c](https://github.com/mathrunet/flutter_masamune/commit/3f5bd31cd07d74365282c576b5b3f2b5f0362f59))

## 2.10.15

 - Update a dependency to the latest release.

## 2.10.14

 - Update a dependency to the latest release.

## 2.10.13

 - Update a dependency to the latest release.

## 2.10.12

 - **FIX**: Fixed a bug that prevented Functions from being controlled properly. ([48db9fef](https://github.com/mathrunet/flutter_masamune/commit/48db9fef34055f5023df6f81b8bb85a25a23f1bd))

## 2.10.11

 - **FIX**: Modified eslint on Server side. ([d3a27010](https://github.com/mathrunet/flutter_masamune/commit/d3a27010161f112f8c0937607ba49c1a2ebab15a))

## 2.10.10

 - **FIX**: Version error correction. ([3e7b0288](https://github.com/mathrunet/flutter_masamune/commit/3e7b0288878712dd4f5fe5ccf4a4e1c9bb2e2454))

## 2.10.9

 - Update a dependency to the latest release.

## 2.10.8

 - **FIX**: Match the notation of "part of" to Linter. ([cca8c742](https://github.com/mathrunet/flutter_masamune/commit/cca8c742328da2e2ac0125c179967beee5f9a596))

## 2.10.7

 - **FIX**: Eliminate "The part-of directive uses a library name. ([934b2825](https://github.com/mathrunet/flutter_masamune/commit/934b2825a1d488348063af1981c5ad847a31e03c))

## 2.10.6

 - Update a dependency to the latest release.

## 2.10.5

 - **FIX**: FormController can only be handled by ref.form. ([92fde506](https://github.com/mathrunet/flutter_masamune/commit/92fde50661f87002045f79de8de768fdb3538886))

## 2.10.4

 - **FIX**: Fixing glitches. ([63f41798](https://github.com/mathrunet/flutter_masamune/commit/63f41798da26efa642dd720a2fb5213f9d883733))

## 2.10.3

 - **FIX**: Linter support for functions. ([d6edce62](https://github.com/mathrunet/flutter_masamune/commit/d6edce627806c35cc26ae1538b9bc1df938d9bf9))

## 2.10.2

 - **FIX**: Add server code for Call. ([58e21ac3](https://github.com/mathrunet/flutter_masamune/commit/58e21ac3f71edb3011eb7dca84309155477d930d))

## 2.10.1

 - **FIX**: Minor modifications to the server code generator. ([4d932d47](https://github.com/mathrunet/flutter_masamune/commit/4d932d47f99c26543a96d4c199c1ecea75676099))

## 2.10.0

 - **FEAT**: Added server-side code generation. ([815e5778](https://github.com/mathrunet/flutter_masamune/commit/815e5778f40cdb8094d2989a72ca2a6d2817c28d))

## 2.9.11

 - **FIX**: Additional server-side settings for Deeplink. ([6341c7fa](https://github.com/mathrunet/flutter_masamune/commit/6341c7fa504fbd190d48b06f1d9f040e7297d7c4))

## 2.9.10

 - **FIX**: Added support for AdaptiveIcon to icons. ([57d66b74](https://github.com/mathrunet/flutter_masamune/commit/57d66b74b3f2035c80657f8c01663eb177a707fa))

## 2.9.9

 - **FIX**: Scheduler command application. ([020a0ab0](https://github.com/mathrunet/flutter_masamune/commit/020a0ab0ba409907c2f6adae4406a14e615bfb60))

## 2.9.8

 - **FIX**: Change Icon. ([788aaaac](https://github.com/mathrunet/flutter_masamune/commit/788aaaace84291b78980a5f6866ec09aa4298ffd))

## 2.9.7

 - **FIX**: Added Slack notification settings to GithubActions. ([6fadd6f7](https://github.com/mathrunet/flutter_masamune/commit/6fadd6f77618a85bbaf511f1276b950c8346c393))

## 2.9.6

 - **FIX**: Do not upload from local when using GithubActions. ([b361e97a](https://github.com/mathrunet/flutter_masamune/commit/b361e97a34a69d1a470dabe5c77208682897184c))

## 2.9.5

 - **FIX**: Changed the location of Firebase Hosting's Github Actions deployment settings. ([56676cc8](https://github.com/mathrunet/flutter_masamune/commit/56676cc8acedaba82d44cd96c901ba446a056012))

## 2.9.4

 - **FIX**: Added ability to add apply plugin. ([37c17207](https://github.com/mathrunet/flutter_masamune/commit/37c1720783c62740ba1ea1e03ca005ebf8a843a0))

## 2.9.3

 - Update a dependency to the latest release.

## 2.9.2

 - **FIX**: Output keyhash for Facebook. ([b7f4d905](https://github.com/mathrunet/flutter_masamune/commit/b7f4d90543850e786ba5f178696fbd5632562132))

## 2.9.1

 - **FIX**: Change the initial value of increment_number to 1. ([e0ef7e71](https://github.com/mathrunet/flutter_masamune/commit/e0ef7e71250ec9867339e86181c386c26efa1ac3))

## 2.9.0

 - **FEAT**: Add the command pub add. ([a1dcd7ae](https://github.com/mathrunet/flutter_masamune/commit/a1dcd7ae713dc568c968a6981972ddb1eb87043b))

## 2.8.14

 - **FIX**: Added Scheduler functionality to Messaging. ([0525440e](https://github.com/mathrunet/flutter_masamune/commit/0525440e8d2a666afe8a4b4f2feff3a854dfdd2a))

## 2.8.13

 - **FIX**: Bug fixes around Facebook and Android build. ([e635d4a6](https://github.com/mathrunet/flutter_masamune/commit/e635d4a6bab40df139809f75c8a9399216ce97b9))

## 2.8.12

 - **FIX**: Rewriting of licenses. ([ff54be2b](https://github.com/mathrunet/flutter_masamune/commit/ff54be2b846fbc9ecfeb6c5ccf31eab5f24f7a2b))

## 2.8.11

 - **FIX**: update generated module code. ([59f66c8f](https://github.com/mathrunet/flutter_masamune/commit/59f66c8fe746dd7cba11fa5d38cb537af6116627))

## 2.8.10

 - **FIX**: Modularization support for pages. ([301fecff](https://github.com/mathrunet/flutter_masamune/commit/301fecff9daeb06868c7f8c25c06e86e11fa1375))

## 2.8.9

 - **FIX**: Added Facebook information as it was missing. ([06a531c8](https://github.com/mathrunet/flutter_masamune/commit/06a531c8c847a5e9a2013d4f5d5270a6a518ae68))

## 2.8.8

 - **FIX**: Corrected router documentation. ([309abb3f](https://github.com/mathrunet/flutter_masamune/commit/309abb3f18414cce077b06b26477e8b31b4bf4a3))

## 2.8.7

 - **DOCS**: Corrected collection comment. ([b6fae928](https://github.com/mathrunet/flutter_masamune/commit/b6fae928cc7b72cd1cd4a2ec598c5155bf0bf8d5))

## 2.8.6

 - **DOCS**: Return to the explanation of normal usage instead of method chain. ([ed8a4fcb](https://github.com/mathrunet/flutter_masamune/commit/ed8a4fcbf40b6746ca0cb9376341bfc712379c7f))

## 2.8.5

 - Update a dependency to the latest release.

## 2.8.4

 - **DOCS**: Leakage of changes to the method chain. ([3d3e5c2f](https://github.com/mathrunet/flutter_masamune/commit/3d3e5c2fbdd4f615bae705eacdcb1f544e6c4178))

## 2.8.3

 - **FIX**: Added extensions to query, model, and router. Also made them available in the method chain. ([f1e54c85](https://github.com/mathrunet/flutter_masamune/commit/f1e54c85a20e4add8f32255c807cc504e5549a4c))

## 2.8.2

 - Update a dependency to the latest release.

## 2.8.1

 - **FIX**: Fixed a bug in Messaging. ([84f411f8](https://github.com/mathrunet/flutter_masamune/commit/84f411f8a9a5d14503c8810e80c8f1a9385c9539))

## 2.8.0

 - **FEAT**: Added DynamicLink settings. ([4761a7fe](https://github.com/mathrunet/flutter_masamune/commit/4761a7fe8e4caefee30c8f5f64d12a17c2b83a7e))

## 2.7.14

 - **FIX**: Change analsis_options. ([c019044c](https://github.com/mathrunet/flutter_masamune/commit/c019044c1dbf23f185114b376b68ed28c6ec8d5d))

## 2.7.13

 - **FIX**: Fixed a bug that Hosting was overwritten by deploying the Terms of Service when using GithubActions. ([9ceba01b](https://github.com/mathrunet/flutter_masamune/commit/9ceba01b2e8e952fdcb4d9e40dac16fc2b8937c9))

## 2.7.12

 - **FIX**: Change the default web renderer to canvaskit. ([f4a9067b](https://github.com/mathrunet/flutter_masamune/commit/f4a9067b09b9151a87542a4e0fb81f449c01e9f8))

## 2.7.11

 - **FIX**: Fixed a bug in katana create. ([d97555ba](https://github.com/mathrunet/flutter_masamune/commit/d97555bae598cfede25262928009dc2fb8463c80))

## 2.7.10

 - **DOCS**: Added description of Google Login. ([276bce26](https://github.com/mathrunet/flutter_masamune/commit/276bce265e7148b37c29840cdaf2491ba5a595c9))

## 2.7.9

 - **FIX**: Increment number can be added. ([d34b8b7b](https://github.com/mathrunet/flutter_masamune/commit/d34b8b7b3b93e905e69f314ec23749b896dffe11))

## 2.7.8

 - **FIX**: Fixed Json reading bug. ([61fbfe6d](https://github.com/mathrunet/flutter_masamune/commit/61fbfe6d14de925474715f1db5b9fbb7343e9600))
 - **FIX**: Modified GoogleSignin to be available on the web. ([6e0d2a61](https://github.com/mathrunet/flutter_masamune/commit/6e0d2a6160caa56a9dcaa303b3a6c677cd889546))

## 2.7.7

 - **FIX**: Fixed missing Apple sign-in settings. ([e2b33a1e](https://github.com/mathrunet/flutter_masamune/commit/e2b33a1ec05c7d11927e436f7868c512a228c1b7))

## 2.7.6

 - **FIX**: GithubActions are available for Modules as well. ([2d2dafd3](https://github.com/mathrunet/flutter_masamune/commit/2d2dafd3dad79357d67ad639622303419fe9b1fe))

## 2.7.5

 - **FIX**: Added UniversalMasamuneAdapter to Module template. ([c0999209](https://github.com/mathrunet/flutter_masamune/commit/c099920955fd8e98e690aae605c3d4cd814b0924))

## 2.7.4

 - **FIX**: Add Model for Mirror to the definition. ([2df92f13](https://github.com/mathrunet/flutter_masamune/commit/2df92f1302195095c568ccfc78095ed30f32290f))

## 2.7.3

 - **FIX**: Remove Keys from Form. ([de790d54](https://github.com/mathrunet/flutter_masamune/commit/de790d548eace142c9c023b9cc2d8783f7c05ada))

## 2.7.2

 - **FIX**: Added Enum for Keys. ([88f6c998](https://github.com/mathrunet/flutter_masamune/commit/88f6c998ff578883ef62473fd833ad58b37b479a))

## 2.7.1

 - **FIX**: Definition of all values. ([e6f9ef6c](https://github.com/mathrunet/flutter_masamune/commit/e6f9ef6c952527fdb7bbf6379812a8af41a3ae31))

## 2.7.0

 - **FEAT**: Changed filtering specifications for CollectionModelQuery. ([f4114ffb](https://github.com/mathrunet/flutter_masamune/commit/f4114ffbdfc2677447befc3e5571dfd1e42fffca))

## 2.6.0

 - **FEAT**: Added ModuleOptions. ([67855f0d](https://github.com/mathrunet/flutter_masamune/commit/67855f0dea9b345357cd1341c05245d96b3ca68f))

## 2.5.4

 - **FIX**: Change the configuration of build.yaml. ([39737f69](https://github.com/mathrunet/flutter_masamune/commit/39737f69b8391c04b4e63b12869dfc15fc1ec32c))

## 2.5.3

 - **FIX**: Add exclude in build.yaml. ([5e8b5467](https://github.com/mathrunet/flutter_masamune/commit/5e8b5467dc04dd98e44149b6f92be0a88636e635))

## 2.5.2

 - **FIX**: Fixed import of main.dart. ([34e3a7f2](https://github.com/mathrunet/flutter_masamune/commit/34e3a7f2e6b0d4ba9ec9275da1ea34ee79ce0d09))
 - **FIX**: Added Melos for creating Modules. ([c3369dfe](https://github.com/mathrunet/flutter_masamune/commit/c3369dfe4114461c0f9d63dda40aa51b9ada97d0))

## 2.5.1

 - **FIX**: Apply import sorter. ([c3a1925e](https://github.com/mathrunet/flutter_masamune/commit/c3a1925ee504756fea2ea3dbcdd92dec094c8e7d))

## 2.5.0

 - **FEAT**: Added the ability to create Modules. ([26f16c1e](https://github.com/mathrunet/flutter_masamune/commit/26f16c1ef42655e2db5bae8e845532831751fc7e))

## 2.4.5

 - **FIX**: Added Ecosystem command. ([83807a40](https://github.com/mathrunet/flutter_masamune/commit/83807a40a3106154042cb8f293573990b555c91d))

## 2.4.4

 - **FIX**: Added Ads command. ([4a77cd7f](https://github.com/mathrunet/flutter_masamune/commit/4a77cd7f22b21326fe46a1e7857d4dc0be1b7620))

## 2.4.3

 - **FIX**: Granted android.permission.INTERNET when first created. ([3a3cc9ad](https://github.com/mathrunet/flutter_masamune/commit/3a3cc9adba6770603b9da262c8ec3369720afa3f))

## 2.4.2

 - **FIX**: Fixed the problem that the first time when deploying Google Play, it seems to have to be a DRAFT. ([143edec2](https://github.com/mathrunet/flutter_masamune/commit/143edec286da529965ec2e636d6b651224ec2963))
 - **FIX**: Added Store->Build. ([a92ec8e4](https://github.com/mathrunet/flutter_masamune/commit/a92ec8e48795fe5d9f81f304466886d459b3d02d))

## 2.4.1

 - **FIX**: Fixed a bug that caused the path to be incorrect when creating a document at the first level. ([83e558dc](https://github.com/mathrunet/flutter_masamune/commit/83e558dc6d7d427c7968879e2a928d35cccf78ee))

## 2.4.0

 - **FEAT**: Added actions for Introduction, TTS, and STT. ([4c16e62c](https://github.com/mathrunet/flutter_masamune/commit/4c16e62cba5d36a6fd3a75027a51d964d6959caf))

## 2.3.23

 - **FIX**: Add boot to Code. ([fcdd2e1e](https://github.com/mathrunet/flutter_masamune/commit/fcdd2e1ea7d1d57ea30c9b4abc9c4b338104f76a))

## 2.3.22

 - **FIX**: Terms of Use and Privacy Policy can be written without spreadsheets. ([8b12caf1](https://github.com/mathrunet/flutter_masamune/commit/8b12caf10ce647cf74c25e97fb7c87beaf0c1355))
 - **FIX**: Added new size of Screenshot. ([0069e6f9](https://github.com/mathrunet/flutter_masamune/commit/0069e6f9f3c0efa8a5766acfdd3257580377d077))

## 2.3.21

 - **FIX**: Changed the minimum version of GoogleMap to 23. ([8daaae21](https://github.com/mathrunet/flutter_masamune/commit/8daaae210c461c4bfba909843d83e9afc1efb720))

## 2.3.20

 - **FIX**: Modified the settings to allow the installation of a purchase for Test. ([0f574e46](https://github.com/mathrunet/flutter_masamune/commit/0f574e469971dfe01947e4fa49d4294547a1454f))

## 2.3.19

 - **FIX**: Fixed a bug that did not support location changes in the yaml of Location. ([c25d2c93](https://github.com/mathrunet/flutter_masamune/commit/c25d2c93f7f5f93e7ed778a99d7922c0976bdb21))

## 2.3.18

 - **FIX**: Fixed a bug when there is already data. ([e74d74fd](https://github.com/mathrunet/flutter_masamune/commit/e74d74fd5e0db7efb7aa1937fdca189286201117))

## 2.3.17

 - **FIX**: Corresponding to changes in the definition of Functions in node_masamune. ([60acb87c](https://github.com/mathrunet/flutter_masamune/commit/60acb87c61a6bbc575a95eba885ea8685c575626))

## 2.3.16

 - **FIX**: Add font_awesome_flutter to the allOption package. ([b5054374](https://github.com/mathrunet/flutter_masamune/commit/b50543741d4541d3f9b059d974415ddcc5370f81))

## 2.3.15

 - **FIX**: Add new packages when creating a project. ([c7b3968f](https://github.com/mathrunet/flutter_masamune/commit/c7b3968f6c1858c214cc1f453ce654b08435dc28))

## 2.3.14

 - **DOCS**: Added GithubSponsors to ReadMe. ([4492e87e](https://github.com/mathrunet/flutter_masamune/commit/4492e87e65ab809c1b6413bfb457d391bdadf691))

## 2.3.13

 - **DOCS**: Added ReadMe link. ([b9a4ef5a](https://github.com/mathrunet/flutter_masamune/commit/b9a4ef5a159ea958c42c640b4345725383dc1e07))

## 2.3.12

 - **FIX**: Changed Firestore's rule override mechanism. ([b524f4f0](https://github.com/mathrunet/flutter_masamune/commit/b524f4f05d6d4f93fa6f905c8c3719cdf33ec1bc))

## 2.3.11

 - Update a dependency to the latest release.

## 2.3.10

 - Update a dependency to the latest release.

## 2.3.9

 - **FIX**: Fixed a bug in overwrite rules. ([9ba4b69e](https://github.com/mathrunet/flutter_masamune/commit/9ba4b69ecfd39a1670014e45a5a4e47522ed50c7))

## 2.3.8

 - **FIX**: Picker can be used. ([d1f6aeb8](https://github.com/mathrunet/flutter_masamune/commit/d1f6aeb853c51a6c9430afa006210fc74bc102c0))

## 2.3.7

 - **FIX**: Allow overwrite_rule to be specified. ([adb14da0](https://github.com/mathrunet/flutter_masamune/commit/adb14da08b8334fa982ad2e78033322318d31973))

## 2.3.6

 - **DOCS**: Changed ReadMe header. ([4bc527cb](https://github.com/mathrunet/flutter_masamune/commit/4bc527cb3bf06cb287db8b65bbc183ae49894733))

## 2.3.5

 - **FIX**: Correction of IOS app title. ([69efcd90](https://github.com/mathrunet/flutter_masamune/commit/69efcd902003bebabb8763e51ec785971cfa88fb))

## 2.3.4

 - **FIX**: Addition of AppInfo. ([ad7c0846](https://github.com/mathrunet/flutter_masamune/commit/ad7c0846ff1dafa67da6f6614a74563539d9a352))

## 2.3.3

 - **FIX**: Initial project bug fixes. ([85b8f638](https://github.com/mathrunet/flutter_masamune/commit/85b8f63800df74b21fd436898134745aea6896c8))

## 2.3.2

 - **FIX**: Add model to initial project. ([9fb58170](https://github.com/mathrunet/flutter_masamune/commit/9fb58170a21ec8b44b4e26e070b7578a6df8a19b))

## 2.3.1

 - **DOCS**: ReadMe Correction. ([6947f19a](https://github.com/mathrunet/flutter_masamune/commit/6947f19a2ff38486d707950c4916d88ebb2faa25))

## 2.3.0

 - **FIX**: Error suppression. ([40d97f2a](https://github.com/mathrunet/flutter_masamune/commit/40d97f2a6d081d0965267f6e38e6f9ac0b1fce02))
 - **FIX**: Modification of GithubActions. ([a9b2fbf1](https://github.com/mathrunet/flutter_masamune/commit/a9b2fbf10f2902a2f033c6efd5ba0f2d50b55a0e))
 - **FEAT**: Addition of katana doctor. ([0f6f028e](https://github.com/mathrunet/flutter_masamune/commit/0f6f028ebda55fa5079917f58bc181aa94e11cbc))

## 2.2.12

 - Update a dependency to the latest release.

## 2.2.11

 - **FIX**: Mail package support. ([46fa3613](https://github.com/mathrunet/flutter_masamune/commit/46fa3613781b2051748cc71e96b3c63cb0e97430))

## 2.2.10

 - **FIX**: Support for masamune_picker changes. ([3c01f862](https://github.com/mathrunet/flutter_masamune/commit/3c01f862050e73321adaca81a9b20da050ad77e8))

## 2.2.9

 - **FIX**: Fixed a bug that prevented build. ([bf090374](https://github.com/mathrunet/flutter_masamune/commit/bf090374a3e209c1a3f475071966972981260f92))

## 2.2.8

 - **FIX**: Corresponding to changes in the structure of Functions' index.ts. ([cd6b962a](https://github.com/mathrunet/flutter_masamune/commit/cd6b962a746450faece09681b24491d222943040))

## 2.2.7

 - **FIX**: Support for Functions updates. ([7fdb4283](https://github.com/mathrunet/flutter_masamune/commit/7fdb4283ecf7de28aba1cc5d75442da4170d1e83))

## 2.2.6

 - **FIX**: Fixed a bug in addFramework. ([00d31927](https://github.com/mathrunet/flutter_masamune/commit/00d31927a295739a160c3cdd2e34585bfd0f6007))
 - **FIX**: Add appstore settings to katana.yaml. ([348fafa5](https://github.com/mathrunet/flutter_masamune/commit/348fafa52c0cb881666f3e963ec658fe892a8e0b))
 - **FIX**: Added module around billing. ([012abf37](https://github.com/mathrunet/flutter_masamune/commit/012abf37a98248e041db474531e2ccb4ae1650b3))

## 2.2.5

 - **FIX**: Added a command to issue a refresh token for Android billing. ([a1e33638](https://github.com/mathrunet/flutter_masamune/commit/a1e3363834e36e62a20cbd946f39e9e52a796e57))

## 2.2.4

 - **FIX**: Fixed path defects. ([58cde1ce](https://github.com/mathrunet/flutter_masamune/commit/58cde1cee319d3d931b50d1e068ac43e396bc5d6))

## 2.2.3

 - **FIX**: Applying Import sorter. ([7ab4d673](https://github.com/mathrunet/flutter_masamune/commit/7ab4d673a143cebd684b2344f37f8411d4d1621f))

## 2.2.2

 - **FIX**: SNS sign-in preferences. ([3578f467](https://github.com/mathrunet/flutter_masamune/commit/3578f4679fd4557fbefb44f37f4cd9b44804030d))

## 2.2.1

 - **FIX**: Fixed a bug that configProperties could not be obtained. ([50a1f9e4](https://github.com/mathrunet/flutter_masamune/commit/50a1f9e4e929cd310eb066a77345a9fa7c031ddc))

## 2.2.0

 - **FEAT**: Additional location settings. ([c9d2006d](https://github.com/mathrunet/flutter_masamune/commit/c9d2006d7a06fb303ebf25b4c26b211073269a25))

## 2.1.9

 - **FIX**: Support for Namespace in Gradle. ([b9f92285](https://github.com/mathrunet/flutter_masamune/commit/b9f922857e4add5461816492258dc699800b5d5b))

## 2.1.8

 - **FIX**: Changed to emit Icon when Icon is empty. ([b6a87aa2](https://github.com/mathrunet/flutter_masamune/commit/b6a87aa23956cddedc3c044c7a3ef4fc68322c9b))

## 2.1.7

 - Update a dependency to the latest release.

## 2.1.6

 - Update a dependency to the latest release.

## 2.1.5

 - Update a dependency to the latest release.

## 2.1.4

 - **FIX**: Fixed a bug that Hook's Config was not organized. ([7baf5216](https://github.com/mathrunet/flutter_masamune/commit/7baf5216d2b8a1a04f2aaf6569909a36c57c362b))

## 2.1.3

 - **FIX**: The path for Config was wrong, so it was corrected. ([ab9a8199](https://github.com/mathrunet/flutter_masamune/commit/ab9a8199e699d52f032565b659dd910289898d79))

## 2.1.2

 - **FIX**: Fixed a bug that prevented Stripe from working properly. ([2a51194f](https://github.com/mathrunet/flutter_masamune/commit/2a51194fa252f734329d4eccd72a700e4db25fb5))

## 2.1.1

 - **FIX**: Add the necessary processing for Stripe. ([5ce7c3c6](https://github.com/mathrunet/flutter_masamune/commit/5ce7c3c685c0eb5805601d51e25a0e21ccd3719b))

## 2.1.0

 - **FIX**: Add initial page. ([096d8c2a](https://github.com/mathrunet/flutter_masamune/commit/096d8c2a55d0cb8d910f32049c2159104c51d512))
 - **FEAT**: Added commands for Stripe, Gmail and Sendgrid. ([71e12279](https://github.com/mathrunet/flutter_masamune/commit/71e1227921d3fddcff7ab30d7cfa8282aa583036))

## 2.0.3

 - **FIX**: Supports http intent for Android 11 or later. ([192369a7](https://github.com/mathrunet/flutter_masamune/commit/192369a7f67d0be73df8ef8800d6314e1ce3bb33))

## 2.0.2

 - Update a dependency to the latest release.

## 2.0.1

 - **FIX**: Fixed the Deprecated section. ([2d94eaeb](https://github.com/mathrunet/flutter_masamune/commit/2d94eaeb4f55e7273bb8397e17ac3a036bfe079f))

## 2.0.0

> Note: This release has breaking changes.

 - **FEAT**: Dart 3.0.0 compatible. ([cc981bbc](https://github.com/mathrunet/flutter_masamune/commit/cc981bbc696d05dea5246a56711869d288851246))
 - **BREAKING** **FEAT**: Dart 3.0.0 compatible. ([bf192403](https://github.com/mathrunet/flutter_masamune/commit/bf1924037365f81d24d2230acf233e693e3c42c5))

## 1.10.1

 - Update a dependency to the latest release.

## 1.10.0

 - **FEAT**: Added Agora.io settings. ([c33753e9](https://github.com/mathrunet/flutter_masamune/commit/c33753e982f90aa2285bcc99ca94627d7cfda121))

## 1.9.7

 - Update a dependency to the latest release.

## 1.9.6

 - **FIX**: Compatible with iPhone screenshot size. ([599875a5](https://github.com/mathrunet/flutter_masamune/commit/599875a5f79ec658060f05fb05b666230097a62b))

## 1.9.5

 - Update a dependency to the latest release.

## 1.9.4

 - **FIX**: Support for iPad screenshots. ([db02a477](https://github.com/mathrunet/flutter_masamune/commit/db02a477a4348cd3d65634a79d44f471e39a0cbc))

## 1.9.3

 - **FIX**: Minor folder corrections. ([d3ebadb6](https://github.com/mathrunet/flutter_masamune/commit/d3ebadb6f0258e11adfcd7359e06cf190ce09e82))

## 1.9.2

 - **FIX**: The web path was insufficient, so it was corrected. ([804d11ff](https://github.com/mathrunet/flutter_masamune/commit/804d11ffd1d8c7cda357174e0790786e0d33a38b))
 - **FIX**: Module support for actions. ([e9d89ab8](https://github.com/mathrunet/flutter_masamune/commit/e9d89ab85b876c2d9acc64bea0e39051f46001e3))

## 1.9.1

 - **FIX**: Fixed bugs in Firebase and Module initialization. ([6f4d6540](https://github.com/mathrunet/flutter_masamune/commit/6f4d6540e99e8f6a0ddad6305c56e19e1a45d2a9))
 - **FIX**: Changed the storage location of modules in the module command. ([3eeb32b6](https://github.com/mathrunet/flutter_masamune/commit/3eeb32b6404c3e363b60eb175cbe4d1e3bea9bc6))

## 1.9.0

 - **FEAT**: Added module command. ([77237e0a](https://github.com/mathrunet/flutter_masamune/commit/77237e0af80c37c3caae1ca74f25b227be069a7d))

## 1.8.22

 - **FIX**: Fix pubignore. ([be59bc95](https://github.com/mathrunet/flutter_masamune/commit/be59bc95bb855e50164dc53f8bc94689776734da))

## 1.8.21

 - Update a dependency to the latest release.

## 1.8.20

 - Update a dependency to the latest release.

## 1.8.19

 - Update a dependency to the latest release.

## 1.8.18

 - Update a dependency to the latest release.

## 1.8.17

 - **FIX**: Support windows. ([18ee5b70](https://github.com/mathrunet/flutter_masamune/commit/18ee5b7029b7d4ecc4430df2cd803e02021de04a))

## 1.8.16

 - Update a dependency to the latest release.

## 1.8.15

 - **FIX**: define UniversalMasamuneAdapter from the start. ([094e779c](https://github.com/mathrunet/flutter_masamune/commit/094e779ce96934f79fba451b64add0279fc71d76))

## 1.8.14

 - **FIX**: Changed to add masamune_universal_ui on create. ([f3eed40b](https://github.com/mathrunet/flutter_masamune/commit/f3eed40b2fca9b5d9d45c4b4a993f1af0641ebe4))

## 1.8.13

 - **FIX**: Support for masamune_universal_ui. ([f6c313fe](https://github.com/mathrunet/flutter_masamune/commit/f6c313fee91e0a492fc1a97fecf2385995a05472))

## 1.8.12

 - **FIX**: Creation of DebugProfile.entitlements for MacOS. ([ed798ef3](https://github.com/mathrunet/flutter_masamune/commit/ed798ef328cc1ca93ad6410baff1f7a8c03e1d7e))

## 1.8.11

 - **FIX**: Support for Masamune interface changes. ([df95e26a](https://github.com/mathrunet/flutter_masamune/commit/df95e26a84f02f1a4211aa3db8350ee3aa29446d))

## 1.8.10

 - **FIX**: Allows Adapter for UniversalUI to be specified directly in MasamuneApp. ([54cf2856](https://github.com/mathrunet/flutter_masamune/commit/54cf28562aa1588d9e0262417143efd9bd9df841))

## 1.8.9

 - **FIX**: Add UniversalUI to create in katana_cli. ([12a55c59](https://github.com/mathrunet/flutter_masamune/commit/12a55c59a7aa7e98cedbfa3cc658ec1c12e758b3))

## 1.8.8

 - **FIX**: Templates are now compatible with UniversalScaffold. ([6ebfa663](https://github.com/mathrunet/flutter_masamune/commit/6ebfa66383e114d8babedb8e8e6b1b974fb0650d))

## 1.8.7

 - **FIX**: Fixed a bug that caused Icon to be 404. ([0be9b1d8](https://github.com/mathrunet/flutter_masamune/commit/0be9b1d82eb6399d03061503c1e13b93d585e990))

## 1.8.6

 - **FIX**: Fixed a bug that build failed if there was nothing in the assets folder. ([970ab2cf](https://github.com/mathrunet/flutter_masamune/commit/970ab2cf2a50440b2216c551c5ef6abf0f69dcb6))
 - **FIX**: Messaging to create the necessary files on the Web. ([f25b6776](https://github.com/mathrunet/flutter_masamune/commit/f25b67761d93f84845c3935c831b4fd4bfc0d33f))
 - **FIX**: Fixed a bug in the page path. ([c1ab4d8a](https://github.com/mathrunet/flutter_masamune/commit/c1ab4d8a17d5059ebda8ea689c2c78acf5e7ad5d))

## 1.8.5

 - **FIX**: Added the ability to deploy FirebaseHosting on the web. ([090ceadb](https://github.com/mathrunet/flutter_masamune/commit/090ceadb44b3ea013cdd0da3316d2c196407daf2))

## 1.8.4

 - **FIX**: Class names were not output properly. ([006a1566](https://github.com/mathrunet/flutter_masamune/commit/006a156687cf3c48b5d0acba67caedacde8bafd2))

## 1.8.3

 - **FIX**: Added Enum command. ([984e6857](https://github.com/mathrunet/flutter_masamune/commit/984e6857be8c1d9cb1947f658f0fa4eb34f1fa95))
 - **FIX**: Added code zip functionality. ([eb713db1](https://github.com/mathrunet/flutter_masamune/commit/eb713db1350c83f22f724da025dc0adb06d7c8d7))

## 1.8.2

 - **FIX**: Query system code generation. ([8a5c7933](https://github.com/mathrunet/flutter_masamune/commit/8a5c793355f727f773b679f0180a5b625e440dd0))

## 1.8.1

 - **FIX**: Various codes can be generated even in subfolders. ([12b81e5c](https://github.com/mathrunet/flutter_masamune/commit/12b81e5c1361276bd2d7662c324ce4ffa093a2ca))

## 1.8.0

 - **FEAT**: Support for additional AutoDisposal functionality. ([ddb37d23](https://github.com/mathrunet/flutter_masamune/commit/ddb37d23302bd97d162c0aa22604f385a8c14c7f))

## 1.7.3

 - **FIX**: Added TermsAndPrivacy action. ([73d2879f](https://github.com/mathrunet/flutter_masamune/commit/73d2879fceacdbf83545620d96e6967c86e0dca8))

## 1.7.2

 - **FIX**: Fixed to keep the order of screenshots. ([5698ff62](https://github.com/mathrunet/flutter_masamune/commit/5698ff621fc4d8a70031ef043ddfdfd2c569543c))

## 1.7.1

 - **FIX**: Fixed a bug that terminated with an error when config.properties was not available. ([42e2dc63](https://github.com/mathrunet/flutter_masamune/commit/42e2dc639de8024d3fe531b7d7ff819a64eaa750))

## 1.7.0

 - **FEAT**: Added "deploy" command. ([8e0be040](https://github.com/mathrunet/flutter_masamune/commit/8e0be0401b30e41de3b6890cb2201aff93c4114e))

## 1.6.0

 - **FEAT**: store screenshot added. ([9d7171a0](https://github.com/mathrunet/flutter_masamune/commit/9d7171a0e918766c88d86383d224ff91836fb240))

## 1.5.9

 - **FIX**: Fixed a bug that prevented CI from working properly with Android side settings. ([862c25a2](https://github.com/mathrunet/flutter_masamune/commit/862c25a2b18dbe4cf848d7a5c51453b95a5778f3))
 - **FIX**: Android support for Messaging. ([064eba2f](https://github.com/mathrunet/flutter_masamune/commit/064eba2f0542c7b0b116736dc2ab118539704abb))

## 1.5.8

 - **FIX**: Support for katana_logger. ([a8d1b114](https://github.com/mathrunet/flutter_masamune/commit/a8d1b1140a319d5122f09fe641d98c6435788ec7))

## 1.5.7

 - **FIX**: Support for Region of Functions. ([68c0ee24](https://github.com/mathrunet/flutter_masamune/commit/68c0ee24d8fd22b0c893ff9a27d1487a700425f4))
 - **FIX**: Fixes around Firebase. ([dd1a0bc5](https://github.com/mathrunet/flutter_masamune/commit/dd1a0bc5f5c9c4b7212c703523aa0c2b59eb0886))

## 1.5.6

 - **FIX**: Implemented automatic addition of Firebase Functions in Messaging. ([9635ab15](https://github.com/mathrunet/flutter_masamune/commit/9635ab157175edef44f275ab40b950f975aecdab))

## 1.5.5

 - **FIX**: Fixed a bug in the Create code. ([a9e4c43c](https://github.com/mathrunet/flutter_masamune/commit/a9e4c43ca943ed977d1b22138a83866c7a4a8434))

## 1.5.4

 - **FIX**: Changed the specification of runMasamuneApp due to a glitch. ([464559cb](https://github.com/mathrunet/flutter_masamune/commit/464559cb3c2e31dd1d2ff8e4a9e8e167716450c1))

## 1.5.3

 - **FIX**: Introduction of Logger. ([b1b33a1a](https://github.com/mathrunet/flutter_masamune/commit/b1b33a1a48bf63fd21f4b3d3b088da91642fc15e))

## 1.5.2

 - **FIX**: Compatible with runMasamuneApp. ([f65c74ea](https://github.com/mathrunet/flutter_masamune/commit/f65c74eaf0c9f8fd62e186b4ef813632e8f9227c))

## 1.5.1

 - **FIX**: Fixed a bug that prevented Android build when Firebase is applied. ([56d6cd3f](https://github.com/mathrunet/flutter_masamune/commit/56d6cd3f318dfff5a9b86ab5b75544b6ed20ba3b))

## 1.5.0

 - **FEAT**: Added Widget system. ([8bf49ffa](https://github.com/mathrunet/flutter_masamune/commit/8bf49ffaaa87237a6f06b7a501a4906cc7a5f576))

## 1.4.16

 - **FIX**: Minor fixes to accommodate new collection queries. ([5378525d](https://github.com/mathrunet/flutter_masamune/commit/5378525da200d6e4139c7e89f6e5c41cce574753))

## 1.4.15

 - **FIX**: Add firestore and firebase auth to the flags for deploy. ([452d9657](https://github.com/mathrunet/flutter_masamune/commit/452d9657de6fc82a20b2e5d88d12ddb4012ab425))

## 1.4.14

 - Update a dependency to the latest release.

## 1.4.13

 - **FIX**: ReadMe correction. ([9c496030](https://github.com/mathrunet/flutter_masamune/commit/9c496030d22849e87490598c13f02669b0c9dd9b))

## 1.4.12

 - **FIX**: Fixed an outdated version of Katana. ([47ff3566](https://github.com/mathrunet/flutter_masamune/commit/47ff35667f59be0d24bdf6554f277583f70e71bf))
 - **FIX**: Fixed a problem that was not being replaced properly. ([aea5900c](https://github.com/mathrunet/flutter_masamune/commit/aea5900c2e0caaed7dcc9aed12eb8e7814729dd9))

## 1.4.11

 - **FIX**: Fixed a problem that was not being replaced properly. ([aea5900c](https://github.com/mathrunet/flutter_masamune/commit/aea5900c2e0caaed7dcc9aed12eb8e7814729dd9))

## 1.4.10

 - **FIX**: Correction of files at create. ([2a5944f2](https://github.com/mathrunet/flutter_masamune/commit/2a5944f2527542012ca199fe0505b31acae6a412))
 - **FIX**: Fixing the create code. ([8f34fd01](https://github.com/mathrunet/flutter_masamune/commit/8f34fd012bebe25aea995b834ebf0d1dbbef38b6))

## 1.4.9

 - **FIX**: ReadMe maintenance. ([ab6fb620](https://github.com/mathrunet/flutter_masamune/commit/ab6fb6204d6c497321c034e0b724b900ce4dbc66))

## 1.4.8

 - **FIX**: Fixed invalid command. ([7fb713ff](https://github.com/mathrunet/flutter_masamune/commit/7fb713fffdfa5eeb857eb782ae7aeae5f36a7e06))

## 1.4.7

 - **FIX**: Fixed a bug in the code. ([12579ce7](https://github.com/mathrunet/flutter_masamune/commit/12579ce7c49856e801c549e1a447a2ce5267eeff))

## 1.4.6

 - **FIX**: Addition of Prefs code. ([f2d8223f](https://github.com/mathrunet/flutter_masamune/commit/f2d8223f4dea7f0b1357a0fba0023d0825ad0ac0))

## 1.4.5

 - **FIX**: Add Icon. ([f3d62ab3](https://github.com/mathrunet/flutter_masamune/commit/f3d62ab36f83bc206115a041da77daa8505c50ee))

## 1.4.4

 - Update a dependency to the latest release.

## 1.4.3

 - **FIX**: Correction of index.ts in Functions. ([9c320175](https://github.com/mathrunet/flutter_masamune/commit/9c320175dba13ed26c5abd64be787b67948c0b97))

## 1.4.2

 - **FIX**: Initial configuration of Firebase Messaging is now possible. ([f5cf4317](https://github.com/mathrunet/flutter_masamune/commit/f5cf43177a6e2dce7c4f6cf9239450d1a3562974))

## 1.4.1

 - **FIX**: Add FirebaseMessaging. ([18612788](https://github.com/mathrunet/flutter_masamune/commit/18612788a441733b9ea0627e220fbe9e8cfb12b4))
 - **FIX**: Enable git->ignore_secure_file. ([afd66698](https://github.com/mathrunet/flutter_masamune/commit/afd666986beef3a93b398447c7eb512c8bee1de1))

## 1.4.0

 - **FEAT**: Consolidate commands such as APP into APPLY. ([da3e54ce](https://github.com/mathrunet/flutter_masamune/commit/da3e54cece28f9439a6558cc05d52269340d5dee))

## 1.3.3

 - **FIX**: Add main code. ([bc0ff74f](https://github.com/mathrunet/flutter_masamune/commit/bc0ff74fc12a63cb8ff336fcaacb86353786a521))

## 1.3.2

 - **FIX**: Addition of Functions side functionality to firebase init. ([192b263c](https://github.com/mathrunet/flutter_masamune/commit/192b263cbe9498b76f2aa56d4ba1b2e7739799e5))

## 1.3.1

 - **FIX**: Fixed a problem with Xode versioning. ([d4a4c6bc](https://github.com/mathrunet/flutter_masamune/commit/d4a4c6bc190a0fda103a186517824e92f43e10ee))
 - **FIX**: Picker additional features added. ([322b66f9](https://github.com/mathrunet/flutter_masamune/commit/322b66f999e690519bc65ab1b5bad6fc3a312fe2))

## 1.3.0

 - **FEAT**: Add githook. ([58200ee8](https://github.com/mathrunet/flutter_masamune/commit/58200ee8b9999661e81e9b160b27648345e26131))

## 1.2.2

 - **FIX**: Removed MobileProvision as it is not needed. ([c5697213](https://github.com/mathrunet/flutter_masamune/commit/c5697213523aebe13733af58b796e8b95f0b502b))

## 1.2.1

 - **FIX**: Add web to GithubActions. ([e20a50d2](https://github.com/mathrunet/flutter_masamune/commit/e20a50d2c399da223a4cf083c1b57c1c8c68d9be))
 - **FIX**: Addition of .gitignore. ([3ff816c5](https://github.com/mathrunet/flutter_masamune/commit/3ff816c5660f76551718ace9e45283e63c3392d6))

## 1.2.0

 - **FEAT**: Added settings for Github Actions. ([27a60d95](https://github.com/mathrunet/flutter_masamune/commit/27a60d959d9c427c30fe94793b00ee7fe20677eb))

## 1.1.1

 - **FIX**: Add files to be created by create. ([13fddc0a](https://github.com/mathrunet/flutter_masamune/commit/13fddc0a4a30dbf595825fc49e3aadf8d3ef2f3c))

## 1.1.0

 - **FIX**: Modify the main code to match the actual situation. ([6f1168be](https://github.com/mathrunet/flutter_masamune/commit/6f1168be12a664b0cada41683dc6646ba2ade228))
 - **FIX**: Changed to use FormRef. ([97d00ad3](https://github.com/mathrunet/flutter_masamune/commit/97d00ad38598d605dc1529c68139503f4ca400e1))
 - **FIX**: Maintenance of code main. ([32c0c456](https://github.com/mathrunet/flutter_masamune/commit/32c0c456b6275c03bd0aaa917a72f92174b3603e))
 - **FIX**: Slight change to Code. ([6040f2b5](https://github.com/mathrunet/flutter_masamune/commit/6040f2b51bb2a5f1edbddd002b3f0cb2cfc2ff97))
 - **FIX**: Fixes around code creation. ([45c14426](https://github.com/mathrunet/flutter_masamune/commit/45c144263dcfea8e75c2a8e22874a64fbe6e8fe4))
 - **FIX**: Added Code generation function. ([6d3d6461](https://github.com/mathrunet/flutter_masamune/commit/6d3d64618b05942ba8b6cef30c0541f2d778d57d))
 - **FEAT**: add keystore commands. ([60e8c089](https://github.com/mathrunet/flutter_masamune/commit/60e8c0899e3eb48b039ae3ee8e272e4a9cc41779))
 - **FEAT**: Creation of app name localization data by app info. ([c5cfaf4c](https://github.com/mathrunet/flutter_masamune/commit/c5cfaf4c76be834810c4cbe4e7161c6fa1c7ffcf))
 - **FEAT**: Add app info command. ([5ed6610b](https://github.com/mathrunet/flutter_masamune/commit/5ed6610b9b7375f741f2d24443b9eb5d26cc3fe6))
 - **FEAT**: Add value and redirect_query to code. ([34fe089f](https://github.com/mathrunet/flutter_masamune/commit/34fe089ff8cb0a6b95c17f713b746cb85c6f6fe9))
 - **FEAT**: Basic template added. ([5b3091a3](https://github.com/mathrunet/flutter_masamune/commit/5b3091a3cf959fe75cf73893400edc53aaa32cb3))
 - **FEAT**: Organize commands and create code commands. ([0f64f538](https://github.com/mathrunet/flutter_masamune/commit/0f64f538e7b5376e61da4eee6d69717eeb6dcee0))
 - **FEAT**: Initial commit. ([a50d51ae](https://github.com/mathrunet/flutter_masamune/commit/a50d51ae62b5bb9f4a4571301ec88d8b9b97412c))
