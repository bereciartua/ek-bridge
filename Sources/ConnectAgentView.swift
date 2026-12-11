import SwiftUI

// Connect ▸ AI agent (§13.3). The token is never displayed: snippets point at
// the launcher or the token file, and Copy Token… asks first.

struct ConnectAgentTab: View {
    let model: BridgeAppModel
    let client: ClientView

    var body: some View {
        if !client.hasMCPToken {
            EmptyConnectCard(
                text: String(localized: "This connection has no MCP access yet."),
                button: String(localized: "Turn On MCP Access"), prominent: true) {
                model.turnOnMCPAccess(client.id)
            }
        } else if !model.bridge.isOn {
            EmptyConnectCard(
                text: String(localized: "\(AppIdentity.displayName) is paused, so agents can't connect."),
                button: String(localized: "Turn On \(AppIdentity.displayName)"), prominent: true) {
                model.setBridgeEnabled(true)
            }
        } else if !model.localMCPAllowed {
            EmptyConnectCard(
                text: String(localized: "The local MCP server is turned off in Settings ▸ Advanced."),
                button: String(localized: "Turn It On"), prominent: true) {
                model.setLocalMCPAllowed(true)
            }
        } else if let failure = model.mcpFailureText {
            EmptyConnectCard(text: String(localized: "The MCP server couldn't start. \(failure)"),
                             button: String(localized: "Open Settings"), prominent: false,
                             warning: true) {
                model.settingsScrollTarget = "mcp"
                model.navigate(to: .settings)
            }
        } else {
            AgentSetupCard(model: model, client: client)
        }
    }
}

struct EmptyConnectCard: View {
    let text: String
    let button: String
    var prominent = false
    var warning = false
    let action: () -> Void

    var body: some View {
        Card {
            HStack(spacing: 12) {
                if warning {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                        .accessibilityHidden(true)
                }
                Text(text).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                Button(button, action: action).modifier(Prominent(on: prominent))
            }
            .padding(16)
        }
    }
}

struct AgentSetupCard: View {
    let model: BridgeAppModel
    let client: ClientView
    @State private var choosingAgent = false

    private var agent: AgentKind { model.agent(for: client.id) }
    private var methodKey: String { "\(client.id)|\(agent.rawValue)" }
    private var method: SetupMethod {
        let chosen = model.methodChoice[methodKey] ?? agent.recommended
        return agent.methods.contains(chosen) ? chosen : agent.recommended
    }

    var body: some View {
        let context = model.setupContext(client.id)
        let oneClick = agent.oneClick && !model.copySetup.contains(client.id)
        let snippet = agent.snippet(oneClick ? agent.recommended : method, context)
        VStack(alignment: .leading, spacing: 10) {
            if oneClick {
                OneClickCard(model: model, client: client, agent: agent, snippet: snippet)
            } else {
                Card {
                    if model.advancedSetup.contains(client.id) && agent.methods.count > 1 && agent != .other {
                        ConnectRow(label: String(localized: "Method")) {
                            Picker(String(localized: "Method"), selection: Binding(
                                get: { method }, set: { model.methodChoice[methodKey] = $0 })) {
                                ForEach(agent.methods, id: \.self) { option in
                                    Text(methodTitle(option)).tag(option)
                                }
                            }
                            .pickerStyle(.radioGroup)
                            .labelsHidden()
                        } actions: { EmptyView() }
                        RowDivider()
                    }
                    SnippetView(model: model, client: client, agent: agent, method: method, snippet: snippet)
                }
            }
            links(oneClick: oneClick)
            Card {
                tokenRow(snippet)
                if model.advancedSetup.contains(client.id) {
                    RowDivider()
                    ConnectRow(label: String(localized: "Token file")) {
                        MonoText(text: model.tokenFileURL(client.id).map { ($0.path as NSString).abbreviatingWithTildeInPath } ?? "–")
                    } actions: {
                        Button { model.showTokenFile(client.id) } label: { Image(systemName: "folder") }
                            .help(String(localized: "Show in Finder"))
                            .accessibilityLabel(String(localized: "Show Token File in Finder"))
                    }
                }
                RowDivider()
                ConnectRow(label: String(localized: "Server")) {
                    MonoText(text: model.mcpURL)
                } actions: {
                    MCPServerPill(model: model)
                    CopyButton(text: model.mcpURL, help: String(localized: "Copy URL"))
                }
            }
            if !model.isInstalledInApplications {
                NotInApplicationsNotice(model: model, padded: false)
            }
            Label(String(localized: "The token is never shown. The setups read it from a private file, so it never lands in the agent's config, your shell history or the clipboard."),
                  systemImage: "lock")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 2)
        }
    }

    /// Copy the setup instead · Advanced options · Set up a different agent…
    private func links(oneClick: Bool) -> some View {
        HStack(spacing: 20) {
            if oneClick {
                Button(String(localized: "Copy the setup instead")) { model.copySetup.insert(client.id) }
            } else if agent.oneClick {
                Button(String(localized: "Use Add to \(agent.displayName) instead")) { model.copySetup.remove(client.id) }
            } else if agent.oneClickTrial && client.hasMCPToken {
                // C07: offered next to the copyable setup until checked on a real config.
                Button(String(localized: "Add to \(agent.displayName)…")) { model.beginOneClick(client.id) }
                    .help(String(localized: "Shows the exact change first, keeps a backup, and never writes the token."))
            }
            Button(model.advancedSetup.contains(client.id) ? String(localized: "Hide advanced options")
                                                          : String(localized: "Advanced options (method, token file)")) {
                if model.advancedSetup.contains(client.id) {
                    model.advancedSetup.remove(client.id)
                } else {
                    model.advancedSetup.insert(client.id)
                    // The method choice lives with the copyable setup.
                    if agent.methods.count > 1 { model.copySetup.insert(client.id) }
                }
            }
            Button(String(localized: "Set up a different agent…")) { choosingAgent = true }
                .popover(isPresented: $choosingAgent, arrowEdge: .bottom) {
                    AgentPicker(model: model, client: client) { choosingAgent = false }
                }
        }
        .buttonStyle(.link)
    }

    private func methodTitle(_ option: SetupMethod) -> String {
        let name: String
        switch (option, agent) {
        case (.launcher, _): name = String(localized: "Launcher")
        case (.directHTTP, .claudeCode), (.directHTTP, .devinDesktop):
            name = String(localized: "Direct HTTP, token read from file")
        case (.directHTTP, .vsCode): name = String(localized: "Direct HTTP, token typed into VS Code")
        case (.directHTTP, .lmStudio): name = String(localized: "Direct HTTP, token pasted into LM Studio")
        case (.directHTTP, _): name = String(localized: "Direct HTTP, token in an environment variable")
        }
        return option == agent.recommended ? String(localized: "Recommended: \(name.lowercasedFirst)") : name
    }

    private func tokenRow(_ snippet: SetupSnippet) -> some View {
        let status = model.tokenFileStatus(client.id)
        return VStack(alignment: .leading, spacing: 0) {
            ConnectRow(label: String(localized: "Token")) {
                HStack(spacing: 6) {
                    // A fixed mask, never derived from the token.
                    MonoText(text: ClientRegistry.mcpTokenPrefix + " ••••••••••••••••")
                        .fixedSize()
                        .accessibilityLabel(String(localized: "Token hidden"))
                    if let issued = client.mcpIssuedAt {
                        Text("· " + String(localized: "created \(issued.formatted(.dateTime.month(.abbreviated).day()))"))
                            .foregroundStyle(.secondary)
                    }
                }
            } actions: {
                if snippet.needsLiteralToken {
                    Button { model.copyToken(client.id) } label: {
                        Label(String(localized: "Copy Token…"), systemImage: "key")
                    }
                }
                Button(String(localized: "Reset…")) { model.resetMCPToken(client.id) }
            }
            if status != .present {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                        .accessibilityHidden(true)
                    Text(status == .missing
                         ? String(localized: "The token file is missing. Reset the token to create a new one.")
                         : String(localized: "The token file has unsafe permissions or isn't a regular file. Check it in Finder, or reset the token."))
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button(String(localized: "Show in Finder")) { model.showTokenFile(client.id) }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            }
        }
    }
}

/// The local server's real state: Listening, Starting… or Couldn't start.
struct MCPServerPill: View {
    let model: BridgeAppModel

    var body: some View {
        switch model.mcpStatus {
        case .listening: Pill(label: String(localized: "Listening"), tone: .ok, icon: true)
        case .failed: Pill(label: String(localized: "Couldn't start"), tone: .bad, icon: true)
        case .starting, .off: Pill(label: String(localized: "Starting…"), tone: .neutral)
        }
    }
}

/// Set up a different agent…: the agents, installed ones marked; the choice
/// is remembered for the connection.
struct AgentPicker: View {
    let model: BridgeAppModel
    let client: ClientView
    let done: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(String(localized: "Set up a different agent")).font(.headline)
            FlowLayout(spacing: 6) {
                ForEach(AgentKind.allCases) { kind in
                    AgentChip(title: model.installedAgents.contains(kind)
                                ? String(localized: "\(kind.displayName) ✓") : kind.displayName,
                              selected: kind == model.agent(for: client.id)) {
                        model.setAgent(kind, for: client.id)
                        done()
                    }
                    .accessibilityLabel(model.installedAgents.contains(kind)
                                        ? String(localized: "\(kind.displayName), installed") : kind.displayName)
                }
            }
            Text(String(localized: "✓ found on this Mac")).font(.caption).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(width: 380)
    }
}

/// The snippet for one agent and method, with its steps and warnings.
struct SnippetView: View {
    let model: BridgeAppModel
    let client: ClientView
    let agent: AgentKind
    let method: SetupMethod
    let snippet: SetupSnippet
    @State private var showExtra = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text(heading).foregroundStyle(.secondary)
                if let footnote = agent.footnote { InfoButton(text: footnote) }
                Spacer()
                if let url = snippet.installURL {
                    Button {
                        NSWorkspace.shared.open(url)
                    } label: {
                        Label(String(localized: "Install in VS Code"), systemImage: "arrow.down.app")
                    }
                }
                CopyButton(text: snippet.text,
                           title: snippet.kind == .shellCommand ? String(localized: "Copy Command")
                                                                : String(localized: "Copy"),
                           help: String(localized: "Copy the setup for \(agent.displayName)"))
            }
            CodeBox(text: snippet.text)
            if !snippet.steps.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    // A single step isn't a list, so it has no number.
                    ForEach(Array(snippet.steps.enumerated()), id: \.offset) { index, step in
                        Text(snippet.steps.count == 1 ? step : "\(index + 1). \(step)")
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .font(.callout)
            }
            if let folder = snippet.destinationFolder,
               FileManager.default.fileExists(atPath: (folder as NSString).expandingTildeInPath) {
                Button {
                    // The config file itself if it exists, else its folder.
                    let file = snippet.destination.map { ($0 as NSString).expandingTildeInPath }
                    let target = file.flatMap { FileManager.default.fileExists(atPath: $0) ? $0 : nil }
                        ?? (folder as NSString).expandingTildeInPath
                    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: target)])
                } label: {
                    Label(String(localized: "Show Config File in Finder"), systemImage: "folder")
                }
            }
            ForEach(Array(snippet.extraSnippets.enumerated()), id: \.offset) { _, extra in
                DisclosureGroup(extra.title, isExpanded: $showExtra) {
                    VStack(alignment: .trailing, spacing: 6) {
                        CodeBox(text: extra.text)
                        CopyButton(text: extra.text, title: String(localized: "Copy"),
                                   help: String(localized: "Copy"))
                    }
                    .padding(.top, 4)
                }
                .font(.callout)
            }
            if snippet.skipsListenerCheck {
                warning(AgentSetup.listenerCheckCaveat)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(localized: "Setup for \(agent.displayName)"))
    }

    private var heading: String {
        switch snippet.kind {
        case .shellCommand: String(localized: "Run in Terminal")
        case .values:
            agent == .other ? String(localized: "Values for your agent")
                            : String(localized: "Values for \(agent.displayName)")
        case .json, .toml:
            snippet.destination.map { String(localized: "Add to \($0)") } ?? String(localized: "Add to the agent's settings")
        }
    }

    private func warning(_ text: String) -> some View {
        Label {
            Text(text).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        }
        .font(.callout)
    }
}

/// Monospaced, selectable text in a box, up to eight lines before it scrolls.
struct CodeBox: View {
    let text: String

    var body: some View {
        let lines = max(1, text.split(separator: "\n", omittingEmptySubsequences: false).count)
        ScrollView(.vertical) {
            Text(text)
                .font(.system(.callout, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(10)
        }
        .frame(minHeight: 34, maxHeight: lines > 8 || text.count > 600 ? 150 : nil)
        .fixedSize(horizontal: false, vertical: lines <= 8 && text.count <= 600)
        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}

struct AgentChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .foregroundStyle(selected ? Color.white : Color.primary)
                .background(selected ? Color.accentColor : Color.primary.opacity(0.07), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
    }
}

/// Lays children out left to right, wrapping to new lines.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(proposal.width ?? .infinity, subviews)
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(bounds.width, subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func arrange(_ width: CGFloat, _ subviews: Subviews) -> [(indices: [Int], width: CGFloat, height: CGFloat)] {
        var rows = [(indices: [Int], width: CGFloat, height: CGFloat)]()
        var current = (indices: [Int](), width: CGFloat(0), height: CGFloat(0))
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            if needed > width && !current.indices.isEmpty {
                rows.append(current)
                current = ([index], size.width, size.height)
            } else {
                current = (current.indices + [index], needed, max(current.height, size.height))
            }
        }
        if !current.indices.isEmpty { rows.append(current) }
        return rows
    }
}

extension String {
    var lowercasedFirst: String { prefix(1).lowercased() + dropFirst() }
}

// MARK: - One-click setup (B07, mockup 04)

/// The top of Connect for agents with one-click setup: what Add does, the
/// button, and what to do afterwards.
struct OneClickCard: View {
    let model: BridgeAppModel
    let client: ClientView
    let agent: AgentKind
    let snippet: SetupSnippet

    var body: some View {
        let done = model.oneClickResult(client.id, agent)
        Card {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(localized: "Add \(AppIdentity.displayName) to \(agent.displayName)"))
                        .font(.headline)
                    Text(explanation)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)
                if done != nil {
                    Label(String(localized: "Added"), systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .fixedSize()
                        .padding(.top, 2)
                } else {
                    Button(String(localized: "Add to \(agent.displayName)…")) { model.beginOneClick(client.id, agent: agent) }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .fixedSize()
                }
            }
            .padding(16)
            if agent != .claudeCode {
                RowDivider()
                VStack(alignment: .leading, spacing: 6) {
                    if let destination = snippet.destination {
                        Text(destination)
                            .font(.callout.monospaced())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    // The entry Add puts in the file, laid out as it will be.
                    if case .jsonMerge(_, let root, let key, let entry)? = agent.oneClickSetup(model.setupContext(client.id)) {
                        CodeBox(text: SetupJSON.object([(root, .object([(key, entry)]))]).pretty(unit: "  ", level: 0))
                    } else {
                        CodeBox(text: snippet.text)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            RowDivider()
            HStack(spacing: 12) {
                Text(afterwards)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                if agent == .claudeDesktop {
                    Button(model.restarting == agent ? String(localized: "Restarting…")
                                                     : String(localized: "Restart \(agent.displayName)")) {
                        model.restartAgent(agent)
                    }
                    .disabled(model.restarting != nil)
                    .fixedSize()
                } else if done != nil {
                    Button(String(localized: "Add Again…")) { model.beginOneClick(client.id, agent: agent) }
                        .fixedSize()
                }
            }
            .font(.callout)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(localized: "Add \(AppIdentity.displayName) to \(agent.displayName)"))
    }

    private var explanation: String {
        switch agent {
        case .claudeCode:
            String(localized: "Runs claude mcp add-json for you after showing the command. The token isn't in it; Claude Code reads it through \(AppIdentity.displayName)'s launcher.")
        default:
            String(localized: "Adds an “\(AppIdentity.mcpServerKey)” entry to \(agent.displayName)'s settings file. A backup is kept. The token isn't written; \(agent.displayName) reads it through \(AppIdentity.displayName)'s launcher.")
        }
    }

    private var afterwards: String {
        switch agent {
        case .claudeCode: String(localized: "Claude Code connects the next time it starts (or run /mcp). Then ask it “What's on my calendar today?”")
        case .claudeDesktop: String(localized: "After adding: quit and reopen Claude Desktop, then ask “What's on my calendar today?”")
        default: String(localized: "After adding: restart \(agent.displayName), then ask “What's on my calendar today?”")
        }
    }
}

/// Add to <Agent>…: the exact change, then Add; or why it can't.
struct ConfigPreviewSheet: View {
    let model: BridgeAppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let session = model.oneClick {
                content(session)
            } else {
                Text(String(localized: "Nothing to add.")).font(.headline)
                buttons(primary: nil)
            }
        }
        .padding(20)
        .frame(width: 620)
    }

    @ViewBuilder private func content(_ session: OneClickSession) -> some View {
        let name = session.agent.displayName
        switch session.phase {
        case .loading:
            Text(String(localized: "Add \(AppIdentity.displayName) to \(name)?")).font(.headline)
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text(session.agent == .claudeCode ? String(localized: "Looking for Claude Code…")
                                                  : String(localized: "Reading the settings file…"))
                    .foregroundStyle(.secondary)
            }
            buttons(primary: nil)
        case .preview(let preview), .running(let preview):
            let running: Bool = { if case .running = session.phase { true } else { false } }()
            previewBody(preview, name: name)
            buttons(primary: (primaryTitle(preview), running))
        case .done(let result):
            Text(String(localized: "Added to \(name)")).font(.headline)
            if let output = result.output, !output.isEmpty {
                DisclosureGroup(String(localized: "Output")) { CodeBox(text: output) }
                    .font(.callout)
            }
            Text(String(localized: "Claude Code connects the next time it starts (or run /mcp). Then ask it “What's on my calendar today?”"))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button(String(localized: "Done")) { model.closeOneClick() }
                    .keyboardShortcut(.defaultAction)
            }
        case .failed(let failure):
            Label(String(localized: "Couldn't add \(AppIdentity.displayName) to \(name)"),
                  systemImage: "exclamationmark.triangle.fill")
                .font(.headline)
            Text(failure.message).fixedSize(horizontal: false, vertical: true)
            if let output = failure.output, !output.isEmpty {
                DisclosureGroup(String(localized: "Output")) { CodeBox(text: output) }
                    .font(.callout)
            }
            HStack {
                if failure.copyInstead {
                    Button(String(localized: "Copy the Setup Instead")) {
                        model.copySetup.insert(session.clientID)
                        model.closeOneClick()
                    }
                }
                Spacer()
                Button(String(localized: "Close")) { model.closeOneClick() }
                    .keyboardShortcut(.defaultAction)
            }
        }
    }

    @ViewBuilder private func previewBody(_ preview: OneClickPreview, name: String) -> some View {
        switch preview {
        case .file(_, let change):
            Text(change.outcome == .unchanged ? String(localized: "\(name) is already set up")
                                              : String(localized: "Add \(AppIdentity.displayName) to \(name)?"))
                .font(.headline)
            VStack(alignment: .leading, spacing: 2) {
                Text((change.fileURL.path as NSString).abbreviatingWithTildeInPath)
                    .font(.callout.monospaced())
                    .textSelection(.enabled)
                Text(change.summary).foregroundStyle(.secondary)
            }
            if !change.diffLines.isEmpty { DiffBox(lines: change.diffLines) }
            if change.outcome != .unchanged {
                Text(change.before == nil ? String(localized: "The file is created; there's nothing to back up.")
                                          : String(localized: "A backup is saved next to it."))
                    .foregroundStyle(.secondary)
            }
            Label(String(localized: "The token isn't written; \(name) reads it through \(AppIdentity.displayName)'s launcher."),
                  systemImage: "lock")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        case .command(let agent, let executable, let arguments, let key, let replacing):
            Text(replacing ? String(localized: "Replace the existing \(key) setup in \(agent.displayName)?")
                           : String(localized: "Add \(AppIdentity.displayName) to \(agent.displayName)?"))
                .font(.headline)
            Text(replacing ? String(localized: "\(agent.displayName) already has a server called \(key). \(AppIdentity.displayName) removes it, then runs:")
                           : String(localized: "\(AppIdentity.displayName) runs:"))
                .foregroundStyle(.secondary)
            CodeBox(text: ([(executable as NSString).abbreviatingWithTildeInPath] + arguments.map {
                $0.rangeOfCharacter(from: CharacterSet(charactersIn: " \"'{}$\\")) == nil ? $0 : ConnectCommand.shellQuoted($0)
            }).joined(separator: " "))
            Label(String(localized: "The token isn't in the command; \(agent.displayName) reads it through \(AppIdentity.displayName)'s launcher."),
                  systemImage: "lock")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func primaryTitle(_ preview: OneClickPreview) -> String? {
        switch preview {
        case .file(_, let change): change.outcome == .unchanged ? nil : String(localized: "Add")
        case .command(_, _, _, _, let replacing): replacing ? String(localized: "Replace") : String(localized: "Add")
        }
    }

    private func buttons(primary: (title: String?, running: Bool)?) -> some View {
        HStack {
            if primary?.running == true {
                ProgressView().controlSize(.small)
            }
            Spacer()
            Button(primary?.title == nil && primary != nil ? String(localized: "Done") : String(localized: "Cancel")) {
                model.closeOneClick()
            }
            .keyboardShortcut(.cancelAction)
            .disabled(primary?.running == true)
            if let title = primary?.title {
                Button(title) { model.confirmOneClick() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(primary?.running == true)
            }
        }
    }
}

/// A diff: + lines green, − lines red, context secondary.
struct DiffBox: View {
    let lines: [DiffLine]

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(marker(line.kind)).frame(width: 10, alignment: .leading)
                        Text(line.text.isEmpty ? " " : line.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(color(line.kind))
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(accessibility(line))
                }
            }
            .font(.system(.callout, design: .monospaced))
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
        }
        .frame(maxHeight: 260)
        .fixedSize(horizontal: false, vertical: lines.count <= 14)
        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }

    private func marker(_ kind: DiffLine.Kind) -> String {
        switch kind {
        case .added: "+"
        case .removed: "−"
        case .context: " "
        }
    }

    private func color(_ kind: DiffLine.Kind) -> Color {
        switch kind {
        case .added: .green
        case .removed: .red
        case .context: .secondary
        }
    }

    private func accessibility(_ line: DiffLine) -> String {
        switch line.kind {
        case .added: String(localized: "Added: \(line.text)")
        case .removed: String(localized: "Removed: \(line.text)")
        case .context: line.text
        }
    }
}
