# PixelForge

PixelForge is a Flutter-based image compression and resizing application for Android. It provides control over image dimensions, JPEG quality, and target file size through a simple, on-device workflow.

## Features

- Select images from the device gallery.
- Preview images and view their file size and resolution.
- Resize images using custom width and height values.
- Adjust JPEG compression quality using a slider.
- Compress images to a specified file size limit using binary search.
- Preview processed images before exporting.
- Save processed JPEG images using Android's native file picker.
- Process images locally without uploading them to a server.

## Compression Modes

| Mode | Description |
| --- | --- |
| Manual Quality | Choose a JPEG quality value between 1 and 100. |
| Target File Size | Enter a desired file size in KB and let the application search for a suitable JPEG quality. |

### Target File Size Algorithm

PixelForge uses binary search over JPEG quality values to find a compressed image that fits within the requested file size while retaining as much quality as the search allows.

1. Initialize the quality range from 1 to 100.
2. Encode the resized image using the midpoint quality.
3. Compare the encoded byte count with the target size.
4. If the image fits, store the result and search higher quality values.
5. Otherwise, search lower quality values.
6. Return the best valid result found.

The search requires at most seven JPEG encoding attempts. Since JPEG file size is not strictly monotonic with quality, the result is not guaranteed to be the absolute highest fitting quality. Very small targets may be unreachable at the selected resolution.

## Tech Stack

- **Flutter** — application framework and UI
- **Dart** — programming language
- **image** — image resizing and JPEG encoding
- **image_picker** — gallery image selection
- **path_provider** — application file storage
- **flutter_file_dialog** — native file export

## Getting Started

### Prerequisites

- Flutter SDK
- Android SDK
- An Android device or emulator

### Run Locally

Clone this repository using its GitHub clone URL, then open the project directory in a terminal.

```bash
flutter pub get
flutter run
```

To build a release APK:

```bash
flutter build apk --release
```

## How to Use

1. Select an image from the gallery.
2. Enter the desired width and height.
3. Choose manual quality or target file size mode.
4. Set the desired quality or file size limit.
5. Press **Resize Image** to process the image.
6. Preview the result and press **Save Image** to export it.

## Project Status

The core image resizing, compression, and export functionality is implemented. UI redesign, improved error feedback, and final testing are in progress.

## About the Project

PixelForge is an independent learning and portfolio project built to gain practical experience with Flutter development, image processing, state management, asynchronous programming, file handling, and the application of data structures and algorithms to real-world problems.
