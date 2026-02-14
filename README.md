# @enginnblt/react-native-nitro-contacts

High-performance React Native contacts library built with **JSI** and [Nitro Modules](https://github.com/mrousavy/nitro). Access the device address book with minimal overhead and full TypeScript support.

## Requirements

| Requirement | Minimum |
|-------------|---------|
| React Native | **0.75.0+** |
| iOS | 13.0+ |
| Android | API 21+ |
| Expo SDK | **52+** |

> Nitro Modules requires React Native 0.75+ due to its use of `jsi::NativeState`. Expo SDK 50/51 are **not supported**.

## Quick Install

```bash
npm install @enginnblt/react-native-nitro-contacts
```

> `react-native-nitro-modules` is a peer dependency and will be installed automatically.

See the [package README](./packages/react-native-nitro-contacts/README.md) for full installation instructions and API documentation.

## Monorepo Structure

| Path | Description |
|------|-------------|
| `packages/react-native-nitro-contacts` | Library source (TypeScript, Nitro spec, native iOS/Android) |
| `apps/example` | Expo example app (SDK 54) |

## Development

This repository uses **Bun** for package management.

```bash
# Install all dependencies
bun install

# Build the library
cd packages/react-native-nitro-contacts
bun run build

# Typecheck
bun run typecheck
```

### Running the Example App

```bash
cd apps/example

# iOS
bun run ios

# Android
bun run android
```

### Tech Stack

- **Runtime / package manager:** Bun
- **Native implementation:** Swift (iOS), Kotlin (Android) via Nitro Hybrid Objects
- **Codegen:** Nitrogen (from Nitro Modules)
- **Example app:** Expo SDK 54

## Publishing

```bash
cd packages/react-native-nitro-contacts
bun run build
npm publish
```

## Links

- [GitHub](https://github.com/enginbolat/react-native-nitro-contacts)
- [npm](https://www.npmjs.com/package/@enginnblt/react-native-nitro-contacts)
- [Nitro Modules](https://github.com/mrousavy/nitro)

## License

MIT - Copyright (c) 2024 Engin Bolat
