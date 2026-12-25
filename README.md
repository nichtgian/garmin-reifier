# Reifier (Garmin Watch Face)

## Initial Setup for VS Code

1. Download the [Garmin IQ SDK](https://developer.garmin.com/connect-iq/sdk/) using the SDK Manager.
2. Install the [Monkey C](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c) extension for VS Code.
3. Check if the install was successful in the command palette (Ctrl + Shift + P) with `Verify Installation`
4. Generate a new developer key in `C:\Users\<you>\garmin-keys` (Windows) / `~/garmin-keys/developer_key` or select one if already created.
5. Create the initial project structure using the command `New Project` and enter a project name, template and target devices.

## Developing

1. Open the `monkey.jungle` file and run the emulator using `Run > Run Without Debugging` (Ctrl + F5).

## Build and Deploy

1. In the command palette run `Build for Device` and select your device (e.g. `Approach® S50 approachs50`).
2. Locate the **.prg** file under `build/`.
3. Connect your Garmin device via USB and coppy the **.prg** file to the `device > GARMIN/Apps` folder.
4. Disconnect the watch and select the watch face.

## Publish

TODO; Setup GitHub Actions pipeline
