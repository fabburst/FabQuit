import Carbon

/// System-wide shortcut through Carbon's RegisterEventHotKey (needs no Accessibility permission).
final class HotKey {
    static let shared = HotKey()
    var action: () -> Void = {}
    private var ref: EventHotKeyRef?
    private var installed = false

    func register(_ s: Shortcut) {
        unregister()
        if !installed {
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, _, ctx in
                let hk = Unmanaged<HotKey>.fromOpaque(ctx!).takeUnretainedValue()
                DispatchQueue.main.async { hk.action() }
                return noErr
            }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), nil)
            installed = true
        }
        var mods: UInt32 = 0
        if s.flags.contains(.command) { mods |= UInt32(cmdKey) }
        if s.flags.contains(.option) { mods |= UInt32(optionKey) }
        if s.flags.contains(.control) { mods |= UInt32(controlKey) }
        if s.flags.contains(.shift) { mods |= UInt32(shiftKey) }
        let id = EventHotKeyID(signature: OSType(0x5141_4C4C), id: 1) // 'QALL'
        RegisterEventHotKey(UInt32(s.keyCode), mods, id, GetApplicationEventTarget(), 0, &ref)
    }

    func unregister() {
        if let ref { UnregisterEventHotKey(ref) }
        ref = nil
    }
}
