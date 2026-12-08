import QtQuick
import Quickshell.Services.UPower

Row {
    spacing: 6

    Btn {
        text: "saver"
        icon: ""
        on: PowerProfiles.profile === PowerProfile.PowerSaver
        onClicked: PowerProfiles.profile = PowerProfile.PowerSaver
    }

    Btn {
        text: "balanced"
        icon: ""
        on: PowerProfiles.profile === PowerProfile.Balanced
        onClicked: PowerProfiles.profile = PowerProfile.Balanced
    }

    Btn {
        visible: PowerProfiles.hasPerformanceProfile
        text: "fast"
        icon: ""
        on: PowerProfiles.profile === PowerProfile.Performance
        onClicked: PowerProfiles.profile = PowerProfile.Performance
    }
}
