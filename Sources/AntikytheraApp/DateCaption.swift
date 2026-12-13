import Mechanism

/// The date drawn in a movie frame's bottom left corner, as the window's label writes it:
/// "-0204-05-12 13:21:00 UT · 205 BC" (step 9a). On by default, since a movie of years passing is
/// hard to follow without it; `--caption off` leaves it out. Drawn by `PictureCaption`, with the
/// credit under it.
enum DateCaption {
    static func text(at moment: Moment) -> String {
        let date = CalendarDate(moment)
        return "\(date.description) UT · \(date.historicalYear)"
    }
}
