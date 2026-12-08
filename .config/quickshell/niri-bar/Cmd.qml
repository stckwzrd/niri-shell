import Quickshell.Io

Process {
    id: p
    property var args: []
    property bool merge: false
    signal done(string out)
    command: merge ? ["sh", "-c", "exec \"$@\" 2>&1", "sh"].concat(args) : args
    stdout: StdioCollector {
        onStreamFinished: p.done(text)
    }
}
