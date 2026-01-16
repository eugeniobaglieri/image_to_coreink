import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class HomeModel extends Cubit<HomeState> {
  HomeModel() : super(const HomeState.initial());

  void prepareImageToCoreInk({required Uint8List? image}) {
    if (image == null) return;
    final resized = _resizeImage(image, 200);
    final dithered = _applyDitherToImage(resized);
    emit(state.copyWith(status: HomeStatus.resultAvailable, result: dithered));
  }

  Future<void> loadImageFile(XFile? file) async {
    if (file == null) return;
    final bytes = await file.readAsBytes();
    emit(state.copyWith(status: HomeStatus.didPickImage, pickedImage: bytes));
  }

  img.Image _resizeImage(Uint8List imageData, int size) {
    final inputImage = img.decodeImage(imageData)!;
    return img.copyResize(inputImage, width: size);
  }

  static img.Image _applyDitherToImage(img.Image inputImage) {
    final outputImage = img.Image(
      width: inputImage.width,
      height: inputImage.width,
      format: img.Format.uint1,
      numChannels: 1,
    );

    final diffMap = [
      [1, 0, 8 / 42],
      [2, 0, 4 / 42],
      [-2, 1, 2 / 42],
      [-1, 1, 4 / 42],
      [0, 1, 8 / 42],
      [1, 1, 4 / 42],
      [2, 1, 2 / 42],
      [-2, 2, 1 / 42],
      [-1, 2, 2 / 42],
      [0, 2, 4 / 42],
      [1, 2, 2 / 42],
      [2, 2, 1 / 42],
    ];

    for (int y = 0; y < inputImage.height; y++) {
      for (int x = 0; x < inputImage.width; x++) {
        final inputPixel = inputImage.getPixel(x, y);
        final grayScale = inputPixel.luminance;
        final maxValue = img.formatMaxValue[inputPixel.format]!;
        final halfMax = img.formatMaxValue[inputPixel.format]! / 2;
        final newColor = (grayScale < halfMax) ? 0 : maxValue;
        final error = grayScale - newColor;
        outputImage.getPixel(x, y).setRgb(newColor, newColor, newColor);

        for (final row in diffMap) {
          final dx = row[0].toInt();
          final dy = row[1].toInt();
          final diffusionCoefficient = row[2].toDouble();
          final adjacentX = x + dx;
          final adjacentY = y + dy;
          if (adjacentX >= 0 &&
              adjacentX < inputImage.width &&
              adjacentY >= 0 &&
              adjacentY < inputImage.height) {
            final adjacentPixel = inputImage.getPixel(adjacentX, adjacentY);
            final ditherValue = error * diffusionCoefficient;
            adjacentPixel.r += ditherValue;
            adjacentPixel.g += ditherValue;
            adjacentPixel.b += ditherValue;
          }
        }
      }
    }

    return outputImage;
  }
}

enum HomeStatus { initial, didPickImage, resultAvailable }

class HomeState {
  const HomeState({required this.status, this.pickedImage, this.result});

  final HomeStatus status;
  final Uint8List? pickedImage;
  final img.Image? result;

  const HomeState.initial()
    : status = HomeStatus.initial,
      pickedImage = null,
      result = null;

  img.Image get _emptyImage => img.Image(width: 200, height: 200);

  Uint8List get resultAsPng => img.encodePng(result ?? _emptyImage);

  HomeState copyWith({
    HomeStatus? status,
    Uint8List? pickedImage,
    img.Image? result,
  }) {
    return HomeState(
      status: status ?? this.status,
      pickedImage: pickedImage ?? this.pickedImage,
      result: result ?? this.result,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is HomeState &&
        other.status == status &&
        other.pickedImage == pickedImage &&
        other.result == result;
  }

  @override
  int get hashCode => status.hashCode ^ pickedImage.hashCode ^ result.hashCode;
}
