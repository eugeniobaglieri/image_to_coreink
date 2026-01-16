import 'dart:convert';
import 'dart:typed_data';

import 'package:cropperx/cropperx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_to_coreink/screen/device_list_screen.dart';
import 'package:image_to_coreink/screen/home/home_model.dart';
import 'package:image_to_coreink/widget/image_preview.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _imagePicker = ImagePicker();
  late final GlobalKey _cropperKey = GlobalKey(debugLabel: 'cropperKey');
  late final model = HomeModel();

  int _rotationTurns = 0;
  Offset previewPosition = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(actions: [
          IconButton(onPressed: _transmitData, icon: const Icon(Icons.check))
        ]),
        bottomNavigationBar: SizedBox(
          height: 80.0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.rotate_left),
                onPressed: () {
                  setState(() => _rotationTurns--);
                },
              ),
              IconButton(
                icon: const Icon(Icons.rotate_right),
                onPressed: () {
                  setState(() => _rotationTurns++);
                },
              ),
              IconButton(
                icon: const Icon(Icons.add_photo_alternate),
                onPressed: _pickImage,
              ),
            ],
          ),
        ),
        body: BlocConsumer<HomeModel, HomeState>(
            bloc: model,
            listener: (context, state) {
              if (state.status == HomeStatus.didPickImage) {
                Future.delayed(
                  const Duration(milliseconds: 500),
                  () async => await _updatePreview(),
                );
              }
            },
            builder: (context, state) {
              final pickedImage = state.pickedImage;
              if (pickedImage == null) {
                return Center(
                  child: ElevatedButton(
                    onPressed: _pickImage,
                    child: const Text('Pick an image from gallery'),
                  ),
                );
              }

              final preview = ImagePreview(
                padding: const EdgeInsets.all(4.0),
                imageSize: 200.0,
                isLoading: state.status == HomeStatus.processing,
                image: Image.memory(state.resultAsPng),
              );

              return Stack(
                fit: StackFit.expand,
                children: [
                  Cropper(
                    cropperKey: _cropperKey,
                    image: Image.memory(pickedImage),
                    overlayType: OverlayType.rectangle,
                    aspectRatio: 1.0,
                    rotationTurns: _rotationTurns,
                    onScaleEnd: (_) => _updatePreview(),
                  ),
                  Positioned(
                    top: previewPosition.dy,
                    left: previewPosition.dx,
                    child: Draggable(
                      onDragUpdate: (details) {
                        setState(() {
                          previewPosition = previewPosition.translate(
                            details.delta.dx,
                            details.delta.dy,
                          );
                        });
                      },
                      feedback: preview,
                      child: preview,
                    ),
                  )
                ],
              );
            }));
  }

  void _pickImage() async {
    final file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    model.loadImageFile(file);
  }

  Future<void> _updatePreview() async {
    final cropped = await Cropper.crop(cropperKey: _cropperKey);
    await model.prepareImageToCoreInk(image: cropped);
  }

  void _transmitData() {
    final data = model.state.result?.getBytes();
    if (data == null) return;
    final base64String = base64.encode(data);
    final base64Data = Uint8List.fromList(base64String.codeUnits);
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => DeviceListScreen(data: base64Data)),
    );
  }
}
