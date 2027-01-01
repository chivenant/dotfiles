pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// gpu-screen-recorder replay buffer and blur jobs, which the native Recorder doesn't know about
Singleton {
    id: root

    readonly property alias running: props.running
    readonly property alias elapsed: props.elapsed
    property int refCount
    property list<Process> blurJobs

    function start(): void {
        // The recorder dies of SIGPIPE if it inherits our pipes
        Quickshell.execDetached(["sh", "-c", 'exec "$HOME/.local/bin/gsr-replay" >/dev/null 2>&1']);
        props.elapsed = 0;
        props.running = true;
    }

    function stop(): void {
        stopProc.running = true;
    }

    function blur(path: string): void {
        if (!blurJobs.some(job => job.path === path))
            blurJobs.push(blurJob.createObject(root, { path }));
    }

    PersistentProperties {
        id: props

        property bool running
        property real elapsed

        reloadableId: "replay"
    }

    Process {
        id: checkProc

        running: true
        command: ["pgrep", "-f", "^gpu-screen-recorder .* -r "]
        onExited: code => { // qmllint disable signal-handler-parameters
            const running = code === 0;
            if (running === props.running)
                return;
            props.running = running;
            props.elapsed = 0;
        }
    }

    Process {
        id: stopProc

        // The recorder takes ~300ms to exit after the signal
        command: ["sh", "-c", "pkill -f '^gpu-screen-recorder .* -r '; while pgrep -f '^gpu-screen-recorder .* -r ' >/dev/null; do sleep 0.05; done"]
        onExited: checkProc.running = true // qmllint disable signal-handler-parameters
    }

    Component {
        id: blurJob

        Process {
            id: job

            required property string path
            readonly property string output: path.replace(/\.mp4$/, "_blur.mp4")
            property real progress
            property bool cancelled

            function cancel(): void {
                cancelled = true;
                // blur-cli ignores SIGTERM and its vspipe/ffmpeg children outlive it, so kill the group setsid gave it
                Quickshell.execDetached(["kill", "-KILL", "--", `-${processId}`]);
            }

            running: true
            command: ["setsid", `${Quickshell.env("HOME")}/Applications/blur/blur-cli-Linux-Release-x64`, "-i", path, "-o", output]

            stdout: SplitParser {
                onRead: data => {
                    const match = data.match(/^([\d.]+)% complete/);
                    if (match)
                        job.progress = match[1] / 100;
                }
            }

            onExited: code => { // qmllint disable signal-handler-parameters
                const script = 'if [ "$3" = cancelled ]; then rm -f "$2"; notify-send -a blur "Blur cancelled" "$(basename "$1")"; ' +
                    'elif [ "$3" = 0 ] && [ -s "$2" ] && rm "$1"; then notify-send -a blur "Blur finished" "$(basename "$2")"; ' +
                    'else notify-send -a blur "Blur failed" "$(basename "$1") kept"; fi';
                Quickshell.execDetached(["sh", "-c", script, "sh", path, output, cancelled ? "cancelled" : String(code)]);
                root.blurJobs = root.blurJobs.filter(j => j !== job);
                job.destroy();
            }
        }
    }

    // Only poll while the utilities drawer is open
    Timer {
        interval: 1000
        running: root.refCount > 0
        repeat: true
        onTriggered: checkProc.running = true
    }

    Connections {
        function onSecondsChanged(): void {
            props.elapsed++;
        }

        enabled: props.running
        target: Time
    }
}
