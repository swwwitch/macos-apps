import PhotosUI
import SwiftUI

struct EditingOutfit: Identifiable { let id: String }
struct CaptureStart: Identifiable { let id = UUID() }

extension View {
    /// 撮影して、今日の記録を作り、続けて入力する
    func captureOutfit(_ start: Binding<CaptureStart?>, editing: Binding<EditingOutfit?>) -> some View { modifier(CaptureFlow(start: start, editing: editing)) }
    func editOutfit(_ editing: Binding<EditingOutfit?>) -> some View { modifier(EditFlow(editing: editing)) }
}
private struct CaptureFlow: ViewModifier {
    @EnvironmentObject private var store: OutfitStore
    @Binding var start: CaptureStart?
    @Binding var editing: EditingOutfit?
    @State private var made: String?
    func body(content: Content) -> some View {
        content.fullScreenCover(item: $start, onDismiss: { if let made { editing = EditingOutfit(id: made) }; made = nil }) { _ in
            CameraView { jpeg in let id = store.add(); store.addPhoto(jpeg, to: id); made = id }
        }
    }
}
private struct EditFlow: ViewModifier {
    @EnvironmentObject private var store: OutfitStore
    @Binding var editing: EditingOutfit?
    @State private var last: String?
    func body(content: Content) -> some View {
        content.sheet(item: $editing, onDismiss: { if let last { store.removeIfBlank(last) }; last = nil }) { target in
            OutfitEditor(id: target.id).onAppear { last = target.id }
        }
    }
}

/// 一覧の1行
struct OutfitLine: View {
    @EnvironmentObject private var store: OutfitStore
    let item: Outfit
    var showsDay = true, showsPeople = true
    var body: some View {
        HStack(spacing: 12) {
            OutfitPhoto(url: item.photos.first.flatMap(store.photoURL), pixels: 300, revision: store.photoRevision).frame(width: 60, height: 80).clipShape(RoundedRectangle(cornerRadius: 8)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                if showsDay { Text(item.dayText).font(.subheadline.bold()).monospacedDigit() }
                Text(item.wear.isEmpty ? L("phone.noWear") : item.wear).foregroundStyle(item.wear.isEmpty ? .secondary : .primary).lineLimit(2)
                let notes = [showsPeople ? item.names.joined(separator: "、") : "", item.place].filter { !$0.isEmpty }
                if !notes.isEmpty { Text(notes.joined(separator: " ｜ ")).font(.subheadline).foregroundStyle(.secondary).lineLimit(1) }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.tertiary).accessibilityHidden(true)
        }.contentShape(Rectangle()).accessibilityElement(children: .combine)
    }
}
extension Outfit { var dayText: String { date?.formatted(.dateTime.year().month(.defaultDigits).day().weekday(.abbreviated)) ?? day } }

/// 「誰と会ったとき、何を着ていたか」
struct OutfitListView: View {
    @EnvironmentObject private var store: OutfitStore
    @State private var byPerson = true
    @State private var query = ""
    @State private var editing: EditingOutfit?
    @State private var capture: CaptureStart?

    var body: some View {
        let rows = OutfitRow.rows(store.items, byPerson: byPerson, query: query, order: OutfitRow.order(byPerson: byPerson))
        NavigationStack {
            List {
                Section {
                    Picker(L("outfit.view"), selection: $byPerson) { Text(L("outfit.byPerson")).tag(true); Text(L("outfit.byDay")).tag(false) }.pickerStyle(.segmented).listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                }
                if byPerson {
                    ForEach(people(rows), id: \.self) { person in
                        Section(person.isEmpty ? L("outfit.noPeople") : person) { ForEach(rows.filter { $0.person == person }) { line($0, showsPeople: false) } }
                    }
                } else if !rows.isEmpty { Section { ForEach(rows) { line($0, showsPeople: true) } } }
                Section { } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        if store.saveFailed { Text(L("phone.saveFailed")).foregroundStyle(.orange) }
                        OutfitSyncLabel(store: store)
                    }
                }
            }
            .overlay {
                if rows.isEmpty {
                    if store.items.isEmpty { ContentUnavailableView(L("outfit.title"), systemImage: "tshirt", description: Text(L("phone.none"))) }
                    else { ContentUnavailableView.search(text: query) }
                }
            }
            .navigationTitle(L("outfit.title"))
            .searchable(text: $query, prompt: L("outfit.search"))
            .refreshable { await store.syncNow() }
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    Button { editing = EditingOutfit(id: store.add()) } label: { Label(L("phone.addByHand"), systemImage: "square.and.pencil") }
                    Button { capture = CaptureStart() } label: { Label(L("phone.capture"), systemImage: "camera") }
                }
            }
        }
        .captureOutfit($capture, editing: $editing)
        .editOutfit($editing)
    }
    private func people(_ rows: [OutfitRow]) -> [String] { var seen = Set<String>(); return rows.map(\.person).filter { seen.insert($0).inserted } }
    private func line(_ row: OutfitRow, showsPeople: Bool) -> some View {
        Button { editing = EditingOutfit(id: row.item.id) } label: { OutfitLine(item: row.item, showsPeople: showsPeople) }.foregroundStyle(.primary)
    }
}

/// 1件の記録。会う人を選ぶと、前に会ったときの服装を並べる
struct OutfitEditor: View {
    @EnvironmentObject private var store: OutfitStore
    @Environment(\.dismiss) private var dismiss
    let id: String
    @State private var usesCamera = false
    @State private var picked: PhotosPickerItem?
    @State private var viewed: ViewedPhoto?
    @State private var confirmsDelete = false
    @State private var photoFailed = false
    @State private var newPerson = ""

    var body: some View {
        NavigationStack {
            if let item = store.items.first(where: { $0.id == id }) { form(item) } else { Color.clear.onAppear { dismiss() } }
        }
        .fullScreenCover(isPresented: $usesCamera) { CameraView { jpeg in photoFailed = !store.addPhoto(jpeg, to: id) } }
        .fullScreenCover(item: $viewed) { PhotoViewer(photo: $0) }
    }
    private func form(_ item: Outfit) -> some View {
        Form {
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(item.photos, id: \.self) { name in photo(name, of: item, width: 150, canDelete: true) }
                        VStack(spacing: 12) {
                            Button { usesCamera = true } label: { addLabel("phone.takePhoto", "camera") }
                            PhotosPicker(selection: $picked, matching: .images) { addLabel("phone.choosePhoto", "photo.on.rectangle") }
                        }.buttonStyle(.plain).frame(width: 150, height: 200)
                    }.padding(16)
                }.listRowInsets(EdgeInsets())
                if photoFailed { Text(L("phone.photoFailed")).foregroundStyle(.orange) }
            }
            Section(L("outfit.people")) {
                ForEach(item.names, id: \.self) { name in
                    HStack { Text(name); Spacer(); Button { store.update(id) { $0.people = $0.names.filter { $0 != name }.joined(separator: "、") } } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }.buttonStyle(.borderless).accessibilityLabel(LF("phone.removePerson", name)) }
                }
                HStack {
                    TextField(L("phone.personPrompt"), text: $newPerson).onSubmit(addPerson).submitLabel(.done)
                    Button(L("phone.add"), action: addPerson).disabled(newPerson.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                let known = Array(Outfit.known(store.items).filter { !item.names.contains($0) }.prefix(12))
                if !known.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) { ForEach(known, id: \.self) { name in Button(name) { store.update(id) { $0.addPerson(name) } }.buttonStyle(.bordered).buttonBorderShape(.capsule).accessibilityLabel(LF("outfit.addPerson", name)) } }.padding(.horizontal, 16).padding(.vertical, 8)
                    }.listRowInsets(EdgeInsets())
                }
            }
            ForEach(item.names, id: \.self) { name in
                let before = Array(Outfit.previous(store.items, with: name, before: item).prefix(6))
                if !before.isEmpty { Section(LF("phone.lastMet", name)) { previous(before) } }
            }
            Section(L("outfit.wear")) { TextField(L("phone.wearPrompt"), text: text(item, \.wear), axis: .vertical).lineLimit(1...5) }
            Section(L("outfit.place")) { TextField(L("phone.placePrompt"), text: text(item, \.place)) }
            Section {
                DatePicker(L("milestones.date"), selection: Binding(get: { item.date ?? Date() }, set: { day in store.update(id) { $0.day = Milestone.text(day) } }), displayedComponents: .date)
            }
            Section { Button(L("outfit.delete"), role: .destructive) { confirmsDelete = true } } footer: { Text(L("outfit.privacy")) }
        }
        .navigationTitle(item.dayText).navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button(L("phone.done")) { addPerson(); dismiss() } } }
        .scrollDismissesKeyboard(.interactively)
        .confirmationDialog(L("outfit.deleteAsk"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(L("milestones.delete"), role: .destructive) { store.remove(id); dismiss() }
        } message: { Text(L("phone.deleteNote")) }
        .onChange(of: picked) { _, new in
            guard let new else { return }
            picked = nil
            Task {
                let data = try? await new.loadTransferable(type: Data.self)
                let jpeg = await Task.detached { data.flatMap(PhotoFile.jpeg) }.value
                photoFailed = jpeg.map { !store.addPhoto($0, to: id) } ?? true
            }
        }
    }
    private func previous(_ items: [Outfit]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(items) { old in
                    VStack(alignment: .leading, spacing: 4) {
                        if let name = old.photos.first { photo(name, of: old, width: 120, canDelete: false) }
                        else { OutfitPhoto(url: nil).frame(width: 120, height: 160).clipShape(RoundedRectangle(cornerRadius: 10)).accessibilityHidden(true) }
                        Text(old.dayText).font(.caption.bold()).monospacedDigit()
                        if !old.wear.isEmpty { Text(old.wear).font(.caption).lineLimit(3) }
                        if !old.place.isEmpty { Text(old.place).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                    }.frame(width: 120, alignment: .leading)
                }
            }.padding(16)
        }.listRowInsets(EdgeInsets())
    }
    private func photo(_ name: String, of item: Outfit, width: CGFloat, canDelete: Bool) -> some View {
        Button { viewed = ViewedPhoto(name: name, item: item.id, canDelete: canDelete) } label: {
            OutfitPhoto(url: store.photoURL(name), revision: store.photoRevision).frame(width: width, height: width * 4 / 3).clipShape(RoundedRectangle(cornerRadius: 10))
        }.buttonStyle(.plain).accessibilityLabel(L("outfit.photoOpen") + " " + item.dayText)
    }
    private func addLabel(_ key: String, _ symbol: String) -> some View {
        VStack(spacing: 8) { Image(systemName: symbol).font(.title2); Text(L(key)).font(.subheadline) }.foregroundStyle(.tint)
            .frame(maxWidth: .infinity, maxHeight: .infinity).background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10)).contentShape(Rectangle())
    }
    private func addPerson() {
        var typed = Outfit(id: "", day: ""); typed.people = newPerson
        store.update(id) { item in typed.names.forEach { item.addPerson($0) } }
        newPerson = ""
    }
    private func text(_ item: Outfit, _ path: WritableKeyPath<Outfit, String>) -> Binding<String> {
        Binding(get: { store.items.first { $0.id == id }?[keyPath: path] ?? "" }, set: { value in store.update(id) { $0[keyPath: path] = value } })
    }
}

struct ViewedPhoto: Identifiable { let name: String, item: String, canDelete: Bool; var id: String { name } }
private struct PhotoViewer: View {
    @EnvironmentObject private var store: OutfitStore
    @Environment(\.dismiss) private var dismiss
    let photo: ViewedPhoto
    @State private var confirmsDelete = false
    var body: some View {
        NavigationStack {
            OutfitPhoto(url: store.photoURL(photo.name), pixels: 2000, fills: false, revision: store.photoRevision).frame(maxWidth: .infinity, maxHeight: .infinity).background(.black)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(L("phone.close")) { dismiss() } }
                    if photo.canDelete { ToolbarItem(placement: .destructiveAction) { Button(role: .destructive) { confirmsDelete = true } label: { Label(L("phone.deletePhoto"), systemImage: "trash") } } }
                }
                .toolbarColorScheme(.dark, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar)
                .confirmationDialog(L("phone.deletePhotoAsk"), isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button(L("phone.deletePhoto"), role: .destructive) { store.removePhoto(photo.name, from: photo.item); dismiss() }
                } message: { Text(L("phone.deleteNote")) }
        }
    }
}
