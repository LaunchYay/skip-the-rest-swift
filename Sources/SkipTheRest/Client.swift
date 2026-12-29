import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Asks the free API of [Skip The Rest](https://skiptherest.com) what online software costs.
///
/// No key and no account. The [API](https://skiptherest.com/api) takes 120 requests a minute, and this
/// client doesn't retry by itself.
///
/// ```swift
/// let cost = try await SkipTheRest().cost(of: "calendly", people: 7)
/// print(cost.name, cost.price.says)
/// ```
public struct SkipTheRest: Sendable {
    static let version = "0.1.0"

    /// How the team wants to pay.
    public enum Pay: String, Sendable, CaseIterable {
        /// The price by the month, with what a year at once would save beside it.
        case monthly = ""
        /// Whatever costs least over a year, a year at once included.
        case leastOverAYear = "year"
        /// Only what can be stopped any month.
        case anyMonth = "month"
    }

    typealias Load = @Sendable (URLRequest) async throws -> (Data, Int)
    let load: Load

    /// - Parameter session: does the requests.
    public init(session: URLSession = .shared) {
        load = { request in try await SkipTheRest.get(request, session) }
    }

    init(load: @escaping Load) {  // for the tests
        self.load = load
    }

    /// What a tool costs for so many people. The tool goes by its name or by the address of its site.
    public func cost(of tool: String, people: Int, pay: Pay = .monthly) async throws -> Cost {
        var query = ["tool": tool, "people": String(people)]
        if pay != .monthly { query["pay"] = pay.rawValue }
        return try await ask("cost", query)
    }

    /// What changed at a tool since a day, written as 2026-12-01.
    public func changes(at tool: String, since day: String) async throws -> [Change] {
        struct Answer: Decodable { let changes: [Change] }
        let answer: Answer = try await ask("changed", ["tool": tool, "since": day])
        return answer.changes
    }

    /// The kinds of software that the API covers.
    public func kinds() async throws -> [Kind] {
        struct Answer: Decodable { let kinds: [Kind] }
        let answer: Answer = try await ask("kinds", [:])
        return answer.kinds
    }

    private struct No: Decodable { let error: String }

    private func ask<Answer: Decodable>(_ path: String, _ query: [String: String]) async throws -> Answer {
        var parts = URLComponents(string: "https://skiptherest.com/api/\(path)")!
        if !query.isEmpty {
            // URLComponents leaves a plus as it is, and the server reads that as a space.
            parts.queryItems = query.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
            parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        }
        var request = URLRequest(url: parts.url!, timeoutInterval: 30)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("skip-the-rest-swift/\(Self.version)", forHTTPHeaderField: "User-Agent")
        let (data, status) = try await load(request)
        guard status == 200 else {
            let said = (try? JSONDecoder().decode(No.self, from: data))?.error
            throw Refusal(status: status, says: said ?? String(decoding: data.prefix(200), as: UTF8.self))
        }
        return try JSONDecoder().decode(Answer.self, from: data)
    }

    private static func get(_ request: URLRequest, _ session: URLSession) async throws -> (Data, Int) {
        let (data, response) = try await session.data(for: request)
        return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }
}

/// A no from the API in its own words, such as a tool that it doesn't have.
public struct Refusal: LocalizedError, Equatable, Sendable {
    public let status: Int
    public let says: String
    public var errorDescription: String? { "skiptherest.com answered \(status): \(says)" }
}
