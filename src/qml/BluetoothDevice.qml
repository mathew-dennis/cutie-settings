import Cutie
import Cutie.Bluetooth
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

CutiePage {
	id: devicePage
	// A CutieBluetoothDevice, set when the page is opened
	property var device: null

	// One "Use for" row: a title, a description and a toggle
	component UseForRow: RowLayout {
		id: row
		property string title
		property string description
		property bool active: false
		signal userToggled(bool on)

		Layout.fillWidth: true
		Layout.leftMargin: 20
		Layout.rightMargin: 20
		Layout.topMargin: 8

		ColumnLayout {
			Layout.fillWidth: true
			spacing: 0
			CutieLabel {
				Layout.fillWidth: true
				text: row.title
				horizontalAlignment: Text.AlignLeft
			}
			CutieLabel {
				Layout.fillWidth: true
				text: row.description
				font.pixelSize: 12
				opacity: 0.7
				horizontalAlignment: Text.AlignLeft
			}
		}

		CutieToggle {
			id: toggle
			enabled: devicePage.device && !devicePage.device.busy
			onToggled: row.userToggled(checked)
		}

		// Follows the real state, also after the user flipped the toggle
		Binding {
			target: toggle
			property: "checked"
			value: row.active
		}
	}

	CutiePageHeader {
		id: header
		title: devicePage.device ? devicePage.device.name : ""
		description: qsTr("Paired Bluetooth device")
	}

	ColumnLayout {
		anchors.top: header.bottom
		anchors.left: parent.left
		anchors.right: parent.right
		spacing: 0

		CutieListItem {
			Layout.fillWidth: true
			text: devicePage.device && devicePage.device.connected ? qsTr("Disconnect") : qsTr("Connect")
			subText: devicePage.device && devicePage.device.busy ? qsTr("Working...") : ""
			onClicked: {
				if (devicePage.device.connected)
					devicePage.device.disconnectDevice();
				else
					devicePage.device.connectDevice();
			}
		}

		CutieListItem {
			Layout.fillWidth: true
			text: qsTr("Rename")
			subText: devicePage.device ? devicePage.device.name : ""
			onClicked: {
				renameInput.text = devicePage.device.name;
				renameDialog.open();
			}
		}

		CutieListItem {
			Layout.fillWidth: true
			text: qsTr("Unpair")
			onClicked: {
				devicePage.device.forget();
				mainWindow.pageStack.pop();
			}
		}

		CutieLabel {
			visible: audioRow.visible || callRow.visible || internetRow.visible
			text: qsTr("Use for")
			horizontalAlignment: Text.AlignLeft
			Layout.leftMargin: 20
			Layout.topMargin: 20
			Layout.bottomMargin: 3
		}

		UseForRow {
			id: audioRow
			visible: devicePage.device && devicePage.device.hasAudio
			title: qsTr("Media audio")
			description: qsTr("Used for playing music and other sound")
			active: devicePage.device ? devicePage.device.audioConnected : false
			onUserToggled: (on) => devicePage.device.setAudioEnabled(on)
		}

		UseForRow {
			id: callRow
			visible: devicePage.device && devicePage.device.hasCallAudio
			title: qsTr("Call audio")
			description: qsTr("Used for phone calls")
			active: devicePage.device ? devicePage.device.callAudioConnected : false
			onUserToggled: (on) => devicePage.device.setCallAudioEnabled(on)
		}

		UseForRow {
			id: internetRow
			visible: devicePage.device && devicePage.device.hasInternet
			title: qsTr("Internet access")
			description: qsTr("Used for internet access")
			active: devicePage.device ? devicePage.device.internetConnected : false
			onUserToggled: (on) => devicePage.device.setInternetEnabled(on)
		}
	}

	Popup {
		id: renameDialog
		anchors.centerIn: parent
		width: Math.min(parent ? parent.width - 32 : 320, 360)
		modal: true
		focus: true
		padding: 20
		closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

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
				text: qsTr("Rename device")
				font.pixelSize: 16
			}

			CutieTextField {
				id: renameInput
				Layout.fillWidth: true
			}

			RowLayout {
				Layout.fillWidth: true
				spacing: 12

				CutieButton {
					Layout.fillWidth: true
					text: qsTr("Cancel")
					onClicked: renameDialog.close()
				}

				CutieButton {
					Layout.fillWidth: true
					text: qsTr("Rename")
					enabled: renameInput.text.length > 0
					onClicked: {
						devicePage.device.rename(renameInput.text);
						renameDialog.close();
					}
				}
			}
		}
	}
}
