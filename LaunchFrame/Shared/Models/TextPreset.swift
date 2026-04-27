import Foundation

enum TextPresetCategory: String, CaseIterable, Codable, Identifiable {
    case hero = "Hero"
    case feature = "Feature"
    case simplicity = "Simplicity"
    case creativity = "Creativity"
    case privacy = "Privacy"
    case productivity = "Productivity"
    case darkMode = "Dark Mode"
    case iPad = "iPad"
    case finalCTA = "Final CTA"

    var id: String { rawValue }
}

struct TextPreset: Identifiable, Hashable {
    let id: String
    let displayName: String
    let category: TextPresetCategory
    let titleText: String
    let subtitleText: String
    let recommendedFor: String
    let tone: String?

    static let all: [TextPreset] = [
        TextPreset(id: "hero-think-without-limits", displayName: "Think without limits", category: .hero, titleText: "Think without limits", subtitleText: "An endless space for your ideas", recommendedFor: "Primary App Store hero", tone: "Aspirational"),
        TextPreset(id: "hero-your-thoughts-need-room", displayName: "Your thoughts need room", category: .hero, titleText: "Your thoughts need room", subtitleText: "Capture ideas on an infinite canvas", recommendedFor: "Opening screenshot", tone: "Warm"),
        TextPreset(id: "hero-where-ideas-begin", displayName: "Where ideas begin", category: .hero, titleText: "Where ideas begin", subtitleText: "Start with a blank infinity", recommendedFor: "Intro slide", tone: "Clean"),

        TextPreset(id: "feature-draw-freely", displayName: "Draw freely", category: .feature, titleText: "Draw freely", subtitleText: "Sketch, write and explore without pages", recommendedFor: "Core feature highlight", tone: "Direct"),
        TextPreset(id: "feature-keep-ideas-moving", displayName: "Keep ideas moving", category: .feature, titleText: "Keep ideas moving", subtitleText: "A canvas that flows with your thinking", recommendedFor: "Workflow screenshot", tone: "Fluid"),
        TextPreset(id: "feature-everything-in-one-space", displayName: "Everything in one space", category: .feature, titleText: "Everything in one space", subtitleText: "Notes, sketches and ideas together", recommendedFor: "Feature list visuals", tone: "Practical"),

        TextPreset(id: "simplicity-no-pages-no-pressure", displayName: "No pages. No pressure.", category: .simplicity, titleText: "No pages. No pressure.", subtitleText: "Just open, think and create", recommendedFor: "Minimalist angle", tone: "Calm"),
        TextPreset(id: "simplicity-simple-by-design", displayName: "Simple by design", category: .simplicity, titleText: "Simple by design", subtitleText: "Focus on ideas, not interface", recommendedFor: "UI simplicity message", tone: "Minimal"),
        TextPreset(id: "simplicity-quietly-powerful", displayName: "Quietly powerful", category: .simplicity, titleText: "Quietly powerful", subtitleText: "Minimal tools, maximum freedom", recommendedFor: "Value proposition", tone: "Confident"),

        TextPreset(id: "creativity-create-without-edges", displayName: "Create without edges", category: .creativity, titleText: "Create without edges", subtitleText: "Let thoughts move naturally", recommendedFor: "Creative audience", tone: "Expressive"),
        TextPreset(id: "creativity-think-visually", displayName: "Think visually", category: .creativity, titleText: "Think visually", subtitleText: "Ideas grow better in open space", recommendedFor: "Visual brainstorming", tone: "Inspiring"),
        TextPreset(id: "creativity-flow-state-ready", displayName: "Flow state ready", category: .creativity, titleText: "Flow state ready", subtitleText: "Stay inside your creative rhythm", recommendedFor: "Creative workflow", tone: "Energetic"),

        TextPreset(id: "privacy-your-space-stays-yours", displayName: "Your space stays yours", category: .privacy, titleText: "Your space stays yours", subtitleText: "Private by design", recommendedFor: "Privacy-focused page", tone: "Trust"),
        TextPreset(id: "privacy-quiet-by-default", displayName: "Quiet by default", category: .privacy, titleText: "Quiet by default", subtitleText: "No noise, no clutter, just canvas", recommendedFor: "Focus/privacy message", tone: "Calm"),
        TextPreset(id: "privacy-made-for-focus", displayName: "Made for focus", category: .privacy, titleText: "Made for focus", subtitleText: "A calm private workspace", recommendedFor: "Personal workspace positioning", tone: "Serene"),

        TextPreset(id: "productivity-start-fast", displayName: "Start fast", category: .productivity, titleText: "Start fast", subtitleText: "Capture thoughts instantly", recommendedFor: "Productivity audience", tone: "Fast"),
        TextPreset(id: "productivity-stay-organized-visually", displayName: "Stay organized visually", category: .productivity, titleText: "Stay organized visually", subtitleText: "Arrange ideas your way", recommendedFor: "Organization feature", tone: "Structured"),
        TextPreset(id: "productivity-faster-than-notes", displayName: "Faster than notes", category: .productivity, titleText: "Faster than notes", subtitleText: "Think at the speed of ideas", recommendedFor: "Speed/value message", tone: "Bold"),

        TextPreset(id: "dark-focus-after-dark", displayName: "Focus after dark", category: .darkMode, titleText: "Focus after dark", subtitleText: "Calm canvas for late-night ideas", recommendedFor: "Dark mode screenshots", tone: "Calm"),
        TextPreset(id: "dark-soft-on-the-eyes", displayName: "Soft on the eyes", category: .darkMode, titleText: "Soft on the eyes", subtitleText: "Designed for evening flow", recommendedFor: "Night usage visuals", tone: "Comfort"),
        TextPreset(id: "dark-night-ready-workspace", displayName: "Night-ready workspace", category: .darkMode, titleText: "Night-ready workspace", subtitleText: "Think comfortably anytime", recommendedFor: "Dark mode showcase", tone: "Practical"),

        TextPreset(id: "ipad-made-for-big-ideas", displayName: "Made for big ideas", category: .iPad, titleText: "Made for big ideas", subtitleText: "Use the space of your iPad", recommendedFor: "iPad screenshots", tone: "Expansive"),
        TextPreset(id: "ipad-think-wider", displayName: "Think wider", category: .iPad, titleText: "Think wider", subtitleText: "More room for sketches and flow", recommendedFor: "Large canvas focus", tone: "Creative"),
        TextPreset(id: "ipad-built-for-pencil", displayName: "Built for Apple Pencil", category: .iPad, titleText: "Built for Apple Pencil", subtitleText: "Natural room to create", recommendedFor: "Pencil-first use cases", tone: "Natural"),

        TextPreset(id: "cta-start-with-blank-infinity", displayName: "Start with a blank infinity", category: .finalCTA, titleText: "Start with a blank infinity", subtitleText: "Download and begin", recommendedFor: "Final screenshot CTA", tone: "Action"),
        TextPreset(id: "cta-create-your-quiet-space", displayName: "Create your quiet space", category: .finalCTA, titleText: "Create your quiet space", subtitleText: "Open Infinity Paper today", recommendedFor: "Final conversion slide", tone: "Warm"),
        TextPreset(id: "cta-your-next-idea-starts-here", displayName: "Your next idea starts here", category: .finalCTA, titleText: "Your next idea starts here", subtitleText: "Try it now", recommendedFor: "Closing CTA", tone: "Direct")
    ]
}
