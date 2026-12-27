pragma ComponentBehavior: Bound

import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.plasmoid 2.0

/**
 * Zafkiel Clock — KDE Plasma 6 Applet (Qt6)
 * Wajah jam murni + roda gigi bergerak + 3 jarum fungsional.
 * Terinspirasi Zafkiel milik Tokisaki Kurumi (Date A Live).
 * Tidak ada casing, bezel, aperture rim, strap, lug, atau crown.
 * Aset & geometri mengikuti SVG layer di assets/layers/.
 */
PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Layout.minimumWidth: Kirigami.Units.gridUnit * 8
    Layout.minimumHeight: Kirigami.Units.gridUnit * 8
    Layout.preferredWidth: Kirigami.Units.gridUnit * 18
    Layout.preferredHeight: Kirigami.Units.gridUnit * 18

    property date now: new Date()
    property int selectedBullet: -1
    property real clockSize: Math.min(width, height)
    property bool gearsRunning: true

    readonly property var bulletsId: [
        "I · Aleph — Mempercepat waktu eksternal",
        "II · Bet — Memperlambat waktu eksternal",
        "III · Gimmel — Mempercepat waktu internal (penuaan)",
        "IV · Dalet — Memutar mundur waktu",
        "V · Hei — Melihat sekilas masa depan",
        "VI · Vav — Kesadaran ke tubuh masa lalu",
        "VII · Zayin — Membekukan waktu",
        "VIII · Het — Membuat klon waktu",
        "IX · Tet — Berbagi indra lintas sumbu waktu",
        "X · Yud — Mengintip masa lalu objek",
        "XI · Yud Aleph — Mengirim ke masa depan",
        "XII · Yud Bet — Mengirim ke masa lalu"
    ]

    readonly property var bulletsEn: [
        "I · Aleph — Accelerate external time",
        "II · Bet — Slow external time",
        "III · Gimmel — Accelerate internal time (aging)",
        "IV · Dalet — Rewind time",
        "V · Hei — Glimpse the future",
        "VI · Vav — Send consciousness to past self",
        "VII · Zayin — Freeze time",
        "VIII · Het — Create time clones",
        "IX · Tet — Share senses across timelines",
        "X · Yud — Read an object's past",
        "XI · Yud Aleph — Send to the future",
        "XII · Yud Bet — Send to the past"
    ]

    readonly property var bulletsRomaji: [
        "I · Aleph",
        "II · Bet",
        "III · Gimmel",
        "IV · Dalet",
        "V · Hei",
        "VI · Vav",
        "VII · Zayin",
        "VIII · Het",
        "IX · Tet",
        "X · Yud",
        "XI · Yud Aleph",
        "XII · Yud Bet"
    ]

    readonly property var bullets: {
        var lang = (Plasmoid.configuration && Plasmoid.configuration.labelLanguage) ? Plasmoid.configuration.labelLanguage : "id";
        if (lang === "en") return bulletsEn;
        if (lang === "romaji") return bulletsRomaji;
        return bulletsId;
    }

    // Koordinat artwork memakai viewBox 220 220 760 760 (crop pas cincin luar).
    readonly property real viewBoxOrigin: 220
    readonly property real viewBoxSize: 760
    readonly property real clockUnit: root.clockSize / root.viewBoxSize

    // Each gear rotates around its own axle; speed ~ inverse of tooth count,
    // alternating direction to emulate meshing clockwork.
    readonly property var gearSpecs: [
        { file: "gear-6.svg", cx: 700, cy: 652, dir: 1, period: 52.5 },
        { file: "gear-3.svg", cx: 415, cy: 679, dir: 1, period: 105 },
        { file: "gear-1.svg", cx: 585, cy: 394, dir: 1, period: 60 },
        { file: "gear-2.svg", cx: 504, cy: 490, dir: -1, period: 52.5 },
        { file: "gear-5.svg", cx: 731, cy: 508, dir: -1, period: 97.5 },
        { file: "gear-4.svg", cx: 676, cy: 751, dir: -1, period: 75 },
        { file: "gear-plate.svg", cx: 600, cy: 600, dir: 0, period: 1 }
    ]

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.now = new Date()
            interval = Math.max(100, 1000 - root.now.getMilliseconds() + 20)
        }
    }

    property real hourAngle: ((now.getHours() % 12) + now.getMinutes() / 60.0) * 30.0
    property real minuteAngle: (now.getMinutes() + now.getSeconds() / 60.0) * 6.0
    property real secondAngle: now.getSeconds() * 6.0

    // Latar gelap di balik gearwork
    Image {
        id: gearBackground
        source: "../images/gear-bg.svg"
        anchors.centerIn: parent
        width: root.clockSize
        height: root.clockSize
        asynchronous: true
    }


    // 6 roda gigi berputar independen + gear-plate statis
    Item {
        anchors.fill: gearBackground
        Repeater {
        model: root.gearSpecs
        Image {
            id: gearImg
            required property var modelData
            source: "../images/" + gearImg.modelData.file
            anchors.centerIn: parent
            width: root.clockSize
            height: root.clockSize
            asynchronous: true
            transform: Rotation {
                origin.x: root.clockUnit * (gearImg.modelData.cx - root.viewBoxOrigin)
                origin.y: root.clockUnit * (gearImg.modelData.cy - root.viewBoxOrigin)
                NumberAnimation on angle {
                    from: 0
                    to: 360 * gearImg.modelData.dir
                    duration: gearImg.modelData.period * 1000
                    loops: Animation.Infinite
                    running: root.gearsRunning && gearImg.modelData.dir !== 0
                }
            }
        }
    }
    }

    // Parts 01-04: cincin menit, wajah jam, angka Romawi, ornamen berlian
    Image {
        anchors.fill: gearBackground
        source: "../images/dial-ring.svg"
    }

    // Part 05: jarum jam = pistol flintlock
    Image {
        id: hourHand
        source: "../images/hour-hand.svg"
        anchors.centerIn: parent
        width: root.clockSize
        height: root.clockSize
        rotation: root.hourAngle
        asynchronous: true
    }

    // Part 06: jarum menit = musket
    Image {
        id: minuteHand
        source: "../images/minute-hand.svg"
        anchors.centerIn: parent
        width: root.clockSize
        height: root.clockSize
        rotation: root.minuteAngle
        asynchronous: true
    }

    // Part 07: jarum detik merah + tutup pusat
    Image {
        id: secondHand
        source: "../images/second-hand.svg"
        anchors.centerIn: parent
        width: root.clockSize
        height: root.clockSize
        rotation: root.secondAngle
        asynchronous: true
    }

    Image {
        source: "../images/center-cap.svg"
        anchors.centerIn: parent
        width: root.clockSize
        height: root.clockSize
    }

    // 12 hotspot peluru kanon pada angka Romawi (r = 280 satuan artwork)
    Repeater {
        model: 12
        Item {
            required property int index
            property real angleRad: (index * 30 - 90) * Math.PI / 180.0
            property real radius: root.clockUnit * 280.0
            x: root.width / 2 + radius * Math.cos(angleRad) - root.clockUnit * 42.0
            y: root.height / 2 + radius * Math.sin(angleRad) - root.clockUnit * 42.0
            width: root.clockUnit * 84.0
            height: root.clockUnit * 84.0

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.selectedBullet = (root.selectedBullet === index ? -1 : index)
                ToolTip.visible: containsMouse
                ToolTip.text: root.bullets[index]
            }

            Rectangle {
                anchors.centerIn: parent
                width: root.clockUnit * 30.0
                height: root.clockUnit * 30.0
                radius: width / 2
                color: "transparent"
                border.width: root.selectedBullet === index ? 2 : 0
                border.color: "#D02F3E"
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        visible: root.selectedBullet >= 0
        text: root.selectedBullet >= 0 ? root.bullets[root.selectedBullet] : ""
        color: Kirigami.Theme.textColor
        font.pixelSize: Math.max(9, Kirigami.Theme.smallFont.pixelSize)
    }

    Accessible.name: "Zafkiel clock, " + Qt.formatTime(root.now, "hh:mm")
    Accessible.role: Accessible.Clock
}
