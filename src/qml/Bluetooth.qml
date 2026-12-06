import Cutie
import Cutie.Bluetooth
import QtQuick
import QtQuick.Layouts

CutiePage {
	id: bluetoothPage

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
			CutieLabel {
				visible: CutieBluetoothSettings.powered
				text: qsTr("Devices")
				horizontalAlignment: Text.AlignLeft
				Layout.leftMargin: 20
				Layout.rightMargin: 20
				Layout.topMargin: 10
				Layout.bottomMargin: 3
			}
		}

		delegate: CutieListItem {
			icon.name: modelData.connected ? "bluetooth-active-symbolic" : "bluetooth-symbolic"
			icon.color: Atmosphere.textColor
			text: modelData.name
			subText: modelData.busy ? qsTr("Working...")
				: modelData.connected ? qsTr("Connected")
				: modelData.paired ? qsTr("Paired") : ""

			onClicked: {
				if (modelData.connected)
					modelData.disconnectDevice();
				else if (modelData.paired)
					modelData.connectDevice();
				else
					modelData.pair();
			}

			menu: CutieMenu {
				CutieMenuItem {
					text: qsTr("Forget")
					onTriggered: {
						modelData.forget();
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
}
