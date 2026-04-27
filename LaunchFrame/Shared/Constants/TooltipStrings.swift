import Foundation

enum TooltipStrings {
    enum Sets {
        static let section = "Manage screenshot sets"
        static let row = "Select this set"
        static let setNameField = "Rename the selected set"
        static let appNameField = "Set the app name for exports"
        static let targetPlatformField = "Set the target platform label"
        static let addSet = "Add a new set"
        static let duplicateSet = "Duplicate the selected set"
        static let deleteSet = "Delete the selected set"
        static let renameSet = "Rename the selected set"
    }

    enum Pages {
        static let section = "Manage pages in the selected set"
        static let row = "Select this page"
        static let pageNameField = "Rename the selected page"
        static let addPage = "Add a new screenshot page"
        static let duplicatePage = "Duplicate the selected page"
        static let deletePage = "Delete the selected page"
        static let moveUp = "Move page up"
        static let moveDown = "Move page down"
    }

    enum Editor {
        static let devicePresetPicker = "Choose App Store screenshot size"
        static let titleField = "Edit page title text"
        static let subtitleField = "Edit page subtitle text"
        static let importImage = "Import screenshot from disk"
        static let backgroundColor = "Choose background color"
        static let gradientToggle = "Enable gradient background"
        static let scaleSlider = "Scale imported screenshot"
        static let xSlider = "Move image horizontally"
        static let ySlider = "Move image vertically"
    }

    enum Templates {
        static let picker = "Choose a template style"
        static let apply = "Apply template to selected page"
    }

    enum Typography {
        static let section = "Adjust title and subtitle typography"
        static let titleFont = "Choose title font"
        static let titleSize = "Adjust title font size"
        static let titleColor = "Choose title color"
        static let titleWeight = "Choose title font weight"
        static let titleYOffset = "Move title vertically"
        static let subtitleFont = "Choose subtitle font"
        static let subtitleSize = "Adjust subtitle font size"
        static let subtitleColor = "Choose subtitle color"
        static let subtitleWeight = "Choose subtitle font weight"
        static let subtitleYOffset = "Move subtitle vertically"
    }

    enum DeviceFrame {
        static let section = "Configure device frame around screenshot"
        static let enable = "Enable frame for selected screenshot"
        static let autoMatch = "Automatically match official frame to device preset"
        static let style = "Choose frame style"
        static let scale = "Scale screenshot and frame together"
        static let shadow = "Enable frame shadow"
        static let cornerRadius = "Adjust generic frame corner radius"
    }

    enum ColorPresets {
        static let section = "Apply modern color preset combinations"
        static let picker = "Choose a color preset"
        static let apply = "Apply color preset to selected page"
    }

    enum TextPresets {
        static let section = "Apply reusable marketing text pairs"
        static let category = "Filter text presets by category"
        static let picker = "Choose a text preset"
        static let apply = "Apply text preset to selected page"
        static let random = "Apply random preset from current category"
    }

    enum AppProfiles {
        static let section = "Manage reusable app setup profiles"
        static let picker = "Select app profile"
        static let add = "Add a new app profile"
        static let duplicate = "Duplicate selected app profile"
        static let delete = "Delete selected app profile"
        static let appName = "Set app name default"
        static let displayName = "Set profile display name"
        static let color = "Choose default color preset"
        static let template = "Choose default template style"
        static let exportProfile = "Choose default export profile"
        static let textCategory = "Choose default text preset category"
        static let targetPlatforms = "Set default target platforms separated by commas"
        static let exportHint = "Set export folder naming hint"
        static let notes = "Internal notes for this profile"
        static let applySet = "Apply profile defaults to current set"
        static let applyPage = "Apply profile defaults to selected page"
    }

    enum Export {
        static let profilePicker = "Choose export naming profile"
        static let exportPNG = "Export selected page as PNG"
        static let exportAllPages = "Export all pages in this set"
        static let exportAllSets = "Export all sets in this project"
    }

    enum Checklist {
        static let section = "Review pre-export validation issues"
        static let run = "Run checklist validation"
    }

    enum Preview {
        static let canvas = "Preview the selected screenshot page"
        static let dropTarget = "Drop a screenshot to import"
        static let sizePicker = "Adjust preview size in editor"
    }
}
