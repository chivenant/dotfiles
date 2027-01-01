pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property alias running: props.running
    readonly property alias paused: props.paused
    readonly property alias replay: props.replay
    readonly property alias elapsed: props.elapsed
    property int refCount: 0
    property bool needsStart
    property list<string> startArgs
    property bool needsStop
    property bool needsPause
    property list<Process> blurJobs

    function blur(path: string): void {
        if (!blurJobs.some(job => job.path === path))
            blurJobs.push(blurJob.createObject(root, { path }));
    }

    function start(extraArgs = []): void {
        needsStart = true;
        startArgs = extraArgs;
        checkProc.running = true;
    }

    function stop(): void {
        needsStop = true;
        checkProc.running = true;
    }

    function togglePause(): void {
        needsPause = true;
        checkProc.running = true;
    }

    PersistentProperties {
        id: props

        property bool running: false
        property bool paused: false
        property bool replay: false
        property real elapsed: 0 // Might get too large for int

        reloadableId: "recorder"
    }

    Process {
        id: checkProc

        running: true
        // Exit 2 = replay buffer (has -r), 0 = regular recording, 1 = not running
        command: ["sh", "-c", 'pgrep -f "^gpu-screen-recorder .* -r " >/dev/null && exit 2; pidof gpu-screen-recorder >/dev/null']
        onExited: code => { // qmllint disable signal-handler-parameters
            const running = code !== 1;

            if (running && root.needsStop) {
                // `caelestia record` expects an output file to move, which a replay buffer doesn't have.
                // The recorder takes ~300ms to exit after the signal; wait for it so the reconcile
                // check after this doesn't see it still alive and flip the UI back to running.
                commandProc.exec(props.replay ? ["sh", "-c", "pkill -f '^gpu-screen-recorder'; while pgrep -f '^gpu-screen-recorder' >/dev/null; do sleep 0.05; done"] : ["caelestia", "record"]);
                props.running = false;
                props.paused = false;
            } else if (running && root.needsPause) {
                commandProc.exec(["caelestia", "record", "-p"]);
                props.paused = !props.paused;
            } else if (!running && root.needsStart) {
                props.replay = root.startArgs.includes("--replay");
                if (props.replay)
                    Quickshell.execDetached(["sh", "-c", 'exec "$HOME/.local/bin/gsr-replay" >/dev/null 2>&1']);
                else
                    // The recorder inherits our pipes and dies of SIGPIPE once they close
                    commandProc.exec(["sh", "-c", 'exec "$@" >/dev/null 2>&1', "sh", "caelestia", "record", ...root.startArgs]);
                props.running = true;
                props.paused = false;
                props.elapsed = 0;
            } else if (running !== props.running && !commandProc.running) {
                // The recording was started/stopped outside the shell (e.g. via
                // keybind), or our command finished without reaching the optimistic state
                props.running = running;
                props.replay = code === 2;
                props.paused = false;
                props.elapsed = 0;
            }

            root.needsStart = false;
            root.needsStop = false;
            root.needsPause = false;
        }
    }

    Process {
        id: commandProc

        // The command owns the transition: `caelestia record` blocks on slurp for
        // region captures, and waits for the recorder to finalise the file when
        // stopping. Reconcile once it has actually finished.
        onExited: checkProc.running = true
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

    // Only poll while something is showing the state, i.e. the utilities drawer is open
    Timer {
        interval: 1000
        running: root.refCount > 0
        repeat: true
        triggeredOnStart: true

        onTriggered: checkProc.running = true
    }

    Connections {
        function onSecondsChanged(): void {
            props.elapsed++;
        }

        enabled: props.running && !props.paused
        target: Time
    }
}
