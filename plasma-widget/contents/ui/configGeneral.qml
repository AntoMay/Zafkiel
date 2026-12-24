import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property string cfg_labelLanguage: "id"

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: langCombo
            Kirigami.FormData.label: "Bahasa keterangan:"
            model: [
                { text: "Indonesia", value: "id" },
                { text: "English", value: "en" },
                { text: "Romaji (tanpa keterangan)", value: "romaji" }
            ]
            textRole: "text"
            onActivated: function(index) {
                cfg_labelLanguage = model[index].value
            }
            currentIndex: {
                for (let i = 0; i < model.length; i++) {
                    if (model[i].value === cfg_labelLanguage)
                        return i
                }
                return 0
            }
        }
    }
}
