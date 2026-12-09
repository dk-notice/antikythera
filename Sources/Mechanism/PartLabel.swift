/// What the plates and brackets are labelled with, and on which faces (step 20c,
/// docs/features/labels.md): a straight maker's stamp naming the part and where it comes from,
/// "Strap · recon.", "D-plate · survives", built from `Connections` like the gears' labels
/// (`GearLabel`) and never typed in.
///
/// Only the faces that look onto the gearing: the dial faces (the Back Plate's back, the Dial
/// and Parapegma Plates' fronts) are kept for the dials and the inscriptions (owner, 2026-12-08,
/// step 20c proposal). The back pointers' brackets are left out: round hubs a few millimeters
/// across with the pointer lying over them, and one mesh drawn for both (step 20c).
public enum PartLabel {
    /// A part that can carry a label: its name in `Connections`, the faces that do, and whether it
    /// is a plate (larger letters, up to 3 mm) or a bracket or bar (the gears' sizes).
    public struct Entry: Sendable {
        public let name: String
        public let front: Bool
        public let back: Bool
        public let isPlate: Bool
        /// A round plate, labelled round its rim like a gear rather than in a straight line
        /// (owner, 2026-12-08).
        public var isRound = false
    }

    public static let parts: [Entry] = [
        Entry(name: "Back Plate", front: true, back: false, isPlate: true),
        Entry(name: "Dial Plate", front: false, back: true, isPlate: true),
        Entry(name: "Parapegma Plate", front: false, back: true, isPlate: true),
        Entry(name: "Circular Plate", front: true, back: true, isPlate: true, isRound: true),
        Entry(name: "Sub-Plate", front: true, back: true, isPlate: true, isRound: true),
        Entry(name: "Strap", front: true, back: true, isPlate: true),
        Entry(name: "D-plate", front: true, back: true, isPlate: true),
        Entry(name: "Venus bracket", front: true, back: true, isPlate: false),
        Entry(name: "k2 bracket", front: true, back: true, isPlate: false),
        Entry(name: "Sub-Plate bar", front: true, back: true, isPlate: false),
        Entry(name: "mean Sun bar", front: true, back: true, isPlate: false),
        Entry(name: "true Sun pin arm", front: true, back: true, isPlate: false),
    ]

    public static func entry(_ name: String) -> Entry? { parts.first { $0.name == name } }

    /// The label's texts, longest first: the name and its source, then the name alone.
    public static func texts(for name: String) -> [String] {
        ["\(name) · \(GearLabel.source(of: name))", name]
    }
}
