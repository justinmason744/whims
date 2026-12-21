import Foundation
import Testing
import WhimsCore

@Suite("Feeling")
struct FeelingTests {
    @Test func sixPresetsInOrder() {
        #expect(FeelingPreset.allCases == [.brave, .giddy, .lucky, .proud, .awkward, .relieved])
    }

    @Test func presetUsesItsOwnFaceAndPaint() {
        let feeling = Feeling.preset(.lucky)
        #expect(feeling.face == .lucky)
        #expect(feeling.paint == .lucky)
        #expect(feeling.name == "lucky")
    }

    @Test func customFeelingBorrowsAFaceAndAPaint() throws {
        let custom = try #require(CustomFeeling(name: "  confused ", face: .awkward, paint: .relieved))
        let feeling = Feeling.custom(custom)
        #expect(feeling.name == "confused")
        #expect(feeling.face == .awkward)
        #expect(feeling.paint == .relieved)
    }

    @Test func customFeelingNeedsAShortName() {
        #expect(CustomFeeling(name: "   ", face: .brave, paint: .brave) == nil)
        #expect(CustomFeeling(name: String(repeating: "a", count: 25), face: .brave, paint: .brave) == nil)
        #expect(CustomFeeling(name: String(repeating: "a", count: 24), face: .brave, paint: .brave) != nil)
    }

    @Test func presetCodesAsAPlainString() throws {
        let json = try JSONEncoder().encode([Feeling.preset(.giddy)])
        #expect(String(bytes: json, encoding: .utf8) == #"["giddy"]"#)
    }

    @Test func customRoundTrips() throws {
        let feeling = try Feeling.custom(#require(CustomFeeling(name: "lucky-ish", face: .giddy, paint: .proud)))
        let back = try JSONDecoder().decode(Feeling.self, from: JSONEncoder().encode(feeling))
        #expect(back == feeling)
    }

    @Test func decodingRejectsUnknownPresetsAndBlankCustomNames() {
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Feeling.self, from: Data(#""nervous""#.utf8)) }
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Feeling.self, from: Data(#"{"name":" ","face":"brave","paint":"brave"}"#.utf8))
        }
    }
}

@Suite("Note draft")
struct NoteDraftTests {
    let day = WhimDay(year: 2027, month: 1, day: 4)!
    let id = Note.ID(UUID(uuidString: "00000000-0000-0000-0000-000000000001")!)

    @Test func emptyDraftCannotBeSaved() {
        let draft = NoteDraft()
        #expect(draft.isEmpty)
        #expect(throws: NoteDraft.Invalid.empty) { try draft.makeNote(id: id, day: day, defaultAudience: .friends) }
    }

    @Test func whitespaceOnlyLineCountsAsEmpty() {
        #expect(NoteDraft(line: "  \n ").isEmpty)
    }

    @Test func lineOnlyNoteIsACard() throws {
        let note = try NoteDraft(line: "Her name is Biscuit.").makeNote(id: id, day: day, defaultAudience: .friends)
        #expect(note.media == .card)
        #expect(note.line == "Her name is Biscuit.")
        #expect(note.day == day)
        #expect(note.delivery == .local)
    }

    @Test func photoNoteKeepsThePhotoAndNoLine() throws {
        let photo = ImageRef("IMG_0042.heic")
        let note = try NoteDraft(photo: photo).makeNote(id: id, day: day, defaultAudience: .onlyMe)
        #expect(note.media == .photo(photo))
        #expect(note.line == nil)
    }

    @Test func feelingAloneIsEnough() throws {
        let note = try NoteDraft(feeling: .preset(.brave)).makeNote(id: id, day: day, defaultAudience: .friends)
        #expect(note.feeling == .preset(.brave))
    }

    @Test func lineIsTrimmedAndKeptToOneLine() throws {
        let note = try NoteDraft(line: "  Biscuit\n\nthe   corgi  ").makeNote(id: id, day: day, defaultAudience: .friends)
        #expect(note.line == "Biscuit the corgi")
    }

    @Test func lineHasALengthLimit() {
        let long = NoteDraft(line: String(repeating: "a", count: NoteDraft.maxLineLength + 1))
        #expect(throws: NoteDraft.Invalid.lineTooLong) { try long.makeNote(id: id, day: day, defaultAudience: .friends) }
    }

    @Test func firstNoteAsksForTheAudience() {
        let draft = NoteDraft(line: "Hi")
        #expect(draft.needsAudienceAsk(defaultAudience: nil))
        #expect(!draft.needsAudienceAsk(defaultAudience: .friends))
        #expect(throws: NoteDraft.Invalid.audienceNotChosen) { try draft.makeNote(id: id, day: day, defaultAudience: nil) }
    }

    @Test func perNoteOverrideWinsOverTheDefault() throws {
        var draft = NoteDraft(line: "Hi")
        draft.audienceOverride = .onlyMe
        #expect(!draft.needsAudienceAsk(defaultAudience: nil))
        #expect(try draft.makeNote(id: id, day: day, defaultAudience: .friends).audience == .onlyMe)
    }

    @Test func noOverrideUsesTheDefault() throws {
        #expect(try NoteDraft(line: "Hi").makeNote(id: id, day: day, defaultAudience: .friends).audience == .friends)
    }

    @Test func editingANoteStartsFromItsContentsAndKeepsItsAudience() throws {
        let original = try NoteDraft(photo: ImageRef("a.heic"), line: "Hi", feeling: .preset(.proud))
            .makeNote(id: id, day: day, defaultAudience: .onlyMe)
        let draft = NoteDraft(editing: original)
        #expect(draft.photo == ImageRef("a.heic"))
        #expect(draft.line == "Hi")
        #expect(draft.feeling == .preset(.proud))
        let edited = try draft.makeNote(id: original.id, day: day, defaultAudience: .friends)
        #expect(edited.audience == .onlyMe)
    }

    @Test func noteRoundTripsThroughJSON() throws {
        let note = try NoteDraft(photo: ImageRef("a.heic"), line: "Hi", feeling: .preset(.awkward))
            .makeNote(id: id, day: day, defaultAudience: .friends)
        let back = try JSONDecoder().decode(Note.self, from: JSONEncoder().encode(note))
        #expect(back == note)
    }
}
