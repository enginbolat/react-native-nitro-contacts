# @enginnblt/react-native-nitro-contacts

High-performance React Native contacts library built with **JSI** and [Nitro Modules](https://github.com/mrousavy/nitro). Access the device address book with minimal overhead and full TypeScript support.

## Features

- **JSI (Hybrid Objects)** — No bridge; synchronous where it matters, async for heavy work
- **Universal support** — Works with both **New Architecture** and **Old Architecture**
- **Typed API** — Full TypeScript types: `Contact`, `PostalAddress`, `LabeledValue`, `PermissionStatus`
- **Single hook** — `useContacts()` handles permissions, loading, errors, and refresh
- **Dual platform support** — Works with both Expo and React Native CLI

## Requirements

| Requirement | Minimum |
|-------------|---------|
| React Native | **0.75.0+** |
| iOS | 13.0+ |
| Android | API 21+ |
| Expo SDK | **52+** |

> Nitro Modules requires React Native 0.75+ due to its use of `jsi::NativeState`. Older versions (RN 0.73/0.74, Expo SDK 50/51) are **not supported**.

### Compatibility Matrix

| Expo SDK | React Native | Supported |
|----------|-------------|-----------|
| SDK 50   | 0.73.x      | No |
| SDK 51   | 0.74.x      | No |
| SDK 52   | 0.76.x      | Yes |
| SDK 53   | 0.77.x      | Yes |
| SDK 54   | 0.81.x      | Yes |

## Installation

```bash
npm install @enginnblt/react-native-nitro-contacts
# or
yarn add @enginnblt/react-native-nitro-contacts
# or
bun add @enginnblt/react-native-nitro-contacts
```

> `react-native-nitro-modules` is a peer dependency and will be installed automatically by npm 7+ / yarn / bun.

### Expo

Add the config plugin to your `app.json` or `app.config.js`:

```json
{
  "expo": {
    "plugins": [
      [
        "@enginnblt/react-native-nitro-contacts",
        {
          "contactsPermissionText": "This app needs access to your contacts."
        }
      ]
    ]
  }
}
```

Then rebuild:

```bash
npx expo prebuild --clean
```

The config plugin automatically adds:
- `NSContactsUsageDescription` to `Info.plist` (iOS)
- `READ_CONTACTS` permission to `AndroidManifest.xml` (Android)

### React Native CLI

**iOS:**

```bash
cd ios && pod install && cd ..
```

Add to your `Info.plist`:

```xml
<key>NSContactsUsageDescription</key>
<string>This app needs access to your contacts.</string>
```

**Android:**

Add to your `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.READ_CONTACTS" />
```

Autolinking via `react-native.config.js` handles the rest.

## Usage

```tsx
import { useContacts, PermissionStatus, type Contact } from '@enginnblt/react-native-nitro-contacts'

function ContactsScreen() {
  const { contacts, status, isLoading, error, requestPermission, refresh } = useContacts()

  if (isLoading) return <Loading />
  if (error) return <Error onRetry={refresh} message={error.message} />
  if (status !== PermissionStatus.GRANTED) {
    return <Button onPress={requestPermission} title="Grant access" />
  }

  return (
    <FlatList
      data={contacts}
      keyExtractor={(c) => c.id}
      renderItem={({ item }) => <ContactRow contact={item} />}
    />
  )
}
```

## API

### `useContacts()`

| Property            | Type                    | Description                          |
|---------------------|-------------------------|--------------------------------------|
| `contacts`          | `Contact[]`             | List of contacts (empty until granted) |
| `status`            | `PermissionStatus`      | `GRANTED` \| `DENIED` \| `NOT_DETERMINED` \| `LIMITED` |
| `isLoading`         | `boolean`               | Initial load or refresh in progress  |
| `error`             | `Error \| null`         | Last error if any                    |
| `requestPermission` | `() => Promise<boolean>`| Request permission (iOS/Android)      |
| `refresh`           | `() => Promise<void>`   | Reload contacts                      |

### Types

```typescript
interface Contact {
  id: string
  displayName: string
  givenName: string
  middleName: string
  familyName: string
  company: string
  jobTitle: string
  department: string
  note: string
  birthday?: string
  emails: LabeledValue[]
  phoneNumbers: LabeledValue[]
  postalAddresses: PostalAddress[]
  urlAddresses: LabeledValue[]
  thumbnailPath?: string
  hasImage: boolean
}

interface LabeledValue {
  id: string
  label: string
  value: string
}

interface PostalAddress {
  street: string
  city: string
  state: string
  postalCode: string
  country: string
  isoCountryCode: string
  label: string
}

enum PermissionStatus {
  GRANTED,
  DENIED,
  NOT_DETERMINED,
  LIMITED,
}
```

## Troubleshooting

### Pod install fails: "Unable to find a specification for NitroModules"

This means `react-native-nitro-modules` isn't installed. It should be auto-installed as a peer dependency. If not:

```bash
npm install react-native-nitro-modules
cd ios && pod install
```

### Android: "react-native-nitro-modules not found"

```bash
npm install react-native-nitro-modules
cd android && ./gradlew clean && cd ..
```

### Expo: Config plugin not found

Make sure you use the scoped package name in `app.json`:

```json
{
  "plugins": [["@enginnblt/react-native-nitro-contacts", { ... }]]
}
```

### Expo SDK 50/51: "Unable to find NitroModules"

Expo SDK 50 (RN 0.73) and SDK 51 (RN 0.74) are **not supported**. Nitro Modules requires React Native 0.75+ due to its use of `jsi::NativeState`. Upgrade to Expo SDK 52 or later.

## Architecture

Built with [Nitro Modules](https://github.com/mrousavy/nitro) using JSI for high-performance synchronous native access.

- **Peer dependency model** — `react-native-nitro-modules` is a peer dependency (auto-installed by modern package managers). Same pattern as [react-native-mmkv](https://github.com/mrousavy/react-native-mmkv).
- **Expo** — Config Plugin (`app.plugin.js`) injects permissions during `expo prebuild`
- **React Native CLI** — Autolinking via `react-native.config.js`

## Contributing

Contributions are welcome! Please open an issue or pull request on [GitHub](https://github.com/enginbolat/react-native-nitro-contacts).

## License

MIT - Copyright (c) 2024 Engin Bolat
