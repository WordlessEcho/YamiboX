import SwiftUI
import YamiboXCore

struct ForumRankListView: View {
    @Environment(\.forumTheme) private var theme
    @Environment(\.forumBlacklist) private var blacklist
    @State private var model: ForumRankListViewModel
    let onEntryTap: (ForumRankListEntry) -> Void
    let onAuthorTap: (String, String?) -> Void

    init(
        model: ForumRankListViewModel,
        onEntryTap: @escaping (ForumRankListEntry) -> Void,
        onAuthorTap: @escaping (String, String?) -> Void
    ) {
        _model = State(wrappedValue: model)
        self.onEntryTap = onEntryTap
        self.onAuthorTap = onAuthorTap
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    Color.clear.frame(height: 0).id("ranklist-top")
                    if let page = model.page {
                        optionRow(page.typeOptions)
                        optionRow(page.viewOptions)
                        optionRow(page.periodOptions)
                    }
                    content
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .refreshableWithTopIndicator(isRefreshing: model.isLoading && model.page != nil) {
                await model.refresh()
            }
            .onChange(of: model.target) { _, _ in proxy.scrollTo("ranklist-top", anchor: .top) }
        }
        .forumPageBackground()
        .tint(theme.accentText)
        .navigationTitle(L10n.string("forum.ranklist.title"))
        .yamiboInlineNavigationTitleDisplayMode()
        .task { await model.load() }
        .onDisappear { model.cancel() }
    }

    @ViewBuilder
    private func optionRow(_ options: [ForumRankListOption]) -> some View {
        if !options.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(options) { option in
                        Button {
                            Task { await model.select(option) }
                        } label: {
                            Text(option.title)
                                .font(.subheadline.weight(option.isSelected ? .semibold : .regular))
                                .foregroundStyle(option.isSelected ? theme.accentText : theme.secondaryText)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .forumCardBackground(cornerRadius: 14)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(option.isSelected ? .isSelected : [])
                    }
                }
            }
            .disabled(model.isLoading)
        }
    }

    @ViewBuilder
    private var content: some View {
        if model.isLoading && model.page == nil {
            ContentLoadingView(text: L10n.string("common.loading"))
        } else if let error = model.errorMessage, model.page == nil {
            failure(error)
        } else if let page = model.page {
            if let error = model.errorMessage { failure(error) }
            if page.entries.isEmpty {
                ContentUnavailableView(L10n.string("forum.ranklist.empty"), systemImage: "trophy")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
            } else if visibleEntries.isEmpty {
                ForumBlacklistEmptyView()
            }
            ForEach(visibleEntries) { entry in
                ForumRankListEntryRow(entry: entry, onTap: { onEntryTap(entry) }, onAuthorTap: onAuthorTap)
            }
            if let notice = page.notice {
                Text(notice)
                    .font(.footnote)
                    .foregroundStyle(theme.tertiaryText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var visibleEntries: [ForumRankListEntry] {
        (model.page?.entries ?? []).filter { entry in
            if case let .member(uid) = entry.subject, blacklist?.contains(uid) == true { return false }
            return blacklist?.contains(entry.authorID) != true
        }
    }

    private func failure(_ message: String) -> some View {
        LoadFailureView(message: message, details: model.errorDetails) { Task { await model.retry() } }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
    }
}

private struct ForumRankListEntryRow: View {
    @Environment(\.forumTheme) private var theme
    let entry: ForumRankListEntry
    let onTap: () -> Void
    let onAuthorTap: (String, String?) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(entry.rank)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(entry.rank <= 3 ? theme.accentText : theme.secondaryText)
                .frame(minWidth: 28, alignment: .center)
            if showsAvatar {
                ForumAvatarView(url: entry.avatarURL, size: 36)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(.body)
                    .foregroundStyle(theme.primaryText)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let authorName = entry.authorName {
                    if let authorID = entry.authorID {
                        Button(authorName) { onAuthorTap(authorID, authorName) }
                            .buttonStyle(.plain)
                            .font(.subheadline)
                            .foregroundStyle(theme.accentText)
                    } else {
                        Text(authorName)
                            .font(.subheadline)
                            .foregroundStyle(theme.secondaryText)
                    }
                }
                if !entry.details.isEmpty {
                    Text(entry.details.joined(separator: " · "))
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                }
            }
        }
        .padding(12)
        .forumCardBackground()
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: Text(entry.title), onTap)
    }

    private var showsAvatar: Bool {
        if case .member = entry.subject { return true }
        return entry.avatarURL != nil
    }
}
