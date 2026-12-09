import Foundation

enum ForumPageNavigationParser {
    enum Template {
        case forum
        case userSpace
    }

    static func parse(in document: Document, template: Template = .forum) -> ForumPageNavigation? {
        guard let pager = document.selectFirst(".pg") else { return nil }
        let markedPage = pager.firstText("strong").flatMap(Int.init)
        let pagerText = pager.normalizedText()
        switch template {
        case .forum:
            let totalPages = HTMLTextExtractor.firstMatch(pattern: #"/\s*(\d+)\s*页"#, in: pagerText)?
                .dropFirst()
                .first
                .flatMap(Int.init)
                ?? HTMLTextExtractor.firstMatch(pattern: #"\.\.\s*(\d+)"#, in: pagerText)?
                .dropFirst()
                .first
                .flatMap(Int.init)
            return ForumPageNavigation(currentPage: markedPage ?? 1, totalPages: totalPages)
        case .userSpace:
            let currentPage = markedPage ?? previousNextPagerCurrentPage(in: pager) ?? 1
            let parsedTotal = HTMLTextExtractor.firstMatch(pattern: #"共\s*(\d+)\s*页"#, in: pagerText)?
                .dropFirst()
                .first
                .flatMap(Int.init)
                ?? HTMLTextExtractor.matches(pattern: #"page=(\d+)"#, in: pager.html())
                .compactMap { $0.dropFirst().first.flatMap(Int.init) }
                .max()
            return ForumPageNavigation(currentPage: currentPage, totalPages: parsedTotal.map { max($0, currentPage) })
        }
    }

    private static func previousNextPagerCurrentPage(in pager: Element) -> Int? {
        if let previousPage = linkedPage(in: pager, selector: ".pgb a[href], a.prev[href]") {
            return previousPage + 1
        }
        if let nextPage = linkedPage(in: pager, selector: "a.nxt[href]") {
            return max(1, nextPage - 1)
        }
        return nil
    }

    private static func linkedPage(in pager: Element, selector: String) -> Int? {
        guard let href = pager.selectFirst(selector)?.attr("href") else { return nil }
        return HTMLTextExtractor.firstMatch(pattern: #"\bpage=(\d+)"#, in: href)?
            .dropFirst()
            .first
            .flatMap(Int.init)
    }
}
