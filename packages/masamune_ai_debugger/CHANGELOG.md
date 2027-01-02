## 3.13.0

 - **FIX**(masamune_ai_debugger): prevent overlay text scaling overflow ([11cc548b](https://github.com/mathrunet/flutter_masamune/commit/11cc548b74ba8bc957f3ad817241da6b5cb81a85))
 - **FEAT**(core): improve initialization and transactions ([f81047e5](https://github.com/mathrunet/flutter_masamune/commit/f81047e51922087ad2ebaca06838325a6d620e06))
 - **FIX**(cli): protect secrets during project apply ([717755b1](https://github.com/mathrunet/flutter_masamune/commit/717755b120b32a52c08755a4ff39506b30f6f13a))
 - **FEAT**(ai-debugger): improve post adapter ([0b4dde6d](https://github.com/mathrunet/flutter_masamune/commit/0b4dde6dadaa6f740a61bf3503e29d7726a2ae92))
 - **CO-AUTHORED-BY**: Claude Opus 5.5 <noreply@anthropic.com> ([a389bdea](https://github.com/mathrunet/flutter_masamune/commit/a389bdeadb85819f654095b913e0fea34e5b8855))
 - **FEAT**(masamune_ai_debugger): support Vertex AI Live for the real-time voice input ([a389bdea](https://github.com/mathrunet/flutter_masamune/commit/a389bdeadb85819f654095b913e0fea34e5b8855))
 - **CO-AUTHORED-BY**: samurai-ai[bot] <samurai-ai[bot]@users.noreply.github.com> ([f60c0c9e](https://github.com/mathrunet/flutter_masamune/commit/f60c0c9e3950c9b07c84d0bc69894c1aad80aaa5))
 - **AI**: ai/master/3814f486 (#57) ([f60c0c9e](https://github.com/mathrunet/flutter_masamune/commit/f60c0c9e3950c9b07c84d0bc69894c1aad80aaa5))
 - **CO-AUTHORED-BY**: samurai-ai[bot] <samurai-ai[bot]@users.noreply.github.com> ([c8bc6f92](https://github.com/mathrunet/flutter_masamune/commit/c8bc6f92f69290d225ff0e45b84d957d619e7e51))
 - **FEAT**(masamune_ai_debugger): place the button and panel like SamuraiAI (#59) ([c8bc6f92](https://github.com/mathrunet/flutter_masamune/commit/c8bc6f92f69290d225ff0e45b84d957d619e7e51))

## Unreleased

 - **FEAT**(masamune_ai_debugger): redesign the overlay to match the AI debugger of SamuraiAI (and `masamune-whisker-ai-debugger`).
   - The panel is opaque, with the same colors, header, bottom bar and Lucide icons. Status and error messages wrap and scroll instead of being cut to one line. The title is "AIデバッガー" (was "AI Debugger").
   - The panel shows the project of the run (`AIDebugController.projectName`, read by the default SamuraiAI registration) and selects the provider with its brand mark.
   - The button starts at the top right and stays while the panel is open. The panel opens below it (above it in the lower half of the screen), and tapping the button again closes it. Drag the button to move both; the title row no longer drags. The on-screen keyboard does not cover the panel.
   - While the panel is open the button has the identifier `ai_debugger_toggle` and the label "AI Debuggerを折りたたむ" instead of `ai_debugger_open` / "AI Debuggerを開く". UI tests which swipe the button away from the top left corner no longer need to.
   - Added a third request type, "基準改善", which prepends `/dev:kiwame:improve`.
   - Adds the dependencies `lucide_icons_flutter` and `flutter_svg`. The other semantics identifiers and labels are unchanged.
 - **FEAT**(masamune_ai_debugger): support Google Cloud Vertex AI Live (`gemini-3.5-transcribe-live`) for the real-time voice input, the default provider of SamuraiAI. Previously the client spoke only one protocol, so the relay closed the connection and the overlay showed "The transcription server closed the connection.".
   - `AIDebugSpeechToken` has `provider` (`AIDebugSpeechProvider.openai` / `vertex`, OpenAI when absent) and `transcriptionMode` (`AIDebugTranscriptionMode.smart` / `verbatim`); the Vertex AI sample rate defaults to 16000.
   - Vertex AI audio is sent through the SamuraiAI `/ws/speech-live` relay as `realtimeInput` only around speech (`AIDebugVoiceSilenceSkipper`), `audioStreamEnd` is sent on stop, and made-up sentences are removed (`AIDebugVoiceProtocol.stripHallucinations`). The text shown so far is kept when no final text arrives.
   - Relay errors (`{"error": {"code", "message"}}`) are reported with their code (`AIDebugVoiceProtocol.parseVertex`), and a closed connection includes the close code and reason. `AIDebugVoiceSocket` has `closeCode` and `closeReason`.
   - The overlay asks to register the Vertex AI service account or the OpenAI API key, and shows the error code.
 - **FEAT**(masamune_ai_debugger): default manual requests to bypassPermissions. Settings already saved on the device keep their mode.
 - **BREAKING** **FIX**(masamune_ai_debugger): switch the real-time voice input from ElevenLabs Scribe to OpenAI Realtime transcription (`gpt-live-transcribe`) to match the new SamuraiAI `speech-token` response. The previous client was closed by OpenAI with `invalid_request_error`.
   - `AIDebugSpeechToken` now has `protocols` (the single-use key is passed as a WebSocket subprotocol), `sessionUpdate`, and `client` (`AIDebugSpeechClientConfig`: `commitSilenceMs`, `noiseGateDb`, `autoStopSilenceSec`, `replacements`); `keytermLibrary` is removed, `sampleRate` defaults to 24000, and `toString` does not include the URL or the protocols.
   - Audio is sent with `input_audio_buffer.append` every 100 ms after a `session.update`, and turns are committed with `input_audio_buffer.commit` by client-side turn detection with an optional noise gate. Interim and committed text are assembled per `item_id`, and reading-to-spelling replacements are applied.
   - Recording stops automatically when the text does not change for `autoStopSilenceSec` seconds. Stopping before the connection now sends the buffered audio once connected.
   - `AIDebugVoiceSocketConnector` takes the subprotocols as a second argument, `AIDebugVoiceAudioSource.start` takes `sampleRate`, `AIDebugVoiceMessageType` has the OpenAI event kinds, and `AIDebugVoiceProtocol.buildAudioChunk` / `errorTypes` are replaced by `buildAppendMessage` / `commitMessage` / `buildSessionUpdate`.
   - The Android and iOS recorders capture at the sample rate passed from Dart (16 kHz when absent).
  
## 3.12.0

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([d20431a8](https://github.com/mathrunet/flutter_masamune/commit/d20431a8bdaa8911b44ce8865ddac3255542e809))
 - **FEAT**(masamune_ai_debugger): add dev-only real-time voice input ([d20431a8](https://github.com/mathrunet/flutter_masamune/commit/d20431a8bdaa8911b44ce8865ddac3255542e809))

## 3.11.0

 - **CO-AUTHORED-BY**: Claude Code <noreply@anthropic.com> ([68c8c914](https://github.com/mathrunet/flutter_masamune/commit/68c8c9141c75a820c6e65b1b33423e9b6f4d626e))
 - **FEAT**(masamune_ai_debugger): default incident sessions to bypassPermissions and support expected performance delays ([68c8c914](https://github.com/mathrunet/flutter_masamune/commit/68c8c9141c75a820c6e65b1b33423e9b6f4d626e))
 - Update dependencies: masamune.

## 3.10.0

 - **FEAT**(masamune_ai_debugger): set default AI providers ([6763157d](https://github.com/mathrunet/flutter_masamune/commit/6763157d35cb9c48eb4d3d3c8997e31720d41796))
 - Update dependencies: masamune.

## 3.9.0

 - **FEAT**(masamune_ai_debugger): enhance authentication semantics and UI feedback ([47ecb661](https://github.com/mathrunet/flutter_masamune/commit/47ecb66139e674d0f5b68b769f6132aaff1eb52a))
 - **CHORE**: update package versions and dependencies across multiple modules ([ec0f36a7](https://github.com/mathrunet/flutter_masamune/commit/ec0f36a742e6071508389735108f13d17283a286))
 - **FEAT**: improve CLI, model transactions, and debugger tooling ([fada65a8](https://github.com/mathrunet/flutter_masamune/commit/fada65a8c34769d940664b72fd56f62320b0d419))
 - Update dependencies: katana, masamune.

## 3.8.1

 - **FEAT**(masamune_ai_debugger): add configurable execution provider candidates, persisted selection, and request-scoped provider forwarding.

 - **FEAT**(masamune_ai_debugger): add read-only authentication snapshots, startup restoration semantics, and non-secret account aliases for shared automation.
 - **FEAT**(masamune_ai_debugger): expose stable account-slot selectors when an explicit alias is not configured.


 - Update dependencies: masamune.

## 3.8.0

 - **FEAT**(masamune_ai_debugger): enhance login UI with selectable debug accounts. ([457514de](https://github.com/mathrunet/flutter_masamune/commit/457514debd65856dca5065e894ff9f8306e3f234))

## 3.7.2

 - Update a dependency to the latest release.

## 3.7.1

 - **FIX**(masamune_ai_debugger): update AI models and introduce legacy aliases. ([7dab0c69](https://github.com/mathrunet/flutter_masamune/commit/7dab0c69fec642ff9e439f50e2e9f0bb8a27db79))

## 3.7.0

 - **FEAT**(masamune_ai_debugger): add anonymous login functionality. ([0e609611](https://github.com/mathrunet/flutter_masamune/commit/0e609611f0e30e1e4fcbffd44ac8a8fbe03352f8))

## 3.6.0

 - **FEAT**(masamune_ai_debugger): add debug camera functionality. ([018523bb](https://github.com/mathrunet/flutter_masamune/commit/018523bbda4aefa53200bc26ee13a3e05687e684))

## 3.5.0

 - **FEAT**(masamune_ai_debugger): add debug authentication and purchase controls. ([e200523e](https://github.com/mathrunet/flutter_masamune/commit/e200523e6dd33d6f06d3d56769d111a9b13ae181))

## 3.4.5

 - Update a dependency to the latest release.

## 3.4.4

 - Update a dependency to the latest release.

## 3.4.3

 - Update a dependency to the latest release.

## 3.4.2

 - Update a dependency to the latest release.

## 3.4.1

 - Update a dependency to the latest release.

## 3.4.0

 - **FEAT**(masamune_ai_debugger): enhance error handling and context reporting. ([a98e2db8](https://github.com/mathrunet/flutter_masamune/commit/a98e2db8a0b80b5d0e439a27a8eab1a3a972537e))

## 3.3.1

 - **FIX**(masamune_ai_debugger): introduce request type handling in AI Debugger overlay. ([56e9dfd8](https://github.com/mathrunet/flutter_masamune/commit/56e9dfd8dec77aa30700b33d025988e539a098ac))

## 3.3.0

 - **FEAT**(katana_logger): add error reporting functionality to Logger. ([f3e99405](https://github.com/mathrunet/flutter_masamune/commit/f3e9940574245327b260e268b97a988f1bb9af78))

## 3.2.1

 - **FIX**(masamune_ai_debugger): update AI Debugger models and enhance settings. ([7da423b8](https://github.com/mathrunet/flutter_masamune/commit/7da423b8288220b1f2ba8f606955a049d8912780))

## 3.2.0

 - **FEAT**(masamune_ai_debugger): enhance AI debugger settings and functionality. ([49b1f73d](https://github.com/mathrunet/flutter_masamune/commit/49b1f73d9194c6f3c6c81adef29046ae1ffe5aed))

## 3.1.2

 - **REFACTOR**(masamune_ai_debugger): enhance project ID handling and documentation. ([d05474c6](https://github.com/mathrunet/flutter_masamune/commit/d05474c6f2835c39c50dbfe11207951f1b7e2913))

## 3.1.1

 - **FIX**(masamune_ai_debugger): enhance AI debugging capabilities and documentation. ([5d8a0160](https://github.com/mathrunet/flutter_masamune/commit/5d8a0160a6b972439032e5920b3e272373076a1f))

## 3.1.0

 - **FEAT**(masamune_ai_debugger): add initial implementation of AI debug overlay. ([536cf7f4](https://github.com/mathrunet/flutter_masamune/commit/536cf7f474d452a92be8ad5cd7ac4e0daae7c5ca))

## Unreleased

 - **FEAT**: Add per-operation callbacks with SamuraiAI static defaults for custom AI debugger providers.
 - **FEAT**: Add persistent model, permission mode, and performance timeout settings to the debug overlay.
 - **FEAT**: Add debug authentication and per-product purchase controls with Maestro-accessible semantics.

## 3.2.10

 - Update a dependency to the latest release.

## 3.2.9

 - Update a dependency to the latest release.

## 3.2.8

 - Update a dependency to the latest release.

## 3.2.7

 - Update a dependency to the latest release.

## 3.2.6

 - Update a dependency to the latest release.

## 3.2.5

 - Update a dependency to the latest release.

## 3.2.4

 - Update a dependency to the latest release.

## 3.2.3

 - Update a dependency to the latest release.

## 3.2.2

 - Update a dependency to the latest release.

## 3.2.1

 - Update a dependency to the latest release.

## 3.2.0

 - **FEAT**: Package version upgrade. ([a9d83c31](https://github.com/mathrunet/flutter_masamune/commit/a9d83c315f458a1b1629fddbac2f5ceb3a4d3480))

## 3.1.1

 - Update a dependency to the latest release.

## 3.1.0

 - **FIX**: Development of tools, including web search. ([1385329a](https://github.com/mathrunet/flutter_masamune/commit/1385329a3baba856b73789230c5fe98ff0432f74))
 - **FIX**: Firebase update. ([daef673c](https://github.com/mathrunet/flutter_masamune/commit/daef673c7d321f40e0bea48e3b850e63dae519ce))
 - **FIX**: Allowed specifying the AI's sorting part. ([80a16738](https://github.com/mathrunet/flutter_masamune/commit/80a16738e5bb1bc19bcbaceeebcc63c8bfb2e11e))
 - **FEAT**: Add vector database. ([dbf21fb5](https://github.com/mathrunet/flutter_masamune/commit/dbf21fb5756d2a02efccd029c38040818d2d2baa))
 - **FEAT**: Add a reference. ([d30bd335](https://github.com/mathrunet/flutter_masamune/commit/d30bd33541e111e5f0a8d3dc7d7a92e8401d576d))
 - **FEAT**: Overhaul of the MCP area. ([1a9dce20](https://github.com/mathrunet/flutter_masamune/commit/1a9dce20ed12eb00147a9888d3dcb3628fd74f15))
 - **FEAT**: Gemini Update. ([8828ad09](https://github.com/mathrunet/flutter_masamune/commit/8828ad095e7bb86081be3a5f4feaeb3e311b1f50))
 - **DOCS**: Change readme. ([e6d9c5ef](https://github.com/mathrunet/flutter_masamune/commit/e6d9c5efc21c16c3d2ccb404c6fd138c42b1149b))

## 3.0.31

 - Update a dependency to the latest release.

## 3.0.30

 - Update a dependency to the latest release.

## 3.0.29

 - Update a dependency to the latest release.

## 3.0.28

 - Update a dependency to the latest release.

## 3.0.27

 - Update a dependency to the latest release.

## 3.0.26

 - Update a dependency to the latest release.

## 3.0.25

 - Update a dependency to the latest release.

## 3.0.24

 - Update a dependency to the latest release.

## 3.0.23

 - Update a dependency to the latest release.

## 3.0.22

 - **FIX**: ContentFilterを追加。. ([b3e2ab3e](https://github.com/mathrunet/flutter_masamune/commit/b3e2ab3e440a97fd768f172b196b467506c64130))

## 3.0.21

 - **FIX**: Fixed an issue where InitialContents was not loading. ([1a05877b](https://github.com/mathrunet/flutter_masamune/commit/1a05877bd062520fc7a455f24e2a6a47e33e5156))

## 3.0.20

 - Update a dependency to the latest release.

## 3.0.19

 - Update a dependency to the latest release.

## 3.0.18

 - Update a dependency to the latest release.

## 3.0.17

 - **FIX**: Fixed minor bugs. ([77e3de7f](https://github.com/mathrunet/flutter_masamune/commit/77e3de7f573a3bc043012aa5a0d3df0addd29086))

## 3.0.16

 - **FIX**: Package update. ([0c24ea94](https://github.com/mathrunet/flutter_masamune/commit/0c24ea9444e019b80146018ee8c88c80e653bf44))

## 3.0.15

 - Update a dependency to the latest release.

## 3.0.14

 - **FIX**: Applying PlatformInfo. ([0e834212](https://github.com/mathrunet/flutter_masamune/commit/0e834212490a646ff2fa9caf5b54ed10581db738))

## 3.0.13

 - Update a dependency to the latest release.

## 3.0.12

 - Update a dependency to the latest release.

## 3.0.11

 - Update a dependency to the latest release.

## 3.0.10

 - Update a dependency to the latest release.

## 3.0.9

 - Update a dependency to the latest release.

## 3.0.8

 - Update a dependency to the latest release.

## 3.0.7

 - Update a dependency to the latest release.

## 3.0.6

 - Update a dependency to the latest release.

## 3.0.5

 - **REFACTOR**: Handle strict Lint. ([361a632a](https://github.com/mathrunet/flutter_masamune/commit/361a632a5807d95cdde8f42f82e8b9a3dfbd36e3))
 - **REFACTOR**: Fix Lint issues more strictly. ([f5a782d9](https://github.com/mathrunet/flutter_masamune/commit/f5a782d91267f1407f74778205a47fee9624110a))
 - **FIX**: Change `use_build_context_synchronously` to warning. ([cb28b9a1](https://github.com/mathrunet/flutter_masamune/commit/cb28b9a129ef676d2684b311433fd1fd726d392b))

## 3.0.4

 - Update a dependency to the latest release.

## 3.0.3

 - Update a dependency to the latest release.

## 3.0.2

 - **FIX**: Supports Clock. ([cf921b20](https://github.com/mathrunet/flutter_masamune/commit/cf921b2085f4f50e0cb46f2f29735b313febf450))

## 3.0.1

 - Update a dependency to the latest release.

## 3.0.0

 - Version update to further evolve as an AI-friendly Flutter Framework.

 - **REFACTOR**: Set linting strictly. ([3d3c9e7c](https://github.com/mathrunet/flutter_masamune/commit/3d3c9e7c3b6901faf76f1b3b5b40ea518f319eb4))
 - **REFACTOR**: Standardize to double quotes. ([a2dd305a](https://github.com/mathrunet/flutter_masamune/commit/a2dd305a6582049ced8dc1280487fe7def8080b9))

## 2.4.19

 - Update a dependency to the latest release.

## 2.4.18

 - Update a dependency to the latest release.

## 2.4.17

 - Update a dependency to the latest release.

## 2.4.16

 - Update a dependency to the latest release.

## 2.4.15

 - Update a dependency to the latest release.

## 2.4.14

 - Update a dependency to the latest release.

## 2.4.13

 - **FIX**: Fixed an issue with the generated file names. ([b63f9f23](https://github.com/mathrunet/flutter_masamune/commit/b63f9f23b0481d3cf1ea88be6f7b890e2a98609e))

## 2.4.12

 - Update a dependency to the latest release.

## 2.4.11

 - Update a dependency to the latest release.

## 2.4.10

 - Update a dependency to the latest release.

## 2.4.9

 - Update a dependency to the latest release.

## 2.4.8

 - Update a dependency to the latest release.

## 2.4.7

 - Update a dependency to the latest release.

## 2.4.6

 - Update a dependency to the latest release.

## 2.4.5

 - Update a dependency to the latest release.

## 2.4.4

 - Update a dependency to the latest release.

## 2.4.3

 - Update a dependency to the latest release.

## 2.4.2

 - Update a dependency to the latest release.

## 2.4.1

 - Update a dependency to the latest release.

## 2.4.0

 - **FEAT**: Added AISingle. ([59169c9c](https://github.com/mathrunet/flutter_masamune/commit/59169c9c3aad3ce3aff74f4c74dc85274f100672))
 - **FEAT**: Added MCP server client. ([dd10b17e](https://github.com/mathrunet/flutter_masamune/commit/dd10b17ea55b98732da59d09d07549910bef4eb0))

## 2.3.14

 - Update a dependency to the latest release.

## 2.3.13

 - Update a dependency to the latest release.

## 2.3.12

 - Update a dependency to the latest release.

## 2.3.11

 - **DOCS**: Add Github badge. ([f43beb54](https://github.com/mathrunet/flutter_masamune/commit/f43beb54ebcbac9c24233bbae139fbb8ac87cb6a))
 - **DOCS**: Up-to-date changes around SNS. ([de4980a9](https://github.com/mathrunet/flutter_masamune/commit/de4980a99c46835ab2558591a81debe00856163a))

## 2.3.10

 - Update a dependency to the latest release.

## 2.3.9

 - Update a dependency to the latest release.

## 2.3.8

 - Update a dependency to the latest release.

## 2.3.7

 - Update a dependency to the latest release.

## 2.3.6

 - Update a dependency to the latest release.

## 2.3.5

 - Update a dependency to the latest release.

## 2.3.4

 - Update a dependency to the latest release.

## 2.3.3

 - Update a dependency to the latest release.

## 2.3.2

 - Update a dependency to the latest release.

## 2.3.1

 - Update a dependency to the latest release.

## 2.3.0

 - **FIX**: AIThread operation check completed. ([e6cc6ea0](https://github.com/mathrunet/flutter_masamune/commit/e6cc6ea0cbb09134f5dc7b1cf3da5adc88fb92de))
 - **FIX**: Check operation and fix defects. ([82eabeab](https://github.com/mathrunet/flutter_masamune/commit/82eabeabf05582792b40f2d3ac8a52f4a96029d2))
 - **FEAT**: Implemented a mechanism to record tokens. ([ef752bb8](https://github.com/mathrunet/flutter_masamune/commit/ef752bb89efbf3a293ed49298223fdc0f6c359e7))

## 2.2.4

 - Update a dependency to the latest release.

## 2.2.3

 - Update a dependency to the latest release.

## 2.2.2

 - Update a dependency to the latest release.

## 2.2.1

 - **FIX**: Add AIFileType and manage MimeType. ([3852fcc5](https://github.com/mathrunet/flutter_masamune/commit/3852fcc5f0f28ee070da90b80a33535fbe1bd93b))
 - **FIX**: Export masamune_ai. ([23449a85](https://github.com/mathrunet/flutter_masamune/commit/23449a85d9f6ab8a8b18639dd38312acead85b00))

## 2.2.0

 - **FEAT**: Maintain controllers and other equipment for AI. ([ed9b8376](https://github.com/mathrunet/flutter_masamune/commit/ed9b83766fc557b950ddd8de6cc8b0fc71f347e9))

## 2.1.0

 - **FEAT**: Initial commit. ([cffc92eb](https://github.com/mathrunet/flutter_masamune/commit/cffc92ebdf90431f60c381fa8903e5eab313508f))
