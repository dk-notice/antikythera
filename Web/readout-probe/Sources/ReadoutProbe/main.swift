import Mechanism
import ModernSky

// `ReadoutProbe <date>` prints Mechanism's readout for that date, as `--readout --date <date>`
// does with the default options, then one line from ModernSky, so both portable modules are
// exercised. The date is the App's form (`-204-05-12`, `2000-01-01T12:00`).
if let text = CommandLine.arguments.dropFirst().first, let date = CalendarDate(text) {
    let moment = date.moment
    print(Readout.text(at: moment))
    let year = DeltaT.decimalYear(julianDay: moment.julianDay.doubleValue)
    print("modern sky delta t: \(DeltaT.seconds(decimalYear: year)) s")
} else {
    print("usage: ReadoutProbe <date>, e.g. ReadoutProbe -204-05-12")
}
