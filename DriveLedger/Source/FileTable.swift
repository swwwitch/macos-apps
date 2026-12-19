import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// 検索結果・フォルダーの中身の表。件数が多いので NSTableView を使う
struct FileTable: NSViewRepresentable {
    @ObservedObject var model: AppModel

    func makeCoordinator() -> Coordinator { Coordinator(model) }

    func makeNSView(context: Context) -> NSScrollView {
        let table = ActivatingTableView()
        table.style = .inset
        table.usesAlternatingRowBackgroundColors = true
        table.rowHeight = 22
        table.columnAutoresizingStyle = .noColumnAutoresizing
        table.allowsMultipleSelection = false
        table.setAccessibilityLabel(L("table.label"))
        func column(_ id: String, _ title: String, _ width: CGFloat, _ minimum: CGFloat, sort: SortKey?) {
            let column = NSTableColumn(identifier: .init(id))
            column.title = title; column.width = width; column.minWidth = minimum
            if let sort { column.sortDescriptorPrototype = NSSortDescriptor(key: sort.rawValue, ascending: sort == .name) }
            if id == "size" { column.headerCell.alignment = .right }
            table.addTableColumn(column)
        }
        column("name", L("column.name"), 230, 140, sort: .name)
        column("drive", L("column.drive"), 100, 60, sort: nil)
        column("folder", L("column.folder"), 170, 80, sort: nil)
        column("size", L("column.size"), 72, 60, sort: .size)
        column("modified", L("column.modified"), 122, 90, sort: .modified)
        table.sortDescriptors = [NSSortDescriptor(key: SortKey.name.rawValue, ascending: true)]
        table.dataSource = context.coordinator; table.delegate = context.coordinator
        table.target = context.coordinator; table.doubleAction = #selector(Coordinator.activate)
        table.onReturn = { [weak coordinator = context.coordinator] in coordinator?.activateSelection() }
        let menu = NSMenu(); menu.delegate = context.coordinator; table.menu = menu
        context.coordinator.table = table
        let scroll = NSScrollView()
        scroll.documentView = table
        scroll.hasVerticalScroller = true; scroll.hasHorizontalScroller = true; scroll.autohidesScrollers = true
        scroll.contentView.postsFrameChangedNotifications = true
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.fitColumns), name: NSView.frameDidChangeNotification, object: scroll.contentView)
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) { context.coordinator.update() }

    @MainActor final class Coordinator: NSObject, NSTableViewDataSource, NSTableViewDelegate, NSMenuDelegate {
        let model: AppModel
        weak var table: NSTableView?
        private var rows: [Row] = []
        private var updating = false
        private var icons: [String: NSImage] = [:]
        private let dates: DateFormatter = { let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short; return f }()

        init(_ model: AppModel) { self.model = model }

        func update() {
            guard let table else { return }
            updating = true; defer { updating = false }
            let flat = model.mode == .results
            if table.tableColumn(withIdentifier: .init("folder"))?.isHidden != !flat {
                for id in ["drive", "folder"] { table.tableColumn(withIdentifier: .init(id))?.isHidden = !flat }
                fitColumns()
            }
            let changed = rows.count != model.rows.count || !zip(rows, model.rows).allSatisfy { $0.id == $1.id && $0.catalog === $1.catalog }
            if changed { rows = model.rows; table.reloadData() }
            let index = rows.firstIndex { $0.id == model.selectedRow }
            if table.selectedRow != index ?? -1 {
                table.selectRowIndexes(index.map { [$0] } ?? [], byExtendingSelection: false)
                if let index { table.scrollRowToVisible(index) }
            } else if changed { table.scrollRowToVisible(max(0, index ?? 0)) }
        }

        /// 幅の過不足を名前と場所に割り当て、変更日まで見えるようにする
        @objc func fitColumns() {
            guard let table, let clip = table.enclosingScrollView?.contentView, clip.bounds.width > 0,
                  let first = table.tableColumns.firstIndex(where: { !$0.isHidden }), let last = table.tableColumns.lastIndex(where: { !$0.isHidden }) else { return }
            func column(_ id: String) -> NSTableColumn? { table.tableColumn(withIdentifier: .init(id)).flatMap { $0.isHidden ? nil : $0 } }
            guard let name = column("name") else { return }
            let folder = column("folder")
            let total = name.width + (folder?.width ?? 0) + clip.bounds.width - table.rect(ofColumn: last).maxX - table.rect(ofColumn: first).minX
            let share = folder.map { max($0.minWidth, (total * 0.42).rounded()) } ?? 0
            folder?.width = share
            name.width = max(name.minWidth, total - share)
        }

        func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

        func tableView(_ tableView: NSTableView, viewFor column: NSTableColumn?, row index: Int) -> NSView? {
            guard let column, rows.indices.contains(index) else { return nil }
            let row = rows[index], id = column.identifier
            let cell = tableView.makeView(withIdentifier: id, owner: nil) as? NSTableCellView ?? makeCell(id)
            switch id.rawValue {
            case "name": cell.textField?.stringValue = row.item.displayName; cell.imageView?.image = icon(row.item)
            case "drive": cell.textField?.stringValue = row.catalog.info.name
            case "folder": cell.textField?.stringValue = row.folderPath.isEmpty ? "/" : SearchText.display(row.folderPath)
            case "size": cell.textField?.stringValue = byteText(row.item.size)
            default: cell.textField?.stringValue = row.item.modified.timeIntervalSince1970 == 0 ? "" : dates.string(from: row.item.modified)
            }
            cell.toolTip = id.rawValue == "name" || id.rawValue == "folder" ? cell.textField?.stringValue : nil
            return cell
        }

        private func makeCell(_ id: NSUserInterfaceItemIdentifier) -> NSTableCellView {
            let cell = NSTableCellView(); cell.identifier = id
            let text = NSTextField(labelWithString: "")
            text.lineBreakMode = id.rawValue == "folder" ? .byTruncatingHead : .byTruncatingMiddle
            text.translatesAutoresizingMaskIntoConstraints = false
            text.font = id.rawValue == "size" || id.rawValue == "modified" ? .monospacedDigitSystemFont(ofSize: 12, weight: .regular) : .systemFont(ofSize: 12)
            if id.rawValue != "name" { text.textColor = .secondaryLabelColor }
            if id.rawValue == "size" { text.alignment = .right }
            cell.addSubview(text); cell.textField = text
            var leading = cell.leadingAnchor
            if id.rawValue == "name" {
                let image = NSImageView(); image.translatesAutoresizingMaskIntoConstraints = false; image.setAccessibilityElement(false)
                cell.addSubview(image); cell.imageView = image
                NSLayoutConstraint.activate([image.leadingAnchor.constraint(equalTo: leading, constant: 2), image.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
                                             image.widthAnchor.constraint(equalToConstant: 16), image.heightAnchor.constraint(equalToConstant: 16)])
                leading = image.trailingAnchor
            }
            NSLayoutConstraint.activate([text.leadingAnchor.constraint(equalTo: leading, constant: id.rawValue == "name" ? 6 : 2),
                                         text.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -2), text.centerYAnchor.constraint(equalTo: cell.centerYAnchor)])
            return cell
        }

        /// 種類のアイコン（ドライブがなくても出せるよう、拡張子から）
        private func icon(_ item: CatalogItem) -> NSImage {
            let key = item.kind == .folder ? "/" : (item.name as NSString).pathExtension.lowercased()
            if let known = icons[key] { return known }
            let type: UTType = item.kind == .folder ? .folder : UTType(filenameExtension: key, conformingTo: item.kind == .package ? .package : .data) ?? .data
            let image = NSWorkspace.shared.icon(for: type)
            icons[key] = image
            return image
        }

        func tableView(_ tableView: NSTableView, sortDescriptorsDidChange old: [NSSortDescriptor]) {
            guard let descriptor = tableView.sortDescriptors.first, let key = descriptor.key.flatMap(SortKey.init) else { return }
            model.setSort(key, ascending: descriptor.ascending)
        }

        func tableViewSelectionDidChange(_ notification: Notification) {
            guard !updating, let table else { return }
            model.selectedRow = rows.indices.contains(table.selectedRow) ? rows[table.selectedRow].id : nil
        }

        @objc func activate() {
            guard let table, rows.indices.contains(table.clickedRow) else { return }
            model.activate(rows[table.clickedRow])
        }
        func activateSelection() {
            guard let table, rows.indices.contains(table.selectedRow) else { return }
            model.activate(rows[table.selectedRow])
        }

        func menuNeedsUpdate(_ menu: NSMenu) {
            menu.removeAllItems(); menu.autoenablesItems = false
            guard let table, rows.indices.contains(table.clickedRow) else { return }
            let row = rows[table.clickedRow], connected = model.volume(of: row) != nil
            func add(_ title: String, enabled: Bool = true, _ action: @escaping @MainActor () -> Void) {
                let item = NSMenuItem(title: title, action: #selector(run(_:)), keyEquivalent: "")
                item.target = self; item.representedObject = action; item.isEnabled = enabled
                menu.addItem(item)
            }
            add(L("menu.reveal"), enabled: connected) { [model] in model.reveal(row) }
            add(L("menu.open"), enabled: connected) { [model] in model.open(row) }
            menu.addItem(.separator())
            if model.mode == .results { add(L("menu.showInCatalog")) { [model] in model.showInCatalog(row) } }
            add(L("menu.copyPath")) { [model] in model.copyPath(row) }
        }
        @objc private func run(_ item: NSMenuItem) { (item.representedObject as? @MainActor () -> Void)?() }
    }
}

/// Return でも開けるようにした表
final class ActivatingTableView: NSTableView {
    var onReturn: (() -> Void)?
    override func keyDown(with event: NSEvent) {
        if [36, 76].contains(event.keyCode), event.modifierFlags.intersection([.command, .option, .control]).isEmpty { onReturn?() } else { super.keyDown(with: event) }
    }
}
