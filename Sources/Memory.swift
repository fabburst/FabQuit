import Darwin
import Foundation

/// Physical memory footprint per app, counting every process whose executable lives
/// inside the app bundle (so browser helpers are added to the browser).
enum Memory {
    static func footprints(bundles: [pid_t: String]) -> [pid_t: UInt64] {
        let prefixes = bundles.map { (pid: $0.key, path: $0.value + "/") }.sorted { $0.path.count > $1.path.count }
        var result: [pid_t: UInt64] = [:]

        let count = proc_listallpids(nil, 0)
        guard count > 0 else { return result }
        var pids = [pid_t](repeating: 0, count: Int(count) * 2)
        let n = pids.withUnsafeMutableBytes { proc_listallpids($0.baseAddress, Int32($0.count)) }
        var buf = [CChar](repeating: 0, count: 4 * Int(MAXPATHLEN))

        for pid in pids.prefix(Int(max(n, 0))) where pid > 0 {
            guard proc_pidpath(pid, &buf, UInt32(buf.count)) > 0 else { continue }
            let path = String(cString: buf)
            // Longest prefix wins: a helper .app nested inside a browser counts for the helper.
            guard let owner = prefixes.first(where: { path.hasPrefix($0.path) }) else { continue }
            var info = rusage_info_v4()
            let ok = withUnsafeMutablePointer(to: &info) {
                $0.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) }
            }
            if ok == 0 { result[owner.pid, default: 0] += info.ri_phys_footprint }
        }
        return result
    }

    static func format(_ bytes: UInt64) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .memory)
    }
}
