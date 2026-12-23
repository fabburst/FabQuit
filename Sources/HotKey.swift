import Carbon

/// System-wide shortcuts through Carbon's RegisterEventHotKey (needs no Accessibility permission).
@MainActor
final class HotKey {
    static let shared = HotKey()
    var actions: [Action: () -> Void] = [:]
    private var refs: [EventHotKeyRef] = []
    private var installed = false

    func registerAll() {
        unregisterAll()
        installIfNeeded()
        for (i, a) in Action.allCases.enumerated() where a.isGlobal && actions[a] != nil {
            guard let s = Prefs.shared.shortcut(a) else { continue }
            var mods: UInt32 = 0
            if s.flags.contains(.command) { mods |= UInt32(cmdKey) }
            if s.flags.contains(.option) { mods |= UInt32(optionKey) }
            if s.flags.contains(.control) { mods |= UInt32(controlKey) }
            if s.flags.contains(.shift) { mods |= UInt32(shiftKey) }
            var ref: EventHotKeyRef?
            let id = EventHotKeyID(signature: OSType(0x4641_4251), id: UInt32(i)) // 'FABQ'
            if RegisterEventHotKey(UInt32(s.keyCode), mods, id, GetApplicationEventTarget(), 0, &ref) == noErr, let ref {
                refs.append(ref)
            }
        }
    }

    func unregisterAll() {
        refs.forEach { UnregisterEventHotKey($0) }
        refs.removeAll()
    }

    private func installIfNeeded() {
        guard !installed else { return }
        installed = true
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, ctx in
            var hk = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
            let me = Unmanaged<HotKey>.fromOpaque(ctx!).takeUnretainedValue()
            let action = Action.allCases[Int(hk.id)]
            DispatchQueue.main.async { me.actions[action]?() }
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), nil)
    }
}
