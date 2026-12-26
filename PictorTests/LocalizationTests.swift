import XCTest
@testable import Pictor

final class LocalizationTests: XCTestCase {
    private var savedLanguage: String?

    override func setUp() {
        super.setUp()
        savedLanguage = UserDefaults.standard.string(forKey: "appLanguage")
    }

    override func tearDown() {
        if let savedLanguage {
            UserDefaults.standard.set(savedLanguage, forKey: "appLanguage")
        } else {
            UserDefaults.standard.removeObject(forKey: "appLanguage")
        }
        super.tearDown()
    }

    func testDefaultsToChinese() {
        UserDefaults.standard.removeObject(forKey: "appLanguage")
        XCTAssertEqual(L10n.language, .chinese)
        XCTAssertEqual(L10n.t("File", "文件"), "文件")
        XCTAssertEqual(ToolKind.pencil.title, "铅笔")
    }

    func testSwitchingToEnglishChangesStringsAndNotifies() {
        UserDefaults.standard.removeObject(forKey: "appLanguage")
        let expectation = expectation(forNotification: L10n.languageDidChange, object: nil)
        L10n.language = .english
        wait(for: [expectation], timeout: 1)
        XCTAssertEqual(L10n.t("File", "文件"), "File")
        XCTAssertEqual(ToolKind.pencil.title, "Pencil")
    }

    func testSwitchingBackToChinesePersists() {
        L10n.language = .english
        L10n.language = .chinese
        XCTAssertEqual(UserDefaults.standard.string(forKey: "appLanguage"), AppLanguage.chinese.rawValue)
        XCTAssertEqual(L10n.t("File", "文件"), "文件")
    }

    func testUnknownStoredValueFallsBackToChinese() {
        UserDefaults.standard.set("fr", forKey: "appLanguage")
        XCTAssertEqual(L10n.language, .chinese)
    }
}
