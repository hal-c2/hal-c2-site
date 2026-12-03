pragma Scripts: JavaScript
pragma Singleton
import Ljos.Ui
import Ljos.Core
import "flows.js" as Flows

// The site's stand-in for HAL-C2's Shell singleton: the state the
// controllers publish and the one door actions go through. The bricks in
// ../Bricks are HAL-C2's own, unchanged; here only `flows` answers, from
// flows.js, which does what the MC does to one flow held in the page.
Object {
    id: shell

    // What flows.js says, in the reader's language.
    readonly property unknown words: ({
            name: t`Morning digest`,
            morning: t`Every morning`,
            agent: t`Summarise`,
            template: t`Summarise what merged in {{repo}} since yesterday, in five short bullets.`,
            digest: t`• Node editor: box select and undo\n• Glass shell: hairline edge\n• Codex: usage meter\n• Fixed: terminal scrollback on reconnect\n• Docs: flows`,
            byHand: t`Run by hand`,
            onTime: t`On time`,
            noType: t`That node type is not available.`,
            noNode: t`That node is not in this flow.`,
            noPort: t`That socket is not on the node.`,
            types: t`Those sockets carry different kinds of value.`,
            loop: t`That would make a loop.`,
            noValue: t`That run has no value there.`
        })

    // The MC's node types by category, for the page's catalogue.
    readonly property unknown catalogue: Flows.catalogue([
            { category: "trigger", title: t`Triggers` },
            { category: "transform", title: t`Transform` },
            { category: "ai", title: t`AI` },
            { category: "read", title: t`Read` },
            { category: "effect", title: t`Effects` },
            { category: "control", title: t`Answers` }
        ])

    // Shell.state.flows, as FlowsController publishes it.
    property unknown flows: null
    readonly property unknown state: ({
            flows: shell.flows,
            layout: ({}),
            projectIcons: ({})
        })
    // Each action sent, newest last, for the page to show.
    property unknown sent: []

    // Whether the flow is laid out for a phone.
    property bool narrow: false

    function reset(forPhone) {
        player.stop();
        narrow = forPhone === true;
        Flows.seed(words, narrow);
        flows = Flows.publish();
        sent = [];
    }

    function dispatch(action, payload) {
        sent = sent.concat([{ action: action, payload: payload }]).slice(-6);
        if (action === "flow.runNow") {
            Flows.cancel();
            Flows.start(words);
            player.restart();
        } else if (action === "flow.run.cancel") {
            Flows.cancel();
            player.stop();
        } else if (!Flows.dispatch(action, payload, words)) {
            return;
        }
        flows = Flows.publish();
    }

    readonly property bool running: flows !== null && flows.run !== null && flows.run.status === "running"

    property Timer player: Timer {
        interval: 420
        repeat: true
        onTriggered: {
            if (!Flows.step(shell.words))
                stop();
            shell.flows = Flows.publish();
        }
    }

    Component.onCompleted: reset(false)
}
