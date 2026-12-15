import Mechanism
import Scene

// The functions JavaScript calls (step 73): Mechanism, Geometry and Scene's results as plain
// numbers and text (`Handoff`). `@_expose(wasm)` names each in the WebAssembly file's exports;
// on the Mac it does nothing, so this module builds there with the rest. Each returns 0 when it
// answered and 1 when it refused, the answer then being the reason as text.
//
// The scene's code is main-actor code, as the Mac's window calls it. A WebAssembly page has one
// thread, and every call arrives on it, so `MainActor.assumeIsolated` holds.

/// A block of `size` bytes for JavaScript to write an input into; freed with `wc_free`.
@_expose(wasm, "wc_alloc")
@_cdecl("wc_alloc")
public func wcAlloc(_ size: Int32) -> UnsafeMutableRawPointer {
    UnsafeMutableRawPointer.allocate(byteCount: Int(max(size, 1)), alignment: 8)
}

@_expose(wasm, "wc_free")
@_cdecl("wc_free")
public func wcFree(_ pointer: UnsafeMutableRawPointer?) {
    pointer?.deallocate()
}

/// Where the last answer starts in memory.
@_expose(wasm, "wc_answer")
@_cdecl("wc_answer")
public func wcAnswer() -> UnsafeRawPointer? {
    UnsafeRawPointer(Handoff.answer.baseAddress)
}

/// The last answer's length in bytes.
@_expose(wasm, "wc_answer_length")
@_cdecl("wc_answer_length")
public func wcAnswerLength() -> Int32 {
    Int32(Handoff.answer.count)
}

/// The readout for a date (the App's form, `-204-05-12`, `2000-01-01T12:00`) and the options'
/// codes (`OptionCodes`): the text `--readout --date` prints with the same options.
@_expose(wasm, "wc_readout")
@_cdecl("wc_readout")
public func wcReadout(_ date: UnsafeRawPointer?, _ dateLength: Int32, _ codes: UnsafeRawPointer?, _ codeCount: Int32) -> Int32 {
    answering {
        let (moment, options) = try momentAndOptions(date, dateLength, codes, codeCount)
        Handoff.answer(Readout.text(at: moment, options: options))
    }
}

/// Builds the scene, every mesh in its `MeshList`: about two seconds on the Mac, so a page does
/// it once, before anything else that needs the scene.
@_expose(wasm, "wc_build_scene")
@_cdecl("wc_build_scene")
public func wcBuildScene() -> Int32 {
    answering {
        try MainActor.assumeIsolated {
            if Built.scene == nil { Built.scene = try MechanismScene() }
        }
        Handoff.answer("")
    }
}

/// How many meshes the scene holds so far: lettering is added the first time it is drawn, so
/// the count grows after `wc_parts`.
@_expose(wasm, "wc_mesh_count")
@_cdecl("wc_mesh_count")
public func wcMeshCount() -> Int32 {
    MainActor.assumeIsolated { Int32(Built.scene?.meshes.count ?? 0) }
}

/// One mesh, as words (`MeshWords`).
@_expose(wasm, "wc_mesh")
@_cdecl("wc_mesh")
public func wcMesh(_ index: Int32) -> Int32 {
    answering {
        try MainActor.assumeIsolated {
            let scene = try Built.needed()
            guard index >= 0, Int(index) < scene.meshes.count else {
                throw Refusal("no mesh \(index): there are \(scene.meshes.count)")
            }
            Handoff.answer(MeshWords.words(of: scene.meshes[MeshHandle(index: Int(index))]))
        }
    }
}

/// Every part drawn at a date with the options' codes, the plates shown (`OptionCodes.plates`),
/// the restored letters (1) or not (0), and the lettering (0 Greek, 1 English), as words
/// (`PartWords`). Their names, one a line in the same order, are `wc_part_names`'s answer.
@_expose(wasm, "wc_parts")
@_cdecl("wc_parts")
public func wcParts(_ date: UnsafeRawPointer?, _ dateLength: Int32, _ codes: UnsafeRawPointer?, _ codeCount: Int32,
                    _ plates: Int32, _ restored: Int32, _ lettering: Int32) -> Int32 {
    answering {
        let (moment, options) = try momentAndOptions(date, dateLength, codes, codeCount)
        guard let shown = OptionCodes.plates(plates) else { throw Refusal("no plate has bit \(plates)") }
        guard restored == 0 || restored == 1 else { throw Refusal("restored letters need 0 or 1, not \(restored)") }
        guard lettering == 0 || lettering == 1 else { throw Refusal("lettering needs 0 (Greek) or 1 (English), not \(lettering)") }
        try MainActor.assumeIsolated {
            let parts = try Built.needed().parts(at: moment, plates: shown, options: options, restored: restored == 1,
                                                 lettering: lettering == 1 ? .english : .greek)
            Built.partNames = parts.map(\.name).joined(separator: "\n")
            Handoff.answer(PartWords.words(of: parts))
        }
    }
}

/// The names of the parts the last `wc_parts` answered, one a line.
@_expose(wasm, "wc_part_names")
@_cdecl("wc_part_names")
public func wcPartNames() -> Int32 {
    MainActor.assumeIsolated { Handoff.answer(Built.partNames) }
    return 0
}

/// The design manifest, as `--design-manifest` prints it (`DesignManifest`).
@_expose(wasm, "wc_design_manifest")
@_cdecl("wc_design_manifest")
public func wcDesignManifest() -> Int32 {
    answering {
        try MainActor.assumeIsolated {
            Handoff.answer(DesignManifest.text(of: try Built.needed()))
        }
    }
}

/// What has been built, kept between calls.
@MainActor
private enum Built {
    static var scene: MechanismScene?
    static var partNames = ""

    static func needed() throws(Refusal) -> MechanismScene {
        guard let scene else { throw Refusal("the scene isn't built: call wc_build_scene first") }
        return scene
    }
}

/// Runs `body`; a refusal or a thrown error becomes the answer, as text, and 1.
private func answering(_ body: () throws -> Void) -> Int32 {
    do {
        try body()
        return 0
    } catch let refusal as Refusal {
        Handoff.answer(refusal.reason)
        return 1
    } catch {
        Handoff.answer("\(error)")
        return 1
    }
}

private func momentAndOptions(_ date: UnsafeRawPointer?, _ dateLength: Int32, _ codes: UnsafeRawPointer?,
                              _ codeCount: Int32) throws(Refusal) -> (Moment, ReconstructionOptions) {
    // Checked before anything is read: a wild length from JavaScript would otherwise read
    // past the memory, a trap that leaves the core unusable (fresh-eyes review, step 74).
    guard dateLength <= 64 else { throw Refusal("a date is at most 64 bytes, not \(dateLength)") }
    guard codeCount == OptionCodes.count else {
        throw Refusal("options need \(OptionCodes.count) numbers, not \(codeCount)")
    }
    let text = Handoff.text(at: date, length: dateLength)
    guard let calendarDate = CalendarDate(text) else {
        throw Refusal("not a date: \(text) (e.g. -204-05-12, 2026-12-06T18:30)")
    }
    let moment = calendarDate.moment
    return (moment, try OptionCodes.options(Handoff.numbers(at: codes, count: codeCount), at: moment).get())
}
