// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
// SPDX-FileCopyrightText: 2026 by Darshan Phaldesai <dev.darshanphaldesai@gmail.com>

import QtQuick
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard
import org.kde.karp
import org.kde.karp.config

FormCard.FormCardDialog {
    id: exportDialog
    title: i18nc("@title:dialog", "Export Options")
    standardButtons: Kirigami.Dialog.Save | Kirigami.Dialog.Cancel
    closePolicy: Kirigami.PromptDialog.NoAutoClose

    required property PdfEditModel pdfModel

    //TODO: add descriptions

    FileDialog {
        id: saveDialog
        title: i18nc("@title:window", "Save PDF file")
        fileMode: FileDialog.SaveFile
        currentFolder: APP.getOpenDirUrl()
        nameFilters: [i18n("PDF files (*.pdf)")]
        defaultSuffix: "pdf"
        onAccepted: {
            startExport(APP.urlToPath(selectedFile))
        }
    }

    function startExport(outPath: string): void {
        Qt.createComponent("org.kde.karp", "ProgressDialog").createObject(exportDialog, {
            pdfModel: pdfModel
        });
        pdfModel.generate(outPath);
    }

    // Levels build on each other: strong reduction includes the lossless one.
    // Strong reduction needs Ghostscript, so it is only offered when it was found.
    FormCard.FormComboBoxDelegate {
        id: sizeComboBox
        text: i18nc("@label:listbox", "File Size")
        textRole: "text"
        valueRole: "value"
        currentIndex: 0
        model: {
            let levels = [{
                text: i18nc("@item:inlistbox file size", "Keep as is"),
                value: "keep",
                description: i18nc("@info", "No additional compression")
            }, {
                text: i18nc("@item:inlistbox file size", "Reduce without loss"),
                value: "lossless",
                description: i18nc("@info", "Smaller file, content stays unchanged")
            }];
            if (APP.gsVersion !== "") {
                levels.push({
                    text: i18nc("@item:inlistbox file size", "Reduce strongly"),
                    value: "strong",
                    description: i18nc("@info", "Images lose quality, helps most with scans and photos")
                });
            }
            return levels;
        }
        description: currentIndex >= 0 && currentIndex < model.length ? model[currentIndex].description : ""
    }

    FormCard.FormTextDelegate {
        visible: APP.gsVersion === ""
        text: i18nc("@info", "Strong reduction requires Ghostscript, which was not found.")
    }

    FormCard.FormComboBoxDelegate {
        id: versionComboBox
        text: i18nc("@action:inmenu", "PDF Version")
        model: metadataModel
        currentIndex: 0
        textRole: "text"
        valueRole: "version"
    }

    FormCard.FormPasswordFieldDelegate {
        id: passwordField
        label: i18nc("@action:inmenu", "Password")
        placeholderText: i18nc("@action:inmenu password placeholder", "No Password")
    }

    FormCard.FormButtonDelegate {
        text: i18nc("@action:inmenu", "Edit PDF Metadata")
        icon.name: "document-properties"
        onClicked: {
            Qt.createComponent("org.kde.karp", "PdfMetadataDialog").createObject(this, {
                pdfModel
            });
        }
    }

    onAccepted: {
        pdfModel.passKey = passwordField.text;
        pdfModel.optimizeImages = sizeComboBox.currentValue === "lossless";
        pdfModel.reduceSize = sizeComboBox.currentValue === "strong";
        pdfModel.pdfVersion = versionComboBox.currentValue;

        if (KarpConf.askForOutFile) {
            saveDialog.open();
        } else {
            startExport("");
        }
    }

    ListModel {
        id: metadataModel
        //TODO: make them translateable
        ListElement {
            text: "Default"
            version: 0.0
        }
        ListElement {
            text: "1.4"
            version: 1.4
        }
        ListElement {
            text: "1.5"
            version: 1.5
        }
        ListElement {
            text: "1.6"
            version: 1.6
        }
        ListElement {
            text: "1.7"
            version: 1.7
        }
    }
}
