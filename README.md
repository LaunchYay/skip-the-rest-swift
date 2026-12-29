# skip-the-rest-swift

What online software costs for a team of a given size, with the maker's own page behind each price. A Swift client for the free API of [Skip The Rest](https://skiptherest.com), with nothing but Foundation. No key and no account. The tests run on Linux, also against the real API. It is written for macOS, iOS, tvOS, watchOS and visionOS as well: [open an issue](https://github.com/LaunchYay/skip-the-rest-swift/issues) if something is wrong there.

```swift
.package(url: "https://github.com/LaunchYay/skip-the-rest-swift.git", from: "0.1.0")
```

```swift
import SkipTheRest

let cost = try await SkipTheRest().cost(of: "calendly", people: 7)
print(cost.name, cost.price.says)
for source in cost.price.seenAt ?? [] {
    print("seen on", source.seen ?? "", "at", source.page?.absoluteString ?? "")
}
```

- `cost(of:people:pay:)`: the plan a team of that size needs, the sum per month and per year, how the sum is made, and where it was seen.
- `changes(at:since:)`: prices that went up or down, plans that came or went, since a day.
- `kinds()`: which [kinds of software](https://skiptherest.com/kinds) the API covers.

## Good to know

- It covers the software that small teams use, such as booking, CRM, help desks, invoicing and time tracking. A tool that isn't there throws a `Refusal` that says so.
- `aMonth` and `aYear` are nil when a maker names no price. `says` tells you why.
- A price is in the currency its maker asks for. Nothing is converted.
- Prices change. `seen` is the day on which a price was last seen on its maker's page, so show that day with it.
- What is sent: the name of the tool, the number of people and the version of this package. The [privacy page](https://skiptherest.com/privacy) says what is kept.

The same for [Go](https://pkg.go.dev/github.com/LaunchYay/skip-the-rest-go) and [Rust](https://docs.rs/skip-the-rest). MIT licence.
