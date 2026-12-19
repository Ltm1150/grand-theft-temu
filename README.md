# GRAND THEFT TEMU

A small original 3D city-driving and exploration game prototype made with Godot 4.3 and GDScript.

## Included
- Procedurally generated city blocks and roads
- Third-person player movement
- A drivable car with enter/exit interaction
- On-screen mobile movement and driving controls
- Swipe camera control
- Keyboard support for desktop testing (WASD)

## Run
Open the project in Godot 4.3 and run the main scene: `scenes/main.tscn`.

## Android build
The GitHub Actions workflow builds a debug APK for ARM64 Android devices. It creates a temporary debug signing key during the build and uploads the APK as an Actions artifact. The signing key is not stored in the repository.

## Controls
- Direction buttons: walk or steer
- ACTIE / AUTO: enter or exit the red car when nearby
- CAMERA: switch the player camera
- Swipe on the right side: rotate the camera

This is an early prototype, not a finished large-scale open-world game. Missions, traffic, pedestrians, interiors and save files are not included yet.
