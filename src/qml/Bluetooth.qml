import Cutie
import Cutie.Bluetooth
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

CutiePage {
	id: bluetoothPage
	property var devicePage: Qt.createComponent("BluetoothDevice.qml")

	CutieListView {
		model: CutieBluetoothSettings.powered ? CutieBluetoothSettings.devices : []
		anchors.fill: parent
		spacing: 0

		Component.onCompleted: {
			if (CutieBluetoothSettings.powered)
				CutieBluetoothSettings.startScan();
		}
		Component.onDestruction: {
			CutieBluetoothSettings.stopScan();
		}

		// Start scanning when Bluetooth is switched on from this page
		Connections {
			target: CutieBluetoothSettings
			function onPoweredChanged() {
				if (CutieBluetoothSettings.powered)
					CutieBluetoothSettings.startScan();
			}
		}

		header: ColumnLayout {
			width: parent.width
			CutiePageHeader {
				id: header
				title: qsTr("Bluetooth")
				Layout.fillWidth: true

				CutieToggle {
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					anchors.verticalCenterOffset: 5
					anchors.rightMargin: 15
					enabled: CutieBluetoothSettings.available
					checked: CutieBluetoothSettings.powered

					onToggled: {
						CutieBluetoothSettings.powered = checked;
					}
				}
			}
		}

		// The library lists connected devices first. The first device of each
		// group gets a heading, like "Connected" and "Available" on the Wi-Fi page.
		delegate: Column {
			id: delegateItem
			width: parent ? parent.width : 0

			property var previous: index > 0 ? CutieBluetoothSettings.devices[index - 1] : null
			property bool firstOfGroup: !previous || previous.connected !== modelData.connected

			CutieLabel {
				visible: delegateItem.firstOfGroup
				text: modelData.connected ? qsTr("Connected") : qsTr("Available")
				horizontalAlignment: Text.AlignLeft
				leftPadding: 20
				rightPadding: 20
				topPadding: 10
				bottomPadding: 3
			}

			CutieListItem {
				width: parent.width
				icon.name: modelData.connected ? "bluetooth-active-symbolic" : "bluetooth-symbolic"
				icon.color: Atmosphere.textColor
				text: modelData.name
				subText: modelData.busy ? qsTr("Working...")
					: modelData.connected ? qsTr("Connected")
					: modelData.paired ? qsTr("Paired") : ""

				onClicked: {
					if (modelData.paired) {
						if (bluetoothPage.devicePage.status === Component.Ready)
							mainWindow.pageStack.push(bluetoothPage.devicePage, {device: modelData});
					} else {
						modelData.pair();
					}
				}
			}
		}

		menu: CutieMenu {
			CutieMenuItem {
				text: qsTr("Refresh")
				onTriggered: {
					CutieBluetoothSettings.stopScan();
					CutieBluetoothSettings.startScan();
				}
			}
		}
	}

	CutieLabel {
		visible: !CutieBluetoothSettings.powered
		text: CutieBluetoothSettings.available ? qsTr("Bluetooth is disabled")
			: qsTr("No Bluetooth adapter found")
		anchors.centerIn: parent
		anchors.margins: 20
		font.pixelSize: 24
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter
		elide: Text.ElideRight
	}

	// Asks for a PIN, a passkey or a yes/no while pairing
	Connections {
		target: CutieBluetoothSettings
		function onPairingRequested(kind, deviceName, code) {
			pairingDialog.kind = kind;
			pairingDialog.deviceName = deviceName;
			pairingDialog.code = code;
			pairingInput.text = "";
			pairingDialog.open();
		}
		function onPairingClosed() {
			pairingDialog.close();
		}
	}

	Popup {
		id: pairingDialog
		anchors.centerIn: parent
		width: Math.min(parent ? parent.width - 32 : 320, 360)
		modal: true
		focus: true
		padding: 20
		closePolicy: Popup.NoAutoClose

		// "pin", "passkey", "confirm" or "display"
		property string kind: ""
		property string deviceName: ""
		property string code: ""

		background: Rectangle {
			radius: 16
			color: Atmosphere.primaryColor
			border.color: Atmosphere.textColor
			border.width: 1
		}

		contentItem: ColumnLayout {
			spacing: 16

			CutieLabel {
				Layout.fillWidth: true
				wrapMode: Text.WordWrap
				font.pixelSize: 16
				text: pairingDialog.kind === "pin" ? qsTr("Enter the PIN for %1").arg(pairingDialog.deviceName)
					: pairingDialog.kind === "passkey" ? qsTr("Enter the passkey for %1").arg(pairingDialog.deviceName)
					: pairingDialog.kind === "confirm" ? qsTr("Does %1 show this code?").arg(pairingDialog.deviceName)
					: qsTr("Type this code on %1 and press Enter").arg(pairingDialog.deviceName)
			}

			CutieLabel {
				Layout.fillWidth: true
				visible: pairingDialog.kind === "confirm" || pairingDialog.kind === "display"
				text: pairingDialog.code
				font.pixelSize: 32
				horizontalAlignment: Text.AlignHCenter
			}

			CutieTextField {
				id: pairingInput
				Layout.fillWidth: true
				visible: pairingDialog.kind === "pin" || pairingDialog.kind === "passkey"
				inputMethodHints: pairingDialog.kind === "passkey" ? Qt.ImhDigitsOnly : Qt.ImhNone
			}

			RowLayout {
				Layout.fillWidth: true
				spacing: 12

				CutieButton {
					Layout.fillWidth: true
					text: qsTr("Cancel")
					onClicked: {
						CutieBluetoothSettings.answerPairing(false);
						pairingDialog.close();
					}
				}

				CutieButton {
					Layout.fillWidth: true
					visible: pairingDialog.kind !== "display"
					text: pairingDialog.kind === "confirm" ? qsTr("Pair") : qsTr("OK")
					enabled: pairingDialog.kind === "confirm" || pairingInput.text.length > 0
					onClicked: {
						CutieBluetoothSettings.answerPairing(true, pairingInput.text);
						pairingDialog.close();
					}
				}
			}
		}
	}
}
