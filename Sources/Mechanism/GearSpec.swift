/// One gear's published dimensions. Millimeters; teeth are counted around the whole wheel.
public struct GearSpec: Sendable, Equatable {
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

    /// The main drive wheel: turned by the crank through the contrate gear a1, once per year.
    /// All numbers [F2021-SI Table S8, p.24]; its four dovetailed spokes [F2021-SI Fig. S12].
    public static let b1 = GearSpec(label: "b1", teeth: 223, module: 0.578, pitchRadius: 64.4,
                                    tipRadius: 65.0, rootRadius: 63.8, thickness: 2.7, spokes: 4)
}
