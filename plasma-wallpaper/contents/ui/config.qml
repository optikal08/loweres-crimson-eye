import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
Item {
id: root
implicitWidth: 520
implicitHeight: form.implicitHeight + 24
property int cfg_Theme: 0
property int cfg_Brightness: 100
property int cfg_EyeSize: 85
property int cfg_Density: 180
property int cfg_Fps: 60
property bool cfg_Tracking: true
property bool cfg_Blink: true
property bool cfg_ClickBlink: true
property int cfg_BlinkInterval: 5
property int cfg_BlinkDuration: 240
property bool cfg_BlinkRandom: true
property bool cfg_Glitch: true
property bool cfg_Crt: true
property bool cfg_Signature: true
Kirigami.FormLayout {
id: form
anchors.left: parent.left
anchors.right: parent.right
anchors.top: parent.top
anchors.margins: 12
RowLayout { Kirigami.FormData.label: "Яркость:"; Slider { from: 20; to: 150; stepSize: 5; value: root.cfg_Brightness; onMoved: root.cfg_Brightness = Math.round(value); Layout.fillWidth: true } Label { text: String(root.cfg_Brightness) } }
RowLayout { Kirigami.FormData.label: "Размер глаза:"; Slider { from: 30; to: 95; stepSize: 1; value: root.cfg_EyeSize; onMoved: root.cfg_EyeSize = Math.round(value); Layout.fillWidth: true } Label { text: String(root.cfg_EyeSize) } }
RowLayout { Kirigami.FormData.label: "Плотность ASCII:"; Slider { from: 80; to: 300; stepSize: 10; value: root.cfg_Density; onMoved: root.cfg_Density = Math.round(value); Layout.fillWidth: true } Label { text: String(root.cfg_Density) } }
ComboBox { Kirigami.FormData.label: "Частота:"; model: ["15 FPS", "30 FPS", "60 FPS"]; currentIndex: [15,30,60].indexOf(root.cfg_Fps); onActivated: root.cfg_Fps = [15,30,60][currentIndex] }
CheckBox { text: "Слежение за курсором"; checked: root.cfg_Tracking; onToggled: root.cfg_Tracking = checked }
CheckBox { text: "Автоматическое моргание"; checked: root.cfg_Blink; onToggled: root.cfg_Blink = checked }
RowLayout { Kirigami.FormData.label: "Интервал моргания:"; enabled: root.cfg_Blink; Slider { from: 1; to: 60; stepSize: 1; value: root.cfg_BlinkInterval; onMoved: root.cfg_BlinkInterval = Math.round(value); Layout.fillWidth: true } Label { text: root.cfg_BlinkInterval + " с" } }
CheckBox { text: "Моргание при клике по рабочему столу"; checked: root.cfg_ClickBlink; onToggled: root.cfg_ClickBlink = checked }
RowLayout { Kirigami.FormData.label: "Длительность:"; enabled: root.cfg_Blink || root.cfg_ClickBlink; Slider { from: 100; to: 1000; stepSize: 20; value: root.cfg_BlinkDuration; onMoved: root.cfg_BlinkDuration = Math.round(value); Layout.fillWidth: true } Label { text: root.cfg_BlinkDuration + " мс" } }
CheckBox { text: "Случайный интервал (±30%)"; enabled: root.cfg_Blink; checked: root.cfg_BlinkRandom; onToggled: root.cfg_BlinkRandom = checked }

CheckBox { text: "Цифровые помехи"; checked: root.cfg_Glitch; onToggled: root.cfg_Glitch = checked }
CheckBox { text: "CRT-эффект"; checked: root.cfg_Crt; onToggled: root.cfg_Crt = checked }
CheckBox { text: "Фирменная надпись"; checked: root.cfg_Signature; onToggled: root.cfg_Signature = checked }
Button { text: "Сбросить настройки"; onClicked: {
root.cfg_Brightness = 100;
root.cfg_EyeSize = 85;
root.cfg_Density = 180;
root.cfg_Fps = 60;
root.cfg_Tracking = true;
root.cfg_Blink = true;
root.cfg_ClickBlink = true;
root.cfg_BlinkInterval = 5;
root.cfg_BlinkDuration = 240;
root.cfg_BlinkRandom = true;
root.cfg_Glitch = true;
root.cfg_Crt = true;
root.cfg_Signature = true;
} }
}
}
