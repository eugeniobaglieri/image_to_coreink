import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:image_to_coreink/models/image_processor.dart';

class HomeModel extends Cubit<HomeState> {
  HomeModel() : super(const HomeState.initial());

  bool _isProcessing = false;

  Future<void> loadImageFile(XFile? file) async {
    if (file == null) return;
    final bytes = await file.readAsBytes();
    emit(state.copyWith(
      status: HomeStatus.didPickImage,
      pickedImage: bytes,
    ));
  }

  Future<void> prepareImageToCoreInk({required Uint8List? image}) async {
    if (image == null) return;
    if (_isProcessing == true) return;
    _isProcessing = true;
    emit(state.copyWith(status: HomeStatus.processing));
    await compute<Uint8List, img.Image>(ImageProcessor.processImage, image)
        .then((value) {
      emit(state.copyWith(status: HomeStatus.resultAvailable, result: value));
      _isProcessing = false;
    });
  }
}

enum HomeStatus { initial, processing, didPickImage, resultAvailable }

class HomeState {
  const HomeState({
    required this.status,
    this.pickedImage,
    this.result,
  });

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
