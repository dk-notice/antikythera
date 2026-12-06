/// One gear's published dimensions. Millimeters; teeth are counted around the whole wheel.
public struct GearSpec: Sendable, Equatable {
    /// A round hole in a spoke, where an arbor turns.
    public struct Bearing: Sendable, Equatable {
        /// Which spoke, counted clockwise seen from the front from the first.
        public let spoke: Int
        /// The center's distance from the gear's axis.
        public let radius: Double
    }

    /// The 2021 label [F2021-SI Table S8]: a letter for the arbor, a number for the place on it.
    public let label: String
    public let teeth: Int
    public let module: Double
    public let pitchRadius: Double
    public let tipRadius: Double
    public let rootRadius: Double
    public let thickness: Double
    /// Spokes joining the rim to the hub; 0 for a solid disc.
    public let spokes: Int
    /// Where the first spoke points with the gear unturned: radians clockwise from 12 o'clock
    /// seen from the front. The others follow clockwise, evenly spaced.
    public let firstSpoke: Double
    public let bearings: [Bearing]

    /// The main drive wheel: turned by the crank through the contrate gear a1, once per year.
    /// Teeth and sizes [F2021-SI Table S8, p.24]. Its four spokes A, B, C, D stand at 1, 4, 7 and
    /// 10 o'clock in Fragment A [F2021-SI §5.1, Fig. S9], and unturned b1 is taken that way
    /// (chosen: step 3 sets b1's angle against the zodiac). Spokes B and C have round holes 27.0
    /// and 25.6 mm from the axis [F2021-SI Fig. S12].
    public static let b1 = GearSpec(
        label: "b1", teeth: 223, module: 0.578, pitchRadius: 64.4, tipRadius: 65.0, rootRadius: 63.8,
        thickness: 2.7, spokes: 4, firstSpoke: Double.pi / 6,                     // [F2021-SI Table S8, §5.1]
        bearings: [Bearing(spoke: 1, radius: 27.0), Bearing(spoke: 2, radius: 25.6)])  // [F2021-SI Fig. S12]
}
