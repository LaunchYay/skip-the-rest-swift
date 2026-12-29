import Foundation
import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import SkipTheRest

final class ClientTests: XCTestCase {
    private func client(_ status: Int, _ body: String, asked: String? = nil) -> SkipTheRest {
        SkipTheRest(load: { request in
            if let asked { XCTAssertEqual(request.url?.absoluteString, asked) }
            return (Data(body.utf8), status)
        })
    }

    func testCost() async throws {
        let body = #"{"tool":"acme","name":"Acme","page":"https://skiptherest.com/tools/acme?people=7","costs":{"says":"$84 a month","a_month":84,"a_year":1008,"currency":"usd","plan":"Standard","seen_at":[{"page":"https://acme.test/pricing","words":"$12 /seat/mo","seen":"2026-12-27"}]},"with_more_or_less":[{"for":"1 person","costs":"free","plan":"Free"}]}"#
        let cost = try await client(200, body, asked: "https://skiptherest.com/api/cost?pay=year&people=7&tool=acme%20%2B%20co")
            .cost(of: "acme + co", people: 7, pay: .leastOverAYear)
        XCTAssertEqual(cost.price.aMonth, 84)
        XCTAssertEqual(cost.price.seenAt?.first?.seen, "2026-12-27")
        XCTAssertEqual(cost.others?.first?.team, "1 person")
    }

    func testPriceOnRequest() async throws {
        let cost = try await client(200, #"{"tool":"acme","name":"Acme","costs":{"says":"on request"}}"#).cost(of: "acme", people: 7)
        XCTAssertNil(cost.price.aMonth)
        XCTAssertEqual(cost.price.says, "on request")
    }

    func testUnknownTool() async throws {
        do {
            _ = try await client(404, #"{"error":"We don't have it."}"#).cost(of: "nobody", people: 1)
            XCTFail("it should say no")
        } catch let no as Refusal {
            XCTAssertEqual(no, Refusal(status: 404, says: "We don't have it."))
        }
    }

    func testChanges() async throws {
        let body = #"{"changes":[{"day":"2026-12-01","tool":"acme","name":"Acme","what":"price","says":"Standard went up","was":"$10","now":"$12","dearer":true},{"day":"2026-12-02","tool":"acme","dearer":null}]}"#
        let changes = try await client(200, body).changes(at: "acme", since: "2026-11-01")
        XCTAssertEqual(changes.map(\.dearer), [true, nil])
    }

    /// Against the real API: LIVE=1 swift test
    func testLive() async throws {
        try XCTSkipIf(ProcessInfo.processInfo.environment["LIVE"] == nil, "set LIVE=1 to ask the real API")
        let client = SkipTheRest()
        let cost = try await client.cost(of: "calendly", people: 7)
        XCTAssertEqual(cost.name, "Calendly")
        XCTAssertFalse(cost.price.seenAt?.isEmpty ?? true)
        let kinds = try await client.kinds()
        XCTAssertFalse(kinds.isEmpty)
        _ = try await client.changes(at: "calendly", since: "2026-01-01")
        do {
            _ = try await client.cost(of: "no-such-tool-here", people: 1)
            XCTFail("it should say no")
        } catch let no as Refusal {
            XCTAssertFalse(no.says.isEmpty)
        }
    }
}
