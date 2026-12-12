import DesignKit
import Foundation
import Testing

struct ProblemTests {
    struct ServerError: ProblemCoded { var problemCode: String { "DB 42501" } }

    @Test func offlineSaysSoWhateverTheAction() throws {
        let problem = try #require(Problem(URLError(.notConnectedToInternet), trying: "send your poke"))
        #expect(problem.message == "You're offline. Try again once you're back.")
        #expect(problem.detail == "URL -1009")
    }

    @Test func otherErrorsSayWhatDidntHappen() throws {
        let problem = try #require(Problem(ServerError(), trying: "send your poke"))
        #expect(problem.message == "Couldn't send your poke. Try again in a moment.")
    }

    @Test func hintReplacesTryAgain() throws {
        let problem = try #require(Problem(ServerError(), trying: "load it", hint: "Pull down to try again."))
        #expect(problem.message == "Couldn't load it. Pull down to try again.")
    }

    @Test func codeGoesInTheDetailNeverTheSentence() throws {
        let problem = try #require(Problem(ServerError(), trying: "save"))
        #expect(problem.detail == "DB 42501")
        #expect(!problem.message.contains("42501"))
    }

    @Test func cancellingIsNoProblem() {
        #expect(Problem(CancellationError(), trying: "save") == nil)
        #expect(Problem(URLError(.cancelled), trying: "save") == nil)
    }

    @Test func uncodedErrorsSayTheirDomainAndNumber() {
        let error = NSError(domain: "Example", code: 7)
        #expect(Problem.code(error) == "Example 7")
    }
}
