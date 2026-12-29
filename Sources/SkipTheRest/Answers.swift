import Foundation

/// What a tool costs for one team.
public struct Cost: Decodable, Equatable, Sendable {
    /// Its name in the API.
    public let tool: String
    /// The name that people know.
    public let name: String
    /// The page about it, for the same number of people.
    public let page: URL?
    public let price: Price
    /// The price for smaller and larger teams.
    public let others: [Step]?

    enum CodingKeys: String, CodingKey {
        case tool, name, page, price = "costs", others = "with_more_or_less"
    }
}

/// The price for one team.
public struct Price: Decodable, Equatable, Sendable {
    /// The price in words. Also "free", "on request" or "not known".
    public let says: String
    /// Nil when the maker names no price.
    public let aMonth: Double?
    /// Nil when the maker names no price.
    public let aYear: Double?
    /// The amount of something that is paid once.
    public let once: Double?
    /// The currency the maker asks for, such as "usd". Nothing is converted.
    public let currency: String?
    /// The plan that a team of this size needs.
    public let plan: String?
    /// How the sum is made.
    public let how: String?
    /// The maker's pages behind the price.
    public let seenAt: [Source]?

    enum CodingKeys: String, CodingKey {
        case says, aMonth = "a_month", aYear = "a_year", once, currency, plan, how, seenAt = "seen_at"
    }
}

/// A page of the maker that shows a price.
public struct Source: Decodable, Equatable, Sendable {
    public let page: URL?
    /// The words that stand there.
    public let words: String?
    /// The day on which those words were last seen there, as 2026-12-27.
    public let seen: String?
}

/// The price for a smaller or larger team, in words.
public struct Step: Decodable, Equatable, Sendable {
    public let team: String
    public let costs: String
    public let plan: String?

    enum CodingKeys: String, CodingKey { case team = "for", costs, plan }
}

/// Something that changed at a tool: a price, a plan, a limit, or the tool stopped.
public struct Change: Decodable, Equatable, Sendable {
    public let day: String
    public let tool: String
    public let name: String?
    public let what: String?
    public let says: String?
    public let was: String?
    public let now: String?
    /// Nil when the change says nothing about the price.
    public let dearer: Bool?
}

/// A kind of software that the API covers.
public struct Kind: Decodable, Equatable, Sendable {
    public let kind: String
    public let name: String
    /// How many tools of this kind there are.
    public let tools: Int?
    public let page: URL?
}
