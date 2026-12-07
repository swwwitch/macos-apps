import AppKit
import SwiftUI

struct SkillsSection: View {
    @ObservedObject var model: SkillsModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(SL("heading")).font(.headline)
            listBox
            bottomBar
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var listBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(model.folderExists ? SLF("list.count", model.skills.count) : SL("list.title"))
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
            Group {
                if case .broken = model.location {
                    placeholder(SL("empty.broken"))
                } else if !model.folderExists {
                    placeholder(SL("empty.noFolder"))
                } else if model.skills.isEmpty {
                    placeholder(SL("empty.noSkills"))
                } else {
                    List(model.skills, selection: $model.selection) { skill in
                        SkillRow(skill: skill)
                            .contextMenu {
                                Button(SL("menu.openSkillFile")) { model.openSkillFile(skill) }.disabled(!skill.hasSkillFile)
                                Button(SL("menu.reveal")) { model.reveal(skill) }
                            }
                    }
                    .listStyle(.inset)
                }
            }
            .frame(height: 220)
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(nsColor: .separatorColor)))
        }
    }

    private func placeholder(_ text: String) -> some View {
        Text(text).foregroundStyle(.secondary).multilineTextAlignment(.center)
            .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 場所の行（状態と、状態に合った操作のボタン）と、フォルダーを開くボタン
    private var bottomBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(SL("location.label")).font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                    locationText
                }
                Spacer(minLength: 12)
                Button(SL(actionTitleKey)) { model.performLocationAction() }
                    .help(SL(actionTipKey))
            }
            HStack {
                Button(SL("menu.reload")) { model.refresh() }
                Spacer()
                Button(SL("button.openFolder")) { model.openFolder() }
                    .disabled(!model.folderExists)
                    .help(SL("tip.openFolder"))
            }
        }
    }

    @ViewBuilder private var locationText: some View {
        switch model.location {
        case .real(let url):
            pathText(model.displayPath(url), note: nil, full: url.path)
        case .linked(let target):
            pathText(model.displayPath(target), note: SL("location.linked"), full: target.path)
        case .broken(let target):
            Label(SLF("location.broken", target), systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 12)).foregroundStyle(.orange).lineLimit(1).truncationMode(.middle).help(target)
        case .missing:
            Text(SL("location.missing")).font(.system(size: 12)).foregroundStyle(.secondary)
        }
    }

    private func pathText(_ path: String, note: String?, full: String) -> some View {
        HStack(spacing: 6) {
            Text(path).font(.system(size: 12)).lineLimit(1).truncationMode(.middle).textSelection(.enabled)
            if let note {
                Label(note, systemImage: "arrow.turn.up.right").font(.system(size: 11)).foregroundStyle(.secondary).fixedSize()
            }
        }
        .help(full)
    }

    private var actionTitleKey: String {
        switch model.locationAction {
        case .move: return "button.move"
        case .change: return "button.change"
        case .link: return "button.link"
        }
    }

    private var actionTipKey: String {
        switch model.locationAction {
        case .move: return "tip.move"
        case .change: return "tip.change"
        case .link: return "tip.link"
        }
    }
}

struct SkillRow: View {
    let skill: Skill

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(skill.folderName).font(.system(size: 13, weight: .semibold))
                if !skill.version.isEmpty {
                    Text(SLF("row.version", skill.version)).font(.system(size: 11)).foregroundStyle(.secondary)
                }
            }
            if !skill.hasSkillFile {
                Label(SL("row.noSkillFile"), systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 11)).foregroundStyle(.orange)
            } else if !skill.description.isEmpty {
                Text(skill.description).font(.system(size: 12)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            }
        }
        .padding(.vertical, 4)
    }
}

