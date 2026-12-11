import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

// Icon, app name and window title of the focused window, shown while no player is running
RowLayout {
    id: root

    property int maxTextWidth: 400

    property bool hasWindow: false
    property string appName: ""
    property string windowTitle: ""
    property var appIcon: "user-desktop"

    spacing: 6

    TaskManager.TasksModel {
        id: tasks

        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true
        filterByActivity: true

        onActiveTaskChanged: root.update()
        onDataChanged: root.update()
    }

    function update() {
        const index = tasks.activeTask
        hasWindow = index.valid
        if (!hasWindow) {
            appName = "Desktop"
            windowTitle = ""
            appIcon = "user-desktop"
            return
        }
        appName = tasks.data(index, TaskManager.AbstractTasksModel.AppName) || ""
        windowTitle = tasks.data(index, Qt.DisplayRole) || ""
        appIcon = tasks.data(index, Qt.DecorationRole)
        // A window titled like its app would repeat itself: keep the app name only
        if (windowTitle === appName) {
            windowTitle = ""
        }
    }

    Component.onCompleted: update()

    Kirigami.Icon {
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        Layout.rightMargin: 5
        source: root.appIcon
    }

    ColumnLayout {
        spacing: -1
        Layout.alignment: Qt.AlignVCenter

        Text {
            Layout.maximumWidth: root.maxTextWidth
            text: root.appName
            elide: Text.ElideRight
            font.bold: true
            font.pixelSize: plasmoid.configuration.titleFontSize
            font.family: plasmoid.configuration.titleFontFamily
            color: plasmoid.configuration.useCustomTitleColor
                ? plasmoid.configuration.titleTextColor
                : Kirigami.Theme.textColor
        }

        Text {
            Layout.maximumWidth: root.maxTextWidth
            visible: text.length > 0
            text: root.windowTitle
            elide: Text.ElideRight
            font.pixelSize: plasmoid.configuration.artistFontSize
            font.family: plasmoid.configuration.artistFontFamily
            color: plasmoid.configuration.useCustomArtistColor
                ? plasmoid.configuration.artistTextColor
                : Kirigami.Theme.textColor
        }
    }
}
