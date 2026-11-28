// import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:ui' as ui;
import 'dart:io';

import 'package:image/image.dart' as img;

import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';

class ImageEditorScreen extends StatefulWidget {
  const ImageEditorScreen({super.key});

  @override
  ImageEditorScreenState createState() => ImageEditorScreenState();
}

class ImageEditorScreenState extends State<ImageEditorScreen> {
  final picker = ImagePicker();

  XFile? imageSelected;
  int? size;
  int? imageWidth;
  int? imageHeight;
  final widthController = TextEditingController();
  final heightController = TextEditingController();
  final targetSizeController = TextEditingController();
  Uint8List? processedImageBytes;
  int? newerWidth;
  int? newerHeight;
  double jpgQuality = 80;
  bool useTargetSize = false;

  //** this is image picker class */
  Future<void> imagePicker() async {
    final result = await picker.pickImage(source: ImageSource.gallery);

    if (result == null) {
      debugPrint('No image selected');
    } else {
      final fileSize = await File(result.path).length();
      final bytes = await File(result.path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final decodedImage = frame.image;
      final height = decodedImage.height;
      final width = decodedImage.width;

      decodedImage.dispose();
      codec.dispose();

      if (!mounted) return; //*! ai ki bakchodi

      widthController.text = width.toString();
      heightController.text = height.toString();
      //*set state ---------------------------------------
      setState(() {
        imageSelected = result;
        size = fileSize;
        imageHeight = height;
        imageWidth = width;
        processedImageBytes = null;
        newerWidth = null; //*!ai again
        newerHeight = null;
        // processedImageBytes = processedImageBytes;
      });
      debugPrint(result.path);
      debugPrint('resolution: $imageHeight $imageWidth');
      // debugPrint('$processedImageBytes');
    }
  }

  //* function to compress image
  Uint8List? compressToTargetSize(img.Image image, int targetBytes) {
    int low = 1;
    int high = 100;

    Uint8List? bestResult;

    while (low <= high) {
      final mid = (low + high) ~/ 2;

      final encoded = img.encodeJpg(image, quality: mid);

      if (encoded.length <= targetBytes) {
        bestResult = encoded;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    return bestResult;
  }

  //*resize image function
  Future<void> resizeImage() async {
    final newWidth = int.tryParse(widthController.text);
    final newHeight = int.tryParse(heightController.text);
    if (newHeight == null ||
        newHeight <= 0 ||
        newWidth == null ||
        newWidth <= 0) {
      debugPrint('invalid');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Invalid')));
      return;
    }
    debugPrint('new resolution: $newWidth px X $newHeight px');
    // newerWidth = newWidth;
    // newerHeight = newHeight;
    // ScaffoldMessenger.of(context).showSnackBar(
    //   // SnackBar(content: Text('new resolution: $newWidth px X $newHeight px')),
    // );

    final targetMode = useTargetSize;
    int? targetSizeInBytes;

    if (targetMode) {
      final targetSize = int.tryParse(targetSizeController.text);
      if (targetSize == null) {
        return;
      }
      if (targetSize <= 0) {
        debugPrint("enter value greater than 0");
        return;
      }
      targetSizeInBytes = targetSize * 1024;
      debugPrint('$targetSizeInBytes');
    }
    final bytes = await File(imageSelected!.path).readAsBytes();
    final decodedImage = img.decodeImage(bytes);

    if (decodedImage == null) {
      debugPrint('Invalid');
      return;
    }
    debugPrint('${decodedImage.width}px X ${decodedImage.height}px');

    final resizedImage = img.copyResize(
      decodedImage,
      width: newWidth,
      height: newHeight,
    );

    debugPrint('${resizedImage.width}px X ${resizedImage.height}px');

    // final encodedImage = img.encodeJpg(
    //   resizedImage,
    //   quality: jpgQuality.toInt(),
    // );

    Uint8List? encodedImage;

    if (targetMode) {
      encodedImage = compressToTargetSize(resizedImage, targetSizeInBytes!);

      if (encodedImage == null) {
        debugPrint('Unable to reach target size');
        return;
      }
    } else {
      encodedImage = img.encodeJpg(resizedImage, quality: jpgQuality.toInt());
    }
    if (!mounted) return;
    setState(() {
      processedImageBytes = encodedImage;
      newerWidth = resizedImage.width;
      newerHeight = resizedImage.height;
    });
  }

  //*save image functionnnnnnnn
  Future<void> saveImage() async {
    final imageBytes = processedImageBytes;
    if (imageBytes == null) {
      debugPrint('No image Resized');
      return;
    }
    final directory = await getApplicationDocumentsDirectory();
    debugPrint(directory.path);
    final filePath = '${directory.path}/resizedImage.jpg';
    final file = File(filePath);
    await file.writeAsBytes(imageBytes);
    final savedPath = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(sourceFilePath: filePath),
    );

    debugPrint('Saved Image to: $savedPath');
  }

  @override
  void dispose() {
    widthController.dispose(); //*! another ai ki bakchodi
    heightController.dispose();
    targetSizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PixelForge'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),

      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              imageSelected == null
                  ? const Icon(Icons.image_outlined, size: 100)
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 500),
                      child: processedImageBytes == null
                          ? Image.file(
                              File(imageSelected!.path),
                              fit: BoxFit.contain,
                            )
                          : Image.memory(processedImageBytes!),
                    ),
              if (size != null)
                processedImageBytes == null
                    ? Text(
                        'File Size: ${(size! / (1024 * 1024)).toStringAsFixed(2)} MB',
                      )
                    : Text(
                        'File Size: ${(processedImageBytes!.length / (1024 * 1024)).toStringAsFixed(2)} MB',
                      ),

              if (imageHeight != null && imageWidth != null)
                processedImageBytes == null
                    ? Text('Resolution: $imageWidth px  X  $imageHeight px')
                    : Text('Resolution: $newerWidth px X $newerHeight px'),

              imageSelected == null
                  ? const Text(
                      'No Image Selected',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 34,
                      ),
                    )
                  : const Text(
                      'Image Selected',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 34,
                      ),
                    ),

              imageSelected == null
                  ? const Text(
                      'Choose an image to get started.',
                      style: TextStyle(fontSize: 18),
                    )
                  : const SizedBox.shrink(),
              imageSelected == null
                  ? ElevatedButton(
                      onPressed: imagePicker,
                      child: const Text('Select Image'),
                    )
                  : ElevatedButton(
                      onPressed: imagePicker,
                      child: const Text('Change Image'),
                    ),

              imageSelected == null
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'enter width',
                            border: OutlineInputBorder(),
                          ),
                          controller: widthController,
                          keyboardType: TextInputType.number,
                        ),
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'enter height',
                            border: OutlineInputBorder(),
                          ),
                          controller: heightController,
                          keyboardType: TextInputType.number,
                        ),
                        useTargetSize == false
                            ? Text('Slider Mode')
                            : Text('Target Mode'),
                        Switch(
                          value: useTargetSize,
                          onChanged: (value) {
                            setState(() {
                              useTargetSize = value;
                            });
                          },
                        ),
                        useTargetSize == false
                            ? Column(
                                children: [
                                  Text('JPEG Quality: ${jpgQuality.toInt()}%'),
                                  Slider(
                                    value: jpgQuality,
                                    min: 1,
                                    max: 100,
                                    onChanged: (value) {
                                      setState(() {
                                        jpgQuality = value;
                                      });
                                    },
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  TextField(
                                    decoration: InputDecoration(
                                      labelText: 'Enter Desired Size(KB)',
                                    ),
                                    controller: targetSizeController,
                                  ),
                                ],
                              ),

                        ElevatedButton(
                          onPressed: resizeImage,
                          child: const Text('Resize Image'),
                        ),
                        ElevatedButton(
                          onPressed: saveImage,
                          child: const Text('Save Image'),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
