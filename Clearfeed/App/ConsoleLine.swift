import Foundation

/// Debug line for `devicectl ... --console`. stderr is unbuffered, unlike
/// print() to a non-terminal stdout, so lines arrive immediately.
/// DEBUG builds also append to Documents/cf-debug.log so a test run can be
/// read afterwards without a live console (no page text is ever logged).
func consoleLine(_ text: String) {
    let line = "[cf] " + text + "\n"
    FileHandle.standardError.write(Data(line.utf8))
    #if DEBUG
    DebugLogFile.append(line)
    #endif
}

#if DEBUG
enum DebugLogFile {
    private static let url: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("cf-debug.log")
    }()
    private static let maxBytes = 512 * 1024

    static func append(_ line: String) {
        let stamped = ISO8601DateFormatter().string(from: .now) + " " + line
        let data = Data(stamped.utf8)
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            if let size = try? handle.seekToEnd(), size > maxBytes {
                try? handle.truncate(atOffset: 0)
            }
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: url)
        }
    }
}
#endif
