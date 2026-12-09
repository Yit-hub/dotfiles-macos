import Carbon
import Foundation

// Helpers for reading and switching macOS keyboard layouts through the
// Carbon Text Input Source API (same mechanism as the input menu).

func stringProperty(_ source: TISInputSource, _ key: CFString) -> String? {
    guard let raw = TISGetInputSourceProperty(source, key) else { return nil }
    return Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
}

func enabledLayouts() -> [TISInputSource] {
    let conditions = [
        kTISPropertyInputSourceCategory: kTISCategoryKeyboardInputSource!,
        kTISPropertyInputSourceIsEnabled: true,
        kTISPropertyInputSourceType: kTISTypeKeyboardLayout!,
    ] as CFDictionary

    guard let list = TISCreateInputSourceList(conditions, false)?.takeRetainedValue() else {
        return []
    }

    var sources: [TISInputSource] = []
    for index in 0 ..< CFArrayGetCount(list) {
        let element = CFArrayGetValueAtIndex(list, index)
        sources.append(unsafeBitCast(element, to: TISInputSource.self))
    }
    return sources
}

func currentLayout() -> TISInputSource? {
    return TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue()
}

func statusLine() -> String {
    let sources = enabledLayouts()
    let name = currentLayout().flatMap { stringProperty($0, kTISPropertyLocalizedName) } ?? ""
    return "\(sources.count)|\(name)"
}

func cycleLayout() -> String {
    let sources = enabledLayouts()
    guard !sources.isEmpty else { return statusLine() }

    var next = sources[0]
    if let currentID = currentLayout().flatMap({ stringProperty($0, kTISPropertyInputSourceID) }),
       let index = sources.firstIndex(where: { stringProperty($0, kTISPropertyInputSourceID) == currentID }) {
        next = sources[(index + 1) % sources.count]
    }

    TISSelectInputSource(next)
    let name = stringProperty(next, kTISPropertyLocalizedName) ?? ""
    return "\(sources.count)|\(name)"
}

let command = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "status"

switch command {
case "cycle":
    print(cycleLayout())
case "list":
    for source in enabledLayouts() {
        print(stringProperty(source, kTISPropertyLocalizedName) ?? "")
    }
default:
    print(statusLine())
}
