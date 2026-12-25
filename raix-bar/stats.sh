Process {
    running: true
    command: ["bash", Quickshell.shellPath("stats.sh")]

    stdout: SplitParser {
        onRead: line => {
            const parts = line.trim().split(/\s+/)
            if (parts.length !== 3) return
            root.cpuUsage = parts[0] + "%"
            root.ramUsage = parts[1] + "%"
            root.cpuTemp = parts[2] === "N/A" ? "--°C" : parts[2]
        }
    }
}