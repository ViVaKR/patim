//
//  OptionMenu.swift
//  Patal
//
//  Created by dp on 12/28/24.
//

import Cocoa
import Foundation

/// 입력기 메뉴 표시
class OptionMenu {
    internal let logger = CustomLogger(category: "OptionMenu")

    var menu: NSMenu

    init(layout: HangulAutomata) {
        menu = NSMenu(title: "PatalLayoutMenu")
        logger.debug("자판의 모든 옵션: \(layout.availableTraits), 현재 선택된 옵션: \(layout.traits)")

        let sortedTraits = Array(layout.availableTraits).sorted { $0.rawValue < $1.rawValue }
        for trait in sortedTraits {
            let item = NSMenuItem()
            item.title = trait.rawValue
            item.tag = trait.hashValue
            item.action = #selector(InputController.changeLayoutOption(_:))
            item.isEnabled = true
            if layout.traits.contains(trait) {
                item.state = NSControl.StateValue.on
            } else {
                item.state = NSControl.StateValue.off
            }

            menu.addItem(item)
        }

        // 자판표는 신세벌식 P2 에서만 제공
        if layout is Han3ShinP2Layout {
            menu.addItem(NSMenuItem.separator())
            let keymapItem = NSMenuItem()
            keymapItem.title = "자판표 보기/닫기"
            keymapItem.action = #selector(InputController.toggleKeymap(_:))
            keymapItem.isEnabled = true
            menu.addItem(keymapItem)

            let practiceItem = NSMenuItem()
            practiceItem.title = "타자 연습 (P2)"
            practiceItem.action = #selector(InputController.openTypingPractice(_:))
            practiceItem.isEnabled = true
            menu.addItem(practiceItem)
        }

        // 구분선 추가
        let separator = NSMenuItem.separator()
        menu.addItem(separator)

        // 버전 정보 아이템 추가
        let versionItem = NSMenuItem()
        if let version = getMarketingVersion() {
            if let commitHash = getCurrentProjectVersion() {
                versionItem.title = "팥알입력기 v\(version) (\(commitHash))"
            } else {
                versionItem.title = "팥알입력기 v\(version)"
            }
        } else {
            versionItem.title = "팥알입력기"
        }
        versionItem.isEnabled = false  // 클릭 불가, 표시만
        menu.addItem(versionItem)
    }
}

extension InputController {
    @objc func openTypingPractice(_ sender: Any?) {
        guard let url = URL(string: "https://writer.or.kr/taja") else { return }
        DispatchQueue.main.async {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func toggleKeymap(_ sender: Any?) {
        DispatchQueue.main.async {
            KeymapPanel.shared.toggle()
        }
    }
}

/// 자판을 익힐 때 띄워 두는 자판표 창. 입력 중인 앱의 포커스를 가져오지 않는다.
@MainActor
final class KeymapPanel {
    static let shared = KeymapPanel()
    private var panel: NSPanel?

    func toggle() {
        if let panel, panel.isVisible {
            panel.orderOut(nil)
            return
        }
        if panel == nil {
            panel = makePanel()
        }
        panel?.orderFrontRegardless()
    }

    private func makePanel() -> NSPanel? {
        guard let image = Bundle.main.image(forResource: "keymap-shin-p2") else { return nil }
        let size = NSSize(width: 780, height: 585)
        let panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .resizable, .utilityWindow, .nonactivatingPanel],
            backing: .buffered,
            defer: false)
        let view = NSImageView(frame: NSRect(origin: .zero, size: size))
        image.size = size
        view.image = image
        view.imageScaling = .scaleProportionallyUpOrDown
        view.autoresizingMask = [.width, .height]
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        panel.contentView = view
        panel.contentAspectRatio = size
        panel.title = "신세벌식 P2 자판표"
        panel.backgroundColor = NSColor(red: 0.12, green: 0.09, blue: 0.15, alpha: 1)
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.center()
        return panel
    }
}
