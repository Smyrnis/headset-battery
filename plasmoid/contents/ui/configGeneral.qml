import QtQuick
import QtQuick.Controls as Controls
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQC

KCM.SimpleKCM {
    property alias cfg_dotScale: dotScale.value
    property alias cfg_dotSpacing: dotSpacing.value
    property alias cfg_squareDots: squareDots.checked
    property alias cfg_offOpacity: offOpacity.value
    property alias cfg_customColors: customColors.checked
    property alias cfg_normalColor: normalColor.color
    property alias cfg_chargingColor: chargingColor.color
    property alias cfg_lowColor: lowColor.color
    property alias cfg_criticalColor: criticalColor.color
    property alias cfg_offColor: offColor.color
    property alias cfg_lowLevel: lowLevel.value
    property alias cfg_criticalLevel: criticalLevel.value
    property alias cfg_interval: interval.value

    Kirigami.FormLayout {
        Controls.SpinBox {
            id: dotScale
            Kirigami.FormData.label: "Dot size (%):"
            from: 40; to: 100; stepSize: 5
        }
        Controls.SpinBox {
            id: dotSpacing
            Kirigami.FormData.label: "Gap between dots (px):"
            from: 0; to: 8
        }
        Controls.CheckBox {
            id: squareDots
            Kirigami.FormData.label: "Shape:"
            text: "Square dots"
        }
        Controls.SpinBox {
            id: offOpacity
            Kirigami.FormData.label: "Unlit dot visibility (%):"
            from: 0; to: 80; stepSize: 5
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Colors" }
        Controls.CheckBox {
            id: customColors
            text: "Use my own colors instead of the theme's"
        }
        KQC.ColorButton { id: normalColor; Kirigami.FormData.label: "Normal:"; enabled: customColors.checked }
        KQC.ColorButton { id: chargingColor; Kirigami.FormData.label: "Charging:"; enabled: customColors.checked }
        KQC.ColorButton { id: lowColor; Kirigami.FormData.label: "Low:"; enabled: customColors.checked }
        KQC.ColorButton { id: criticalColor; Kirigami.FormData.label: "Critical:"; enabled: customColors.checked }
        KQC.ColorButton { id: offColor; Kirigami.FormData.label: "Unlit dots:"; enabled: customColors.checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Behavior" }
        Controls.SpinBox {
            id: lowLevel
            Kirigami.FormData.label: "Low at or below (%):"
            from: criticalLevel.value; to: 100
        }
        Controls.SpinBox {
            id: criticalLevel
            Kirigami.FormData.label: "Critical at or below (%):"
            from: 0; to: lowLevel.value
        }
        Controls.SpinBox {
            id: interval
            Kirigami.FormData.label: "Check every (seconds):"
            from: 5; to: 600; stepSize: 5
        }
    }
}
