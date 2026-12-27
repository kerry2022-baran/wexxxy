# Wexxxy

Wexxxy is a UIKit chat client designed for iOS 15 and arm64 iPhones running iOS 15 or later. It uses a monochrome frosted card interface, stores chats and API settings in `UserDefaults`, and sends requests to an OpenAI-compatible chat completions endpoint with `URLSession`.

## Open and build

Open `Wexxxy.xcodeproj` in Xcode on macOS, select an iPhone target, set your signing team, then build or archive the app. The deployment target is iOS 15.0. The project uses UIKit and AppDelegate only. No SceneDelegate or SwiftUI is included.

Open the in-app settings screen to enter an API base URL, API key, model name, and optional persona. For the base URL, use the API root such as `https://api.openai.com/v1`. Voice input requests microphone and speech recognition permission when first used.

## Source layout

- `Wexxxy/AppDelegate.swift` launches the UIKit navigation stack.
- `Wexxxy/ChatViewController.swift` provides chat, search entry, message composition, voice input, and the microphone permission card.
- `Wexxxy/ChatsViewController.swift` searches saved chat titles and messages and supports chat renaming.
- `Wexxxy/SettingsViewController.swift` edits API configuration and monochrome control panel preferences.
- `Wexxxy/APIClient.swift`, `Wexxxy/ChatStore.swift`, and `Wexxxy/SpeechInputController.swift` provide networking, persistence, and speech recognition.
- `Wexxxy/Assets.xcassets` contains the bundled W app icon.

Run `./build_zip.sh` from macOS to create `Wexxxy.zip` beside this project.

The Codemagic workflow uses Xcode 16.4 and targets iOS 15.0 or later. This does not support iPhone 6, whose maximum iOS version is iOS 12.5.7.
