import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var toolbarObservation: NSKeyValueObservation?
  private var toolbarItemsObservation: NSKeyValueObservation?
  private var centeredItemsObservation: NSKeyValueObservation?
  private var isSyncingCenteredSearch = false

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    self.title = "GetComics Downloader"
    self.setContentSize(NSSize(width: 1280, height: 820))
    self.minSize = NSSize(width: 960, height: 640)
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    observeToolbarForCenteredSearch()

    super.awakeFromNib()
  }

  private func observeToolbarForCenteredSearch() {
    guard #available(macOS 13.0, *) else { return }
    toolbarObservation = observe(\.toolbar, options: [.initial, .new]) { [weak self] window, _ in
      self?.attachToolbarObservers(to: window.toolbar)
    }
  }

  @available(macOS 13.0, *)
  private func attachToolbarObservers(to toolbar: NSToolbar?) {
    toolbarItemsObservation = nil
    centeredItemsObservation = nil
    guard let toolbar else { return }

    toolbarItemsObservation = toolbar.observe(\.items, options: [.initial, .new]) { [weak self, weak toolbar] _, _ in
      guard let self, let toolbar else { return }
      self.ensureSearchItemCentered(in: toolbar)
    }
    centeredItemsObservation = toolbar.observe(\.centeredItemIdentifiers, options: [.initial, .new]) { [weak self, weak toolbar] _, _ in
      guard let self, let toolbar else { return }
      self.ensureSearchItemCentered(in: toolbar)
    }
  }

  @available(macOS 13.0, *)
  private func ensureSearchItemCentered(in toolbar: NSToolbar) {
    guard !isSyncingCenteredSearch else { return }
    let searchIdentifiers = Set(
      toolbar.items.compactMap { ($0 as? NSSearchToolbarItem)?.itemIdentifier }
    )
    guard !searchIdentifiers.isEmpty else { return }

    let updated = toolbar.centeredItemIdentifiers.union(searchIdentifiers)
    guard toolbar.centeredItemIdentifiers != updated else { return }

    isSyncingCenteredSearch = true
    defer { isSyncingCenteredSearch = false }
    toolbar.centeredItemIdentifiers = updated
  }
}
