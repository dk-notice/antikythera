/// The moment the mechanism's dials start from: the first full moon of the Saros dial, 205 BC
/// (year −204) May 12 [F2014].
///
/// Step 1 takes it at 0h UT and sets every arbor's angle there to zero. Both are placeholders,
/// chosen: not published (step 1). Step 2's epoch check turns each published starting condition
/// into the arbor angles it requires and replaces them.
public enum Epoch {
    public static let date = CalendarDate(year: -204, month: 5, day: 12)!  // [F2014]
    public static let moment = date.moment
}
