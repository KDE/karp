// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
// SPDX-FileCopyrightText: 2024 by Tomasz Bojczuk <seelook@gmail.com>

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import QtQuick.Layouts
import org.kde.karp

Kirigami.Dialog {
    id: dialog

    required property PdfEditModel pdfModel

    title: i18n("Generating PDF file") + "..."
    padding: Kirigami.Units.largeSpacing
    showCloseButton: false
    standardButtons: Kirigami.Dialog.Cancel
    flatFooterButtons: false
    visible: true
    modal: true
    closePolicy: Kirigami.Dialog.NoAutoClose

    ColumnLayout {
        Item {
            id: progWrap
            Layout.preferredWidth: Kirigami.Units.gridUnit * 23
            Layout.preferredHeight: Kirigami.Units.gridUnit * 3
            visible: !messRect.visible
            QQC2.ProgressBar {
                id: progBar
                anchors.centerIn: parent
                width: progWrap.width - Kirigami.Units.gridUnit
                from: 0.0
                to: 1.0
                value: pdfModel.progress
                indeterminate: false
            }
        }
        Kirigami.InlineMessage {
            id: messRect
            Layout.preferredWidth: Kirigami.Units.gridUnit * 23
            visible: false
            showCloseButton: false
        }
    }

    Connections {
        target: pdfModel
        function onPdfGenerated() : void {
            if (!messRect.visible)
                dialog.close()
        }
        function onReductionNotWorked(issue: int) : void {
            switch (issue) {
            case PdfEditModel.ReductionNotSmaller:
                messRect.type = Kirigami.MessageType.Information
                messRect.text = i18nc("@info", "Strong reduction would not have made this file smaller, so lossless optimization was used instead.")
                break
            case PdfEditModel.ReductionFailed:
                messRect.type = Kirigami.MessageType.Warning
                messRect.text = i18nc("@info", "Strong reduction failed for this file, so lossless optimization was used instead.")
                break
            default:
                messRect.type = Kirigami.MessageType.Error
                messRect.text = i18nc("@info", "Could not save the PDF file.")
            }
            messRect.visible = true
            dialog.standardButtons = Kirigami.Dialog.Ok
        }
    }

    onRejected: pdfModel.cancel()

    onClosed: destroy()
}
