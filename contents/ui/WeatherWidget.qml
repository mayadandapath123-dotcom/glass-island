import QtQuick
import org.kde.kirigami as Kirigami
import "."

Row {
    spacing: 6
    visible: Weather.ready

    Kirigami.Icon {
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        color: Theme.fg
        isMask: true

        source: {
            switch (Weather.icon) {
                case "sunny":
                    return "weather-clear-symbolic"
                case "partly_cloudy_day":
                    return "weather-few-clouds-symbolic"
                case "cloud":
                    return "weather-overcast-symbolic"
                case "foggy":
                    return "weather-fog-symbolic"
                case "rainy":
                    return "weather-showers-symbolic"
                case "weather_snowy":
                    return "weather-snow-symbolic"
                case "thunderstorm":
                    return "weather-storm-symbolic"
                default:
                    return "weather-overcast-symbolic"
            }
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Weather.temp
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: 12
    }
}
