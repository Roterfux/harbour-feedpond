// Feedpond - SPDX-License-Identifier: GPL-3.0-or-later
// A ready list of news sites: tick the ones to add. Sites already in the list are shown
// ticked and cannot be picked again.
import QtQuick 2.6
import Sailfish.Silica 1.0

Dialog {
    id: dialog

    property var app
    property int chosen: 0

    canAccept: chosen > 0

    onAccepted: {
        var urls = []
        for (var i = 0; i < siteModel.count; ++i) {
            var site = siteModel.get(i)
            if (site.chosen && !site.added) urls.push(site.url)
        }
        app.job("add_catalog", [urls])
    }

    ListModel { id: siteModel }

    Component.onCompleted: {
        app.call("catalog", [], function (rows) {
            for (var i = 0; i < rows.length; ++i) {
                rows[i].chosen = false
                siteModel.append(rows[i])
            }
        })
    }

    SilicaListView {
        id: list
        anchors.fill: parent
        model: siteModel

        header: DialogHeader {
            acceptText: dialog.chosen > 0 ? qsTr("Add %n", "", dialog.chosen) : qsTr("Add")
            title: qsTr("News sites")
        }

        section.property: "group"
        section.delegate: SectionHeader { text: section }

        delegate: TextSwitch {
            width: list.width
            text: model.title
            description: model.added ? qsTr("Already in your list") : ""
            enabled: !model.added
            automaticCheck: false
            checked: model.added || model.chosen
            onClicked: {
                var on = !model.chosen
                siteModel.setProperty(index, "chosen", on)
                dialog.chosen += on ? 1 : -1
            }
        }

        BusyIndicator {
            anchors.centerIn: parent
            size: BusyIndicatorSize.Large
            running: siteModel.count === 0
        }

        VerticalScrollDecorator {}
    }
}
