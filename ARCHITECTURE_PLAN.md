# LaunchFrame Core Architecture Plan

## 1) Scope (Core v1)
LaunchFrame Core v1 is an offline macOS SwiftUI app for composing App Store screenshots with:
- device preset canvas sizes,
- screenshot placement (scale + position),
- title/subtitle editing,
- background color or gradient,
- PNG export,
- local project save/load.

No video, AI, monetization, auth, or complex template systems are included in Core v1.

## 2) Architectural principles
- SwiftUI + MVVM.
- Clear separation: UI, state, domain models, services.
- Addon-ready folder boundaries without a heavy plugin runtime.
- Centralized constants and preset definitions (no UI magic numbers).
- Practical and readable code, beginner-friendly naming.

## 3) Modules and ownership

### App/
- App entry and root wiring.
- Dependency creation for ViewModels/services.

### Core/
- `DevicePresets/`: preset enum and dimensions.
- `Canvas/`: preview canvas rendering and drop zone behavior.
- `Editor/`: controls panel (title/subtitle/colors/transform/actions).
- `ImageImport/`: drag-and-drop + file import handling.
- `Export/`: PNG rendering/export.
- `ProjectStorage/`: local project JSON save/load.

### Shared/
- `Models/`: project data structures.
- `ViewModels/`: `LaunchFrameViewModel` as single source of truth for Core v1.
- `Constants/`: spacing, panel widths, slider ranges, defaults.
- `Theme/`: basic visual tokens.
- `Utilities/`: small shared helpers (color conversion).

### Addons/
Reserved namespaces for future independent features:
- DeviceFrames
- Templates
- BatchExport
- TextPresets
- ScreenshotSets
- VideoBuilder
- AICopyAssistant

## 4) Data model
`LaunchFrameProject` stores all composition state needed to re-open work:
- selected device preset,
- title/subtitle,
- background color,
- gradient enabled flag,
- screenshot transform (scale, x, y),
- optional imported screenshot as PNG data.

The model is Codable to support local JSON project files.

## 5) MVVM flow
- **View**: renders controls + preview and forwards user intents.
- **ViewModel**:
  - holds editable state,
  - validates/clamps values where needed,
  - calls services for import/export/save/load,
  - maps between UI state and `LaunchFrameProject`.
- **Services**:
  - `ImageImportService`: file URL -> `NSImage` + PNG data.
  - `ProjectStorageService`: save/load JSON `.launchframe`.
  - `ExportService`: render composition view and write `.png`.

## 6) Export strategy
Use SwiftUI `ImageRenderer` with explicit pixel target from selected preset.
- Render dedicated export composition view.
- Write PNG via `NSBitmapImageRep`.
- Keep export logic out of UI code (service owned).

## 7) Addon-ready strategy (without plugin complexity)
- Keep Addons in dedicated folders and separate namespaces.
- Core does not dynamically discover addons yet.
- Future addons can:
  - extend model via optional fields/versioning,
  - add sidebar sections,
  - add export pipelines.

## 8) Future evolution
Suggested next steps after Core v1:
1. Multiple screenshot pages per project.
2. Device frame overlay addon.
3. Style/template presets addon.
4. Batch export by device set.
5. Video builder pipeline (separate core module).

