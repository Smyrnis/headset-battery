import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property int percent: -1 // -1: headset off or reader missing
    property bool charging: false

    readonly property var config: Plasmoid.configuration
    readonly property bool own: config.customColors
    readonly property color ink: charging ? (own ? config.chargingColor : Kirigami.Theme.positiveTextColor)
        : percent <= config.criticalLevel ? (own ? config.criticalColor : Kirigami.Theme.negativeTextColor)
        : percent <= config.lowLevel ? (own ? config.lowColor : Kirigami.Theme.neutralTextColor)
        : (own ? config.normalColor : Kirigami.Theme.textColor)
    readonly property color unlit: own ? config.offColor : Kirigami.Theme.textColor
    readonly property string summary: percent < 0 ? "Headset off or not connected"
        : "Headset " + percent + "%" + (charging ? ", charging" : "")

    toolTipMainText: summary
    toolTipSubText: ""
    preferredRepresentation: compactRepresentation

    P5Support.DataSource {
        id: reader
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            const match = data.stdout.trim().match(/^(\d+) ([01])$/)
            root.percent = match ? Number(match[1]) : -1
            root.charging = match !== null && match[2] === "1"
        }
    }

    // Timers pause during suspend, so the next read comes at most one interval after waking.
    Timer {
        interval: root.config.interval * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.connectSource("$HOME/.local/bin/headset-battery")
    }

    // 8 bits, top left (128) to bottom right (1).
    compactRepresentation: MouseArea {
        onClicked: root.expanded = !root.expanded
        Accessible.name: root.summary

        Grid {
            id: dots
            anchors.centerIn: parent
            columns: 4
            spacing: root.config.dotSpacing
            readonly property real dot: Math.max(2, Math.floor((Math.min(parent.width, parent.height) - 3 * spacing) / 4 * root.config.dotScale / 100))

            Repeater {
                model: 8
                Rectangle {
                    required property int index
                    readonly property bool on: root.percent >= 0 && (root.percent & (128 >> index)) !== 0
                    width: dots.dot
                    height: dots.dot
                    radius: root.config.squareDots ? 0 : width / 2
                    color: on ? root.ink : root.unlit
                    opacity: on ? 1 : root.config.offOpacity / 100
                }
            }
        }
    }

    fullRepresentation: PlasmaComponents.Label {
        text: root.summary
        padding: Kirigami.Units.largeSpacing
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
