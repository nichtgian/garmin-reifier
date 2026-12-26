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
2. Locate the **.prg** file under `bin/`.
3. Connect your Garmin device via USB and copy the **.prg** file to the `device > GARMIN/Apps` folder.
4. Disconnect the watch and select the watch face on the device.

## Publish

1. Attach the `developer_key` credentials to the GitHub repository under `Settings > Secrets and variables > Actions > New repository secret`. Name the secret `GARMIN_DEVELOPER_KEY` and paste its contents.
    a. As the generated key is probably in binary, convert it using:

    (Bash)

    ```bash
    base64 -i developer_key | tr -d '\n'
    ```

    (Powershell)

    ```powershell
    [Convert]::ToBase64String(
        [IO.File]::ReadAllBytes("./garmin-keys/developer_key")
    )
    ```

2. Create a release. Go to the repository and press `Create a new release`. Go to `Select tag > Create new tag` and enter a semantic version e.g `v1.0.0`. Use the same version as the `Release title`. Either write or generate release notes automatically. When done press `Publish release`.
